'use strict';

/**
 * Asynchroner Worker für Erklär-Videos.
 *
 * Holt Aufträge aus der Tabelle `scheduler` und rendert mit HyperFrames
 * (HTML + GSAP) ein MP4. Fortschritt wird laufend in `scheduler` geschrieben.
 * Fertige Videos landen in `api/media/erklaervideo/` und in `erklaervideo`.
 */

const { spawn } = require('child_process');
const fs = require('fs');
const fsp = require('fs/promises');
const path = require('path');

const config = require('./config');
const db = require('./db');
const { buildComposition } = require('./composition');
const { generateNarration } = require('./tts');

const MEDIA_ROOT = path.join(config.mediaDir, 'erklaervideo');
const JOBS_ROOT = path.join(MEDIA_ROOT, 'jobs');
const OUTPUT_ROOT = MEDIA_ROOT;
const QUALITY = process.env.ERKLAERVIDEO_QUALITY || 'looks';
const RENDER_TIMEOUT_MS = Number(process.env.ERKLAERVIDEO_TIMEOUT_MS || 20 * 60 * 1000);

let stopping = false;

function log(...args) {
  // eslint-disable-next-line no-console
  console.log('[worker]', ...args);
}

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function gsapPath() {
  try {
    return path.join(path.dirname(require.resolve('gsap/package.json')), 'dist', 'gsap.min.js');
  } catch (_) {
    return path.join(__dirname, '..', 'node_modules', 'gsap', 'dist', 'gsap.min.js');
  }
}

function hyperframesBin() {
  const relative = path.join(__dirname, '..', 'node_modules', 'hyperframes', 'bin', 'hyperframes.mjs');
  if (fs.existsSync(relative)) return relative;
  return null;
}

async function setProgress(id, progress, message) {
  await db.query(
    'UPDATE scheduler SET fortschritt = ?, nachricht = ? WHERE id = ?',
    [Math.max(0, Math.min(100, Math.round(progress))), message.slice(0, 255), id],
  );
}

async function claimJob() {
  const job = await db.one(
    `SELECT * FROM scheduler
     WHERE status = 'queued' AND typ = 'erklaervideo'
     ORDER BY id ASC LIMIT 1`,
  );
  if (!job) return null;

  const result = await db.query(
    `UPDATE scheduler
     SET status = 'running', started_at = NOW(), fortschritt = 3,
         nachricht = 'Auftrag wird vorbereitet'
     WHERE id = ? AND status = 'queued'`,
    [job.id],
  );
  if (result.affectedRows !== 1) return null;
  return { ...job, status: 'running', fortschritt: 3 };
}

function probe(file) {
  return new Promise((resolve) => {
    const child = spawn('ffprobe', [
      '-v', 'error', '-print_format', 'json',
      '-show_format', '-show_streams', file,
    ], { stdio: ['ignore', 'pipe', 'pipe'] });

    let out = '';
    child.stdout.on('data', (data) => { out += data.toString(); });
    child.on('error', () => resolve(null));
    child.on('close', (code) => {
      if (code !== 0) return resolve(null);
      try {
        const data = JSON.parse(out);
        const videoStream = (data.streams || []).find((s) => s.codec_type === 'video') || {};
        const streams = data.streams || [];
        resolve({
          duration: Number(data.format?.duration || 0),
          width: Number(videoStream.width || 0),
          height: Number(videoStream.height || 0),
          hasAudio: streams.some((s) => s.codec_type === 'audio'),
        });
      } catch (_) {
        resolve(null);
      }
    });
  });
}

function runRender(jobDir, outputFile, jobId) {
  const bin = hyperframesBin();
  if (!bin) throw new Error('HyperFrames ist nicht installiert (node_modules/hyperframes fehlt).');

  return new Promise((resolve, reject) => {
    const child = spawn(process.execPath, [
      bin, 'render', '--quality', QUALITY, '-o', outputFile,
    ], {
      cwd: jobDir,
      env: {
        ...process.env,
        HYPERFRAMES_CLIENT: 'bildungsprogramm-worker',
        HYPERFRAMES_CHROME_SANDBOX: process.env.HYPERFRAMES_CHROME_SANDBOX || '0',
      },
      stdio: ['ignore', 'pipe', 'pipe'],
    });

    let lastProgress = -1;
    let tail = '';
    const timer = setTimeout(() => {
      child.kill('SIGKILL');
      reject(new Error('Rendering hat das Zeitlimit überschritten.'));
    }, RENDER_TIMEOUT_MS);

    const handleLine = (line) => {
      const marker = line.indexOf('@hf-progress');
      if (marker >= 0) {
        const raw = line.slice(marker + '@hf-progress'.length).trim();
        try {
          const data = JSON.parse(raw);
          if (typeof data.pct === 'number') {
            const mapped = 12 + data.pct * 0.78;
            if (Math.round(mapped) !== lastProgress) {
              lastProgress = Math.round(mapped);
              const label = data.code === 'capture'
                ? 'Szenen werden gerendert'
                : data.code === 'encode'
                  ? 'Video wird kodiert'
                  : data.code === 'assemble'
                    ? 'Video wird zusammengesetzt'
                    : 'Renderer wird gestartet';
              setProgress(jobId, mapped, `${label} (${data.pct}%)`).catch(() => {});
            }
          }
        } catch (_) {
          // Keine vollständige JSON-Zeile – ignorieren.
        }
      }
      tail = `${tail}${line}\n`;
      if (tail.length > 4000) tail = tail.slice(-4000);
    };

    let stdoutBuffer = '';
    let stderrBuffer = '';
    const consume = (chunk, isErr) => {
      const text = chunk.toString();
      if (isErr) {
        stderrBuffer += text;
        tail = `${tail}${text}`;
        if (tail.length > 4000) tail = tail.slice(-4000);
      } else {
        stdoutBuffer += text;
      }
      while (stdoutBuffer.includes('\n')) {
        const idx = stdoutBuffer.indexOf('\n');
        const line = stdoutBuffer.slice(0, idx);
        stdoutBuffer = stdoutBuffer.slice(idx + 1);
        handleLine(line);
      }
      while (stderrBuffer.includes('\n')) {
        const idx = stderrBuffer.indexOf('\n');
        const line = stderrBuffer.slice(0, idx);
        stderrBuffer = stderrBuffer.slice(idx + 1);
        handleLine(line);
      }
    };

    child.stdout.on('data', (chunk) => consume(chunk, false));
    child.stderr.on('data', (chunk) => consume(chunk, true));
    child.on('error', (error) => {
      clearTimeout(timer);
      reject(error);
    });
    child.on('close', (code) => {
      clearTimeout(timer);
      if (stdoutBuffer) handleLine(stdoutBuffer);
      if (stderrBuffer) handleLine(stderrBuffer);
      if (code === 0) return resolve();
      reject(new Error(`HyperFrames-Render fehlgeschlagen (Exit ${code}). ${tail.slice(-800)}`));
    });
  });
}

async function makeThumbnail(input, output) {
  return new Promise((resolve) => {
    const child = spawn('ffmpeg', [
      '-y', '-ss', '1', '-i', input,
      '-frames:v', '1', '-vf', 'scale=640:-2', '-q:v', '3', output,
    ], { stdio: ['ignore', 'ignore', 'pipe'] });
    child.on('error', () => resolve(false));
    child.on('close', (code) => resolve(code === 0));
  });
}

function muxAudio(videoFile, audioFile, outputFile, duration) {
  return new Promise((resolve, reject) => {
    const child = spawn('ffmpeg', [
      '-y',
      '-i', videoFile,
      '-i', audioFile,
      '-filter_complex', '[1:a]apad[a]',
      '-map', '0:v:0',
      '-map', '[a]',
      '-c:v', 'copy',
      '-c:a', 'aac',
      '-b:a', '128k',
      '-t', String(duration),
      '-movflags', '+faststart',
      outputFile,
    ], { stdio: ['ignore', 'ignore', 'pipe'] });

    let stderr = '';
    child.stderr.on('data', (chunk) => {
      stderr += chunk.toString();
      if (stderr.length > 2000) stderr = stderr.slice(-2000);
    });
    child.on('error', reject);
    child.on('close', (code) => {
      if (code === 0 && fs.existsSync(outputFile) && fs.statSync(outputFile).size > 0) {
        return resolve();
      }
      reject(new Error(`ffmpeg-Tonmux fehlgeschlagen (Exit ${code}): ${stderr.slice(-500)}`));
    });
  });
}

async function processJob(job) {
  const jobDir = path.join(JOBS_ROOT, String(job.id));
  const assetsDir = path.join(jobDir, 'assets');
  const outputFile = path.join(jobDir, 'output.mp4');

  let eingaben = [];
  try {
    eingaben = JSON.parse(job.eingaben || '[]');
  } catch (_) {
    eingaben = [];
  }

  try {
    await fsp.rm(jobDir, { recursive: true, force: true });
    await fsp.mkdir(assetsDir, { recursive: true });

    const gsap = gsapPath();
    if (!fs.existsSync(gsap)) throw new Error('GSAP wurde nicht gefunden.');
    await fsp.copyFile(gsap, path.join(assetsDir, 'gsap.min.js'));

    const images = [];
    let videoRef = null;
    let index = 0;

    for (const entry of eingaben) {
      const source = path.join(config.mediaDir, entry.pfad);
      if (!fs.existsSync(source)) {
        throw new Error(`Referenzdatei fehlt: ${entry.name || entry.pfad}`);
      }
      if (entry.typ === 'video' && !videoRef) {
        const ext = path.extname(source) || '.mp4';
        const assetName = `video-0${ext}`;
        await fsp.copyFile(source, path.join(assetsDir, assetName));
        const info = await probe(source);
        videoRef = {
          assetName,
          dauer: info?.duration || 8,
          hatTon: Boolean(info?.hasAudio),
        };
      } else if (entry.typ === 'bild') {
        const ext = path.extname(source) || '.jpg';
        const assetName = `img-${index}${ext}`;
        await fsp.copyFile(source, path.join(assetsDir, assetName));
        images.push({ assetName, name: entry.name || `Bild ${index + 1}` });
        index += 1;
      }
    }

    if (!images.length && !videoRef) {
      // Ohne Referenzen wird allein aus dem Prompt ein Video erzeugt.
      log(`Auftrag ${job.id}: keine Referenzdateien, rendere nur aus Prompt.`);
    }

    await setProgress(job.id, 8, 'Komposition wird erstellt');

    const { html, totalDuration } = buildComposition({
      prompt: job.prompt,
      titel: job.titel,
      images,
      video: videoRef,
      maxSeconds: config.erklaervideoMaxSekunden,
      targetSeconds: job.dauer_sekunden ? Number(job.dauer_sekunden) : null,
    });

    await fsp.writeFile(path.join(jobDir, 'index.html'), html, 'utf8');
    await fsp.writeFile(path.join(jobDir, 'hyperframes.json'), JSON.stringify({
      $schema: 'https://hyperframes.heygen.com/schema/hyperframes.json',
      paths: { blocks: 'compositions', components: 'compositions/components', assets: 'assets' },
    }, null, 2), 'utf8');
    await fsp.writeFile(path.join(jobDir, 'package.json'), JSON.stringify({
      name: `erklaervideo-${job.id}`,
      private: true,
      type: 'module',
    }, null, 2), 'utf8');

    // Lokaler Sprechtext (Piper TTS), optional durch lokales Ollama angereichert.
    await setProgress(job.id, 9, 'Sprachtext wird erzeugt');
    const narrationFile = path.join(jobDir, 'narration.wav');
    const narration = await generateNarration({
      text: job.prompt,
      targetSeconds: totalDuration,
      outputFile: narrationFile,
    });
    if (narration.ok) {
      log(`Auftrag ${job.id}: Sprachtext erzeugt (${narration.duration?.toFixed(1)} s).`);
    } else {
      log(`Auftrag ${job.id}: ohne Sprachtext – ${narration.reason}`);
    }

    await setProgress(job.id, 10, 'Video wird gerendert');
    await runRender(jobDir, outputFile, job.id);

    if (!fs.existsSync(outputFile) || fs.statSync(outputFile).size === 0) {
      throw new Error('Der Renderer hat keine Videodatei erzeugt.');
    }

    let renderedFile = outputFile;
    if (narration.ok) {
      await setProgress(job.id, 91, 'Sprachtext wird eingebunden');
      const withAudio = path.join(jobDir, 'output-audio.mp4');
      await muxAudio(outputFile, narration.file, withAudio, totalDuration);
      renderedFile = withAudio;
    }

    await setProgress(job.id, 93, 'Video wird gespeichert');

    const info = await probe(renderedFile);
    const dateiname = `erklaervideo-${job.id}.mp4`;
    const finalPath = path.join(OUTPUT_ROOT, dateiname);
    await fsp.copyFile(renderedFile, finalPath);

    const thumbnailName = `erklaervideo-${job.id}.jpg`;
    const thumbOk = await makeThumbnail(finalPath, path.join(OUTPUT_ROOT, thumbnailName));
    await setProgress(job.id, 97, 'Vorschau wird erzeugt');

    const size = fs.statSync(finalPath).size;
    const insert = await db.query(
      `INSERT INTO erklaervideo
         (scheduler_id, titel, prompt, sprachtext, tree_id, topic_source, created_by,
          dateiname, thumbnail, mime_type,
          dauer_sekunden, groesse_bytes, breite, hoehe, status)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'video/mp4', ?, ?, ?, ?, 'fertig')
       ON DUPLICATE KEY UPDATE
         titel = VALUES(titel), prompt = VALUES(prompt), sprachtext = VALUES(sprachtext),
         tree_id = COALESCE(erklaervideo.tree_id, VALUES(tree_id)),
         topic_source = COALESCE(erklaervideo.topic_source, VALUES(topic_source)),
         created_by = COALESCE(erklaervideo.created_by, VALUES(created_by)),
         thumbnail = VALUES(thumbnail),
         dauer_sekunden = VALUES(dauer_sekunden), groesse_bytes = VALUES(groesse_bytes),
         breite = VALUES(breite), hoehe = VALUES(hoehe), status = 'fertig'`,
      [
        job.id,
        job.titel || 'Erklärvideo',
        job.prompt,
        narration.text || null,
        job.tree_id ?? null,
        job.topic_source ?? null,
        job.created_by ?? null,
        dateiname,
        thumbOk ? thumbnailName : null,
        info?.duration ? Number(info.duration.toFixed(2)) : Number(totalDuration.toFixed(2)),
        size,
        info?.width || 1920,
        info?.height || 1080,
      ],
    );

    let videoId = insert.insertId;
    if (!videoId) {
      const existing = await db.one('SELECT id FROM erklaervideo WHERE dateiname = ?', [dateiname]);
      videoId = existing?.id || null;
    }

    await db.query(
      `UPDATE scheduler
       SET status = 'done', fortschritt = 100, nachricht = 'Fertig',
           ergebnis_id = ?, fehler = NULL, finished_at = NOW()
       WHERE id = ?`,
      [videoId, job.id],
    );

    await fsp.rm(jobDir, { recursive: true, force: true });
    log(`Auftrag ${job.id} fertig: ${dateiname} (${(size / 1024 / 1024).toFixed(1)} MB)`);
  } catch (error) {
    const message = error && error.message ? error.message : String(error);
    log(`Auftrag ${job.id} fehlgeschlagen: ${message}`);
    await db.query(
      `UPDATE scheduler
       SET status = 'failed', nachricht = 'Fehlgeschlagen', fehler = ?,
           finished_at = NOW()
       WHERE id = ?`,
      [message.slice(0, 4000), job.id],
    ).catch(() => {});
    await fsp.rm(jobDir, { recursive: true, force: true }).catch(() => {});
  }
}

async function main() {
  await fsp.mkdir(JOBS_ROOT, { recursive: true });
  await fsp.mkdir(OUTPUT_ROOT, { recursive: true });
  log(`Worker gestartet (Poll ${config.workerPollMs} ms, Qualität ${QUALITY})`);

  while (!stopping) {
    let job = null;
    try {
      job = await claimJob();
    } catch (error) {
      log('Datenbankfehler beim Abholen:', error.message);
      await sleep(config.workerPollMs);
      continue;
    }

    if (!job) {
      await sleep(config.workerPollMs);
      continue;
    }

    log(`Auftrag ${job.id} übernommen: ${job.titel || job.prompt.slice(0, 60)}`);
    await processJob(job);
  }

  await db.close();
  log('Worker beendet.');
}

process.on('SIGTERM', () => { stopping = true; });
process.on('SIGINT', () => { stopping = true; });

main().catch((error) => {
  // eslint-disable-next-line no-console
  console.error('[worker] Fatal:', error);
  process.exit(1);
});

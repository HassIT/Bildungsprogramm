'use strict';

/**
 * Worker für asynchrone YouTube-Kanal-Importe.
 *
 * Holt Aufträge vom Typ `youtube-import` aus `scheduler`, lädt die Videos und
 * lässt sie von der lokalen KI in den Wissensbaum einordnen. Fortschritt wird
 * sowohl im Auftrag als auch im Kanal gespeichert.
 */

const db = require('./db');
const { runImport } = require('./youtube_import');

const POLL_MS = Number(process.env.WORKER_POLL_MS || 3000);
const LIMIT = Number(process.env.YOUTUBE_IMPORT_LIMIT || 100);

let stopping = false;

function log(...args) {
  // eslint-disable-next-line no-console
  console.log('[youtube-worker]', ...args);
}

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

async function claimJob() {
  const job = await db.one(
    `SELECT * FROM scheduler
     WHERE status = 'queued' AND typ = 'youtube-import'
     ORDER BY id ASC LIMIT 1`,
  );
  if (!job) return null;

  const result = await db.query(
    `UPDATE scheduler
     SET status = 'running', started_at = NOW(), fortschritt = 1,
         nachricht = 'Import wird vorbereitet'
     WHERE id = ? AND status = 'queued'`,
    [job.id],
  );
  if (result.affectedRows !== 1) return null;
  return { ...job, status: 'running' };
}

async function setJobProgress(jobId, progress, message) {
  await db.query(
    `UPDATE scheduler
     SET fortschritt = ?, nachricht = ?
     WHERE id = ?`,
    [Math.max(0, Math.min(100, Math.round(progress))), String(message).slice(0, 255), jobId],
  );
}

async function processJob(job) {
  const channelId = Number(job.ergebnis_id);
  if (!Number.isFinite(channelId) || channelId < 1) {
    throw new Error('Auftrag ohne gültige Kanal-ID.');
  }

  log(`Auftrag ${job.id}: Kanal #${channelId} wird importiert.`);
  const result = await runImport(channelId, {
    limit: LIMIT,
    onProgress: (progress, message) => setJobProgress(job.id, progress, message),
  });

  const channel = await db.one(
    'SELECT nachricht FROM youtube_channels WHERE id = ?',
    [channelId],
  );
  await db.query(
    `UPDATE scheduler
     SET status = 'done', fortschritt = 100,
         nachricht = ?, finished_at = NOW()
     WHERE id = ?`,
    [
      String(channel?.nachricht || `Fertig: ${result.assigned} zugeordnet`).slice(0, 255),
      job.id,
    ],
  );
  log(`Auftrag ${job.id} fertig.`);
}

async function main() {
  log(`Worker gestartet (Poll ${POLL_MS} ms, Limit ${LIMIT} Videos).`);

  // Nach einem Absturz hängen gebliebene Aufträge erneut einreihen.
  await db.query(
    `UPDATE scheduler
     SET status = 'queued', fortschritt = 0, nachricht = 'Neu gestartet'
     WHERE typ = 'youtube-import' AND status = 'running'`,
  );

  while (!stopping) {
    let job = null;
    try {
      job = await claimJob();
      if (!job) {
        await sleep(POLL_MS);
        continue;
      }
      await processJob(job);
    } catch (error) {
      const message = String(error?.message || error);
      log(`Fehler: ${message}`);
      try {
        if (job?.id) {
          await db.query(
            `UPDATE scheduler
             SET status = 'failed', nachricht = 'Import fehlgeschlagen',
                 fehler = ?, finished_at = NOW()
             WHERE id = ?`,
            [message.slice(0, 2000), job.id],
          );
        }
      } catch (_) {
        // Datenbank ggf. nicht erreichbar – nächster Durchlauf versucht es erneut.
      }
      await sleep(POLL_MS);
    }
  }

  log('Worker beendet.');
}

function shutdown(signal) {
  log(`${signal} empfangen, beende nach dem aktuellen Auftrag.`);
  stopping = true;
}

process.on('SIGINT', () => shutdown('SIGINT'));
process.on('SIGTERM', () => shutdown('SIGTERM'));

main().catch((error) => {
  console.error('[youtube-worker] Unerwarteter Fehler:', error);
  process.exit(1);
});

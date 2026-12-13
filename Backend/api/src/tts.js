'use strict';

/**
 * Lokale Sprachausgabe (TTS) für Erklär-Videos.
 *
 * Standard ist Piper ( neuronales TTS, läuft vollständig offline ).
 * Optional kann der Sprechtext vorher über ein lokales Ollama-Modell
 * angereichert werden; ist Ollama nicht erreichbar, wird der Prompt
 * regelbasiert aufbereitet. Es werden keine externen KI-Dienste aufgerufen.
 */

const { spawn } = require('child_process');
const fs = require('fs');
const path = require('path');

const DEFAULT_MODEL = 'de_DE-thorsten-medium.onnx';
const MAX_CHARS = 2400;

function piperBin() {
  if (process.env.PIPER_BIN) return process.env.PIPER_BIN;
  const venv = path.join(__dirname, '..', '.tools', 'piper-venv', 'bin', 'piper');
  if (fs.existsSync(venv)) return venv;
  return 'piper';
}

function piperModel() {
  if (process.env.PIPER_MODEL) return process.env.PIPER_MODEL;
  return path.join(__dirname, '..', 'models', 'piper', DEFAULT_MODEL);
}

function hasPiper() {
  const model = piperModel();
  if (!fs.existsSync(model)) return false;
  const bin = piperBin();
  if (bin.includes(path.sep)) return fs.existsSync(bin);
  return true;
}

/** Bereinigt Text für die Sprachausgabe (ohne Markdown, URLs, Emojis …). */
function cleanNarration(text) {
  let value = String(text || '')
    .replace(/```[\s\S]*?```/g, ' ')
    .replace(/`([^`]+)`/g, '$1')
    .replace(/!\[[^\]]*\]\([^)]*\)/g, ' ')
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/https?:\/\/\S+/g, ' ')
    .replace(/[*_#>~|]/g, ' ')
    .replace(/^[\s]*[-–•]\s+/gm, ' ')
    .replace(/\s+/g, ' ')
    .trim();

  if (value && !/[.!?]$/.test(value)) value += '.';
  if (value.length > MAX_CHARS) {
    value = `${value.slice(0, MAX_CHARS).replace(/\s+\S*$/, '')}.`;
  }
  return value;
}

/**
 * Reichert den Sprechtext über ein lokales Ollama-Modell an.
 * Fällt bei Fehlern still auf den bereinigten Prompt zurück.
 */
async function enrichNarration(text, targetSeconds) {
  const cleaned = cleanNarration(text);
  const base = (process.env.OLLAMA_URL || '').replace(/\/$/, '');
  if (!base || process.env.ERKLAERVIDEO_AI === '0') return cleaned;

  const model = process.env.ERKLAERVIDEO_AI_MODEL || 'llama3.2';
  const words = Math.max(20, Math.min(420, Math.round((targetSeconds || 60) * 2.2)));
  const prompt = [
    'Du schreibst den gesprochenen Text für ein kurzes deutsches Erklärvideo.',
    `Formuliere den folgenden Inhalt als natürlichen, gut sprechbaren Fließtext mit höchstens ${words} Wörtern.`,
    'Keine Überschriften, keine Aufzählungen, keine Regieanweisungen, keine Einleitung wie "Hier ist".',
    'Antworte ausschließlich mit dem Sprechtext.',
    '',
    cleaned,
  ].join('\n');

  try {
    const response = await fetch(`${base}/api/generate`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        model,
        prompt,
        stream: false,
        options: { temperature: 0.5, num_predict: 600 },
      }),
      signal: AbortSignal.timeout(30000),
    });
    if (!response.ok) return cleaned;
    const data = await response.json();
    const enriched = cleanNarration(data.response || '');
    return enriched.length >= 30 ? enriched : cleaned;
  } catch (_) {
    return cleaned;
  }
}

function run(command, args, input, timeoutMs) {
  return new Promise((resolve, reject) => {
    const child = spawn(command, args, { stdio: ['pipe', 'pipe', 'pipe'] });
    let stderr = '';
    const timer = setTimeout(() => {
      child.kill('SIGKILL');
      reject(new Error('TTS hat das Zeitlimit überschritten.'));
    }, timeoutMs);

    child.stderr.on('data', (chunk) => {
      stderr += chunk.toString();
      if (stderr.length > 3000) stderr = stderr.slice(-3000);
    });
    child.on('error', (error) => {
      clearTimeout(timer);
      reject(error);
    });
    child.on('close', (code) => {
      clearTimeout(timer);
      if (code === 0) return resolve();
      reject(new Error(`TTS fehlgeschlagen (Exit ${code}): ${stderr.slice(-500)}`));
    });

    if (input !== null && input !== undefined) child.stdin.end(input);
    else child.stdin.end();
  });
}

function probeDuration(file) {
  return new Promise((resolve) => {
    const child = spawn('ffprobe', [
      '-v', 'error', '-show_entries', 'format=duration',
      '-of', 'default=nw=1:nk=1', file,
    ], { stdio: ['ignore', 'pipe', 'ignore'] });

    let out = '';
    child.stdout.on('data', (data) => { out += data.toString(); });
    child.on('error', () => resolve(0));
    child.on('close', () => resolve(Number.parseFloat(out.trim()) || 0));
  });
}

async function synthesize(text, outputFile, lengthScale) {
  const args = [
    '-m', piperModel(),
    '-f', outputFile,
    '--length-scale', String(lengthScale),
  ];
  await run(piperBin(), args, text, 3 * 60 * 1000);
  if (!fs.existsSync(outputFile) || fs.statSync(outputFile).size === 0) {
    throw new Error('TTS hat keine Audiodatei erzeugt.');
  }
}

/**
 * Erzeugt eine WAV-Datei für den Sprechtext und passt das Sprechtempo grob an.
 * @returns {Promise<{ok:boolean, text:string, file?:string, duration?:number, reason?:string}>}
 */
async function generateNarration({ text, targetSeconds, outputFile }) {
  const spoken = await enrichNarration(text, targetSeconds);

  if (!hasPiper()) {
    return {
      ok: false,
      text: spoken,
      reason: 'Piper TTS ist nicht installiert (PIPER_BIN/PIPER_MODEL prüfen).',
    };
  }

  try {
    await synthesize(spoken, outputFile, 1);
    let duration = await probeDuration(outputFile);

    const target = Number(targetSeconds) || 0;
    if (target > 0 && duration > 0) {
      // Piper: größerer length-scale = langsamer. Auf 0,75–1,45 begrenzen.
      const scale = Math.min(1.45, Math.max(0.75, target / duration));
      if (Math.abs(scale - 1) > 0.08) {
        await synthesize(spoken, outputFile, scale);
        duration = await probeDuration(outputFile);
      }
    }

    return { ok: true, text: spoken, file: outputFile, duration };
  } catch (error) {
    return {
      ok: false,
      text: spoken,
      reason: error && error.message ? error.message : String(error),
    };
  }
}

module.exports = {
  cleanNarration,
  enrichNarration,
  generateNarration,
  hasPiper,
  piperBin,
  piperModel,
  probeDuration,
};

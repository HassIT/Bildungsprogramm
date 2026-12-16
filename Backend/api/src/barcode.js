'use strict';

const crypto = require('node:crypto');
const { execFile } = require('node:child_process');
const { promisify } = require('node:util');
const QRCode = require('qrcode');

const db = require('./db');

const execFileAsync = promisify(execFile);

const PREFIX = 'BDP-';

/** Erzeugt einen zufälligen, lesbaren Barcode-Code (z. B. BDP-A1B2-C3D4). */
function generateBarcodeCode() {
  const raw = crypto.randomBytes(4).toString('hex').toUpperCase();
  return `${PREFIX}${raw.slice(0, 4)}-${raw.slice(4, 8)}`;
}

/**
 * Stellt sicher, dass ein Benutzer einen eindeutigen Barcode-Code hat,
 * und liefert ihn zurück.
 */
async function ensureBarcodeCode(userId) {
  const existing = await db.one('SELECT barcode_code AS barcodeCode FROM users WHERE id = ?', [userId]);
  if (existing?.barcodeCode) return existing.barcodeCode;

  for (let attempt = 0; attempt < 20; attempt += 1) {
    const code = generateBarcodeCode();
    const taken = await db.one('SELECT id FROM users WHERE barcode_code = ?', [code]);
    if (taken) continue;
    await db.query('UPDATE users SET barcode_code = ? WHERE id = ? AND (barcode_code IS NULL OR barcode_code = \'\')', [code, userId]);
    const updated = await db.one('SELECT barcode_code AS barcodeCode FROM users WHERE id = ?', [userId]);
    if (updated?.barcodeCode) return updated.barcodeCode;
  }
  throw new Error('Konnte keinen eindeutigen Barcode erzeugen.');
}

/** Erzeugt ein QR-Code-PNG (Buffer) für den Code. */
function qrPng(code) {
  return QRCode.toBuffer(String(code), {
    type: 'png',
    width: 420,
    margin: 1,
    errorCorrectionLevel: 'M',
  });
}

/**
 * Liest den Inhalt eines QR-/Barcodes aus einer Bilddatei.
 * Liefert null, wenn kein Barcode erkannt wurde.
 */
async function decodeBarcodeFromFile(filePath) {
  try {
    const { stdout } = await execFileAsync(
      'zbarimg',
      ['--quiet', '--raw', filePath],
      { timeout: 20000, maxBuffer: 1024 * 1024 },
    );
    const text = String(stdout || '')
      .split(/\r?\n/)
      .map((line) => line.trim())
      .find((line) => line.length > 0);
    return text || null;
  } catch (error) {
    // zbarimg beendet sich mit Code 4, wenn kein Barcode gefunden wurde.
    if (error.code === 4 || error.killed) return null;
    if (error.code === 'ENOENT') {
      throw new Error('Barcode-Erkennung ist auf dem Server nicht verfügbar.');
    }
    // Andere Fehler (z. B. beschädigtes Bild) bedeuten ebenfalls: kein Barcode.
    return null;
  }
}

module.exports = {
  generateBarcodeCode,
  ensureBarcodeCode,
  qrPng,
  decodeBarcodeFromFile,
};

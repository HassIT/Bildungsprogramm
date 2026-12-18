'use strict';

const express = require('express');
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');
const multer = require('multer');
const config = require('../config');
const db = require('../db');
const { requireAuth } = require('../auth');
const { HttpError, asyncHandler, sendData } = require('../http');
const { ensureBarcodeCode } = require('../barcode');

const router = express.Router();

const SALT_ROUNDS = 10;
const MAX_AVATAR_BYTES = 5 * 1024 * 1024;
const AVATAR_TYPES = {
  'image/jpeg': '.jpg',
  'image/jpg': '.jpg',
  'image/png': '.png',
  'image/webp': '.webp',
  'image/gif': '.gif',
};

function publicMediaPath(absPath) {
  return path.relative(config.mediaDir, absPath).split(path.sep).join('/');
}

function removeMediaFile(relativePath) {
  if (!relativePath) return;
  const absPath = path.join(config.mediaDir, relativePath);
  fs.unlink(absPath, () => {});
}

function avatarDir(userId) {
  return path.join(config.mediaDir, 'avatars', String(userId));
}

const avatarStorage = multer.diskStorage({
  destination(req, _file, cb) {
    const dir = avatarDir(req.user.id);
    fs.mkdir(dir, { recursive: true }, (err) => cb(err, dir));
  },
  filename(_req, file, cb) {
    const ext = AVATAR_TYPES[file.mimetype] || '.jpg';
    cb(null, `${crypto.randomUUID()}${ext}`);
  },
});

const avatarUpload = multer({
  storage: avatarStorage,
  limits: { files: 1, fileSize: MAX_AVATAR_BYTES },
  fileFilter(_req, file, cb) {
    if (AVATAR_TYPES[file.mimetype]) return cb(null, true);
    return cb(new HttpError(
      400,
      'invalid_file_type',
      'Das Profilbild muss ein Bild sein (JPG, PNG, WebP oder GIF).',
    ));
  },
});

function uploadAvatar(req, res, next) {
  avatarUpload.single('avatar')(req, res, (err) => {
    if (!err) return next();
    if (err instanceof multer.MulterError) {
      const message = err.code === 'LIMIT_FILE_SIZE'
        ? 'Das Profilbild ist zu groß (maximal 5 MB).'
        : `Upload fehlgeschlagen: ${err.message}`;
      return next(new HttpError(400, 'upload_error', message));
    }
    return next(err);
  });
}

const PROFILE_LANGUAGES = new Set(['de', 'en', 'es', 'pl', 'fr']);

function parseLanguageList(value) {
  if (!Array.isArray(value)) {
    throw new HttpError(400, 'validation_error', 'verstandeneSprachen muss eine Liste von Sprachcodes sein.');
  }
  const result = [];
  for (const entry of value) {
    const code = String(entry || '').trim().toLowerCase();
    if (!PROFILE_LANGUAGES.has(code)) {
      throw new HttpError(400, 'validation_error', `Unbekannter Sprachcode: ${entry}`);
    }
    if (!result.includes(code)) result.push(code);
  }
  if (result.length === 0) {
    throw new HttpError(400, 'validation_error', 'Bitte mindestens eine Sprache auswählen.');
  }
  return result.join(',');
}

function languageListFromDb(value) {
  const result = String(value || '')
    .split(',')
    .map((code) => code.trim().toLowerCase())
    .filter((code) => PROFILE_LANGUAGES.has(code));
  return result.length ? [...new Set(result)] : ['de'];
}

/** Hash mit Salt – gibt { hash, salt } als hex-encoded Strings zurück. */
function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const hash = crypto.pbkdf2Sync(password, salt, 100000, 64, 'sha512').toString('hex');
  return { hash, salt };
}

/** Prüft ein Passwort gegen Hash + Salt. */
async function verifyPassword(password, hash, salt) {
  const computed = crypto.pbkdf2Sync(password, salt, 100000, 64, 'sha512').toString('hex');
  return computed === hash;
}

/** Session-Token generieren. */
function generateToken() {
  return crypto.randomBytes(32).toString('hex');
}

router.post('/register', asyncHandler(async (req, res) => {
  const { email, password, firstName, lastName, phone, role } = req.body;

  if (!email || !password) {
    throw new HttpError(400, 'missing_fields', 'Email und Passwort werden benötigt.');
  }

  const existing = await db.one('SELECT id FROM users WHERE email = ?', [email]);
  if (existing) throw new HttpError(409, 'conflict', 'Ein Benutzer mit dieser E-Mail existiert bereits.');

  const { hash, salt } = hashPassword(password);
  const token = generateToken();

  const result = await db.query(
    `INSERT INTO users (email, password_hash, password_salt, first_name, last_name, phone, role, auth_token, token_expires_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, DATE_ADD(NOW(), INTERVAL 30 DAY))`,
    [email, hash, salt, firstName || null, lastName || null, phone || null, role || 'teilnehmer', token, new Date(Date.now() + 30 * 864e5)],
  );

  const barcodeCode = await ensureBarcodeCode(result.insertId);
  const user = await db.one(
    'SELECT id, email, first_name, last_name, phone, avatar_path, verstandene_sprachen, role, barcode_code, deputies_enabled, created_at, updated_at FROM users WHERE id = ?',
    [result.insertId],
  );

  res.status(201).json({
    data: {
      ...user,
      firstName: user.first_name,
      lastName: user.last_name,
      avatarPath: user.avatar_path,
      verstandeneSprachen: languageListFromDb(user.verstandene_sprachen),
      barcodeCode,
      deputiesEnabled: Boolean(user.deputies_enabled),
      authToken: token,
    },
  });
}));

router.post('/login', asyncHandler(async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    throw new HttpError(400, 'missing_fields', 'Email und Passwort werden benötigt.');
  }

  const user = await db.one(
    'SELECT id, email, password_hash, password_salt, first_name, last_name, phone, avatar_path, verstandene_sprachen, role, barcode_code, deputies_enabled, auth_token, token_expires_at FROM users WHERE email = ?',
    [email],
  );
  if (!user) throw new HttpError(401, 'invalid_credentials', 'E-Mail oder Passwort ist falsch.');

  const valid = await verifyPassword(password, user.password_hash, user.password_salt);
  if (!valid) throw new HttpError(401, 'invalid_credentials', 'E-Mail oder Passwort ist falsch.');

  const barcodeCode = await ensureBarcodeCode(user.id);
  const newToken = generateToken();
  await db.query(
    'UPDATE users SET auth_token = ?, token_expires_at = DATE_ADD(NOW(), INTERVAL 30 DAY) WHERE id = ?',
    [newToken, user.id],
  );

  res.json({
    data: {
      id: user.id,
      email: user.email,
      firstName: user.first_name,
      lastName: user.last_name,
      phone: user.phone,
      avatarPath: user.avatar_path,
      verstandeneSprachen: languageListFromDb(user.verstandene_sprachen),
      role: user.role,
      barcodeCode,
      deputiesEnabled: Boolean(user.deputies_enabled),
      authToken: newToken,
    },
  });
}));

router.get('/me', asyncHandler(async (req, res) => {
  const token = req.headers.authorization?.replace('Bearer ', '');
  if (!token) throw new HttpError(401, 'unauthenticated', 'Nicht authentifiziert.');

  const user = await db.one(
    'SELECT id, email, first_name, last_name, phone, avatar_path, verstandene_sprachen, role, barcode_code, deputies_enabled, created_at, updated_at FROM users WHERE auth_token = ? AND token_expires_at > NOW()',
    [token],
  );
  if (!user) throw new HttpError(401, 'unauthenticated', 'Ungültiger oder abgelaufener Token.');

  const barcodeCode = user.barcode_code || await ensureBarcodeCode(user.id);
  res.json({
    data: {
      ...user,
      firstName: user.first_name,
      lastName: user.last_name,
      avatarPath: user.avatar_path,
      verstandeneSprachen: languageListFromDb(user.verstandene_sprachen),
      barcodeCode,
      deputiesEnabled: Boolean(user.deputies_enabled),
    },
  });
}));

router.patch('/profile', asyncHandler(async (req, res) => {
  const token = req.headers.authorization?.replace('Bearer ', '');
  if (!token) throw new HttpError(401, 'unauthenticated', 'Nicht authentifiziert.');

  const user = await db.one('SELECT id FROM users WHERE auth_token = ? AND token_expires_at > NOW()', [token]);
  if (!user) throw new HttpError(401, 'unauthenticated', 'Ungültiger oder abgelaufener Token.');

  const { firstName, lastName, phone, email, verstandeneSprachen } = req.body;

  const updates = [];
  const params = [];
  if (firstName !== undefined) { updates.push('first_name = ?'); params.push(firstName); }
  if (lastName !== undefined) { updates.push('last_name = ?'); params.push(lastName); }
  if (phone !== undefined) { updates.push('phone = ?'); params.push(phone); }
  if (email !== undefined) { updates.push('email = ?'); params.push(email); }
  if (verstandeneSprachen !== undefined) {
    updates.push('verstandene_sprachen = ?');
    params.push(parseLanguageList(verstandeneSprachen));
  }

  if (updates.length) {
    params.push(user.id);
    await db.query(`UPDATE users SET ${updates.join(', ')}, updated_at = NOW() WHERE id = ?`, params);
  }

  const updated = await db.one(
    'SELECT id, email, first_name, last_name, phone, avatar_path, verstandene_sprachen, role, barcode_code, deputies_enabled, created_at, updated_at FROM users WHERE id = ?',
    [user.id],
  );
  const barcodeCode = updated.barcode_code || await ensureBarcodeCode(updated.id);

  res.json({
    data: {
      ...updated,
      firstName: updated.first_name,
      lastName: updated.last_name,
      avatarPath: updated.avatar_path,
      verstandeneSprachen: languageListFromDb(updated.verstandene_sprachen),
      barcodeCode,
      deputiesEnabled: Boolean(updated.deputies_enabled),
    },
  });
}));

/** Profilbild hochladen (multipart: Feld `avatar`, max. 5 MB). */
router.post('/avatar', requireAuth, uploadAvatar, asyncHandler(async (req, res) => {
  if (!req.file) throw new HttpError(400, 'upload_error', 'Bitte ein Profilbild auswählen.');

  const existing = await db.one(
    'SELECT avatar_path AS avatarPath FROM users WHERE id = ?',
    [req.user.id],
  );
  const relative = publicMediaPath(req.file.path);
  await db.query('UPDATE users SET avatar_path = ? WHERE id = ?', [relative, req.user.id]);
  removeMediaFile(existing?.avatarPath);

  sendData(res, { avatarPath: relative });
}));

/** Profilbild entfernen. */
router.delete('/avatar', requireAuth, asyncHandler(async (req, res) => {
  const existing = await db.one(
    'SELECT avatar_path AS avatarPath FROM users WHERE id = ?',
    [req.user.id],
  );
  await db.query('UPDATE users SET avatar_path = NULL WHERE id = ?', [req.user.id]);
  removeMediaFile(existing?.avatarPath);
  res.status(204).end();
}));

router.post('/geolocation', asyncHandler(async (req, res) => {
  const token = req.headers.authorization?.replace('Bearer ', '');
  if (!token) throw new HttpError(401, 'unauthenticated', 'Nicht authentifiziert.');

  const user = await db.one('SELECT id FROM users WHERE auth_token = ? AND token_expires_at > NOW()', [token]);
  if (!user) throw new HttpError(401, 'unauthenticated', 'Ungültiger oder abgelaufener Token.');

  const { latitude, longitude, accuracy, timestamp } = req.body;

  if (latitude == null || longitude == null) {
    throw new HttpError(400, 'missing_fields', 'Breiten- und Längengrad werden benötigt.');
  }

  const result = await db.query(
    'INSERT INTO geolocation_logs (user_id, latitude, longitude, accuracy, recorded_at) VALUES (?, ?, ?, ?, NOW())',
    [user.id, latitude, longitude, accuracy || null],
  );

  res.status(201).json({ data: { id: result.insertId, recordedAt: new Date().toISOString() } });
}));

router.post('/logout', asyncHandler(async (req, res) => {
  const token = req.headers.authorization?.replace('Bearer ', '');
  if (token) {
    await db.query('UPDATE users SET auth_token = NULL, token_expires_at = NOW() WHERE auth_token = ?', [token]);
  }
  res.json({ data: { loggedOut: true } });
}));

module.exports = router;

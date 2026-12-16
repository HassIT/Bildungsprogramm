'use strict';

const express = require('express');
const crypto = require('crypto');
const db = require('../db');
const { HttpError, asyncHandler, sendData } = require('../http');
const { ensureBarcodeCode } = require('../barcode');

const router = express.Router();

const SALT_ROUNDS = 10;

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
    'SELECT id, email, first_name, last_name, phone, role, barcode_code, deputies_enabled, created_at, updated_at FROM users WHERE id = ?',
    [result.insertId],
  );

  res.status(201).json({
    data: {
      ...user,
      firstName: user.first_name,
      lastName: user.last_name,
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
    'SELECT id, email, password_hash, password_salt, first_name, last_name, phone, role, barcode_code, deputies_enabled, auth_token, token_expires_at FROM users WHERE email = ?',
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
    'SELECT id, email, first_name, last_name, phone, role, barcode_code, deputies_enabled, created_at, updated_at FROM users WHERE auth_token = ? AND token_expires_at > NOW()',
    [token],
  );
  if (!user) throw new HttpError(401, 'unauthenticated', 'Ungültiger oder abgelaufener Token.');

  const barcodeCode = user.barcode_code || await ensureBarcodeCode(user.id);
  res.json({
    data: {
      ...user,
      firstName: user.first_name,
      lastName: user.last_name,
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

  const { firstName, lastName, phone, email } = req.body;

  const updates = [];
  const params = [];
  if (firstName !== undefined) { updates.push('first_name = ?'); params.push(firstName); }
  if (lastName !== undefined) { updates.push('last_name = ?'); params.push(lastName); }
  if (phone !== undefined) { updates.push('phone = ?'); params.push(phone); }
  if (email !== undefined) { updates.push('email = ?'); params.push(email); }

  if (updates.length) {
    params.push(user.id);
    await db.query(`UPDATE users SET ${updates.join(', ')}, updated_at = NOW() WHERE id = ?`, params);
  }

  const updated = await db.one(
    'SELECT id, email, first_name, last_name, phone, role, barcode_code, deputies_enabled, created_at, updated_at FROM users WHERE id = ?',
    [user.id],
  );
  const barcodeCode = updated.barcode_code || await ensureBarcodeCode(updated.id);

  res.json({
    data: {
      ...updated,
      firstName: updated.first_name,
      lastName: updated.last_name,
      barcodeCode,
      deputiesEnabled: Boolean(updated.deputies_enabled),
    },
  });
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

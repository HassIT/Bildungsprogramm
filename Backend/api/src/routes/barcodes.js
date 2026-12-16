'use strict';

const express = require('express');
const db = require('../db');
const { qrPng } = require('../barcode');
const { HttpError, asyncHandler } = require('../http');

const router = express.Router();

/** Liefert den QR-Code zu einem Barcode-Code als PNG. */
router.get('/:code', asyncHandler(async (req, res) => {
  const code = String(req.params.code || '').trim().toUpperCase();
  if (!code) throw new HttpError(404, 'not_found', 'Barcode nicht gefunden.');

  const user = await db.one(
    'SELECT id FROM users WHERE barcode_code = ? AND deleted_at IS NULL',
    [code],
  );
  if (!user) throw new HttpError(404, 'not_found', 'Barcode nicht gefunden.');

  const png = await qrPng(code);
  res.set('Content-Type', 'image/png');
  res.set('Cache-Control', 'public, max-age=3600');
  res.send(png);
}));

module.exports = router;

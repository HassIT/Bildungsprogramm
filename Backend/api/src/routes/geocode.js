'use strict';

const express = require('express');
const { requireAuth } = require('../auth');
const { HttpError, asyncHandler, sendData } = require('../http');
const geocode = require('../geocode');

const router = express.Router();

/**
 * Adresssuche für Termine: `GET /api/geocode?q=...`
 * Liefert bis zu 5 Treffer mit Anzeigename und Koordinaten.
 */
router.get('/', requireAuth, asyncHandler(async (req, res) => {
  const query = String(req.query.q || '').trim();
  if (query.length < 3) {
    throw new HttpError(400, 'validation_error', 'Suchbegriff muss mindestens 3 Zeichen lang sein.');
  }
  if (query.length > 300) {
    throw new HttpError(400, 'validation_error', 'Suchbegriff darf maximal 300 Zeichen lang sein.');
  }

  let results;
  try {
    results = await geocode.searchAddress(query, { limit: 5 });
  } catch (_error) {
    throw new HttpError(
      502,
      'geocoding_unavailable',
      'Adresse konnte nicht ermittelt werden. Bitte später erneut versuchen.',
    );
  }

  sendData(res, results, { total: results.length });
}));

module.exports = router;

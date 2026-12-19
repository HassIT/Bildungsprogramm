'use strict';

const express = require('express');
const { HttpError, asyncHandler, intParam, sendData } = require('../http');
const db = require('../db');
const { DIALOG_LANGUAGE_CODES } = require('../languages');

const router = express.Router();

const IMPORT_LANGUAGES = new Set(DIALOG_LANGUAGE_CODES);

function parseSprache(value) {
  if (value === undefined || value === null || String(value).trim() === '') return 'de';
  const code = String(value).trim().toLowerCase();
  if (!IMPORT_LANGUAGES.has(code)) {
    throw new HttpError(400, 'validation_error', 'sprache muss ein gültiger Sprachcode sein (de, en, es, pl, fr).');
  }
  return code;
}

function languageList(value, fallback = 'de') {
  const result = [];
  for (const part of String(value || '').split(',')) {
    const code = part.trim().toLowerCase();
    if (IMPORT_LANGUAGES.has(code) && !result.includes(code)) result.push(code);
  }
  if (result.length === 0) {
    const source = IMPORT_LANGUAGES.has(String(fallback || '').toLowerCase())
      ? String(fallback).toLowerCase()
      : 'de';
    result.push(source);
  }
  return result;
}

// ---------------------------------------------------------------------------
// POST /api/youtube-channels – Kanal-Import anstoßen
// ---------------------------------------------------------------------------
// Der eigentliche Import läuft asynchron im `youtube-worker`. Die Antwort
// enthält den Kanal sofort, die App pollt anschließend /status.
// ---------------------------------------------------------------------------
router.post('/', asyncHandler(async (req, res) => {
  const urlOrId = (typeof req.body.urlOrId === 'string' && req.body.urlOrId.trim()) || '';
  if (!urlOrId) {
    throw new HttpError(400, 'validation_error', 'Bitte eine YouTube-Kanal-URL oder Kanal-ID eingeben.');
  }
  const sprache = parseSprache(req.body?.sprache);

  const kanalUrl = extractKanalUrl(urlOrId);
  const atMatch = kanalUrl.match(/youtube\.com\/@([^/?#]+)/);
  const displayName = atMatch ? `@${atMatch[1]}` : kanalUrl;

  const existing = await db.one(
    'SELECT * FROM youtube_channels WHERE kanal_url = ?',
    [kanalUrl],
  );

  let channelId;
  if (existing) {
    const activeJob = await db.one(
      `SELECT id FROM scheduler
       WHERE typ = 'youtube-import' AND status IN ('queued', 'running')
         AND ergebnis_id = ?`,
      [existing.id],
    );
    if (activeJob || existing.status === 'importing' || existing.status === 'analysing') {
      throw new HttpError(400, 'already_importing', 'Dieser Kanal wird bereits importiert.');
    }

    channelId = existing.id;
    await db.query(
      `UPDATE youtube_channels
       SET sprache = ?, status = 'pending', fortschritt = 0, nachricht = 'In der Warteschlange',
           fehler = NULL, finished_at = NULL
       WHERE id = ?`,
      [sprache, channelId],
    );
  } else {
    const result = await db.query(
      `INSERT INTO youtube_channels (kanal_url, kanal_name, sprache, status, nachricht)
       VALUES (?, ?, ?, 'pending', 'In der Warteschlange')`,
      [kanalUrl, displayName.slice(0, 255) || 'Unbekannter Kanal', sprache],
    );
    channelId = result.insertId;
  }

  await db.query(
    `INSERT INTO scheduler (typ, status, prompt, titel, ergebnis_id)
     VALUES ('youtube-import', 'queued', ?, ?, ?)`,
    [kanalUrl, 'YouTube-Import', channelId],
  );

  const channel = await db.one('SELECT * FROM youtube_channels WHERE id = ?', [channelId]);
  sendData(res, normalizeChannel(channel));
}));

// ---------------------------------------------------------------------------
// GET /api/youtube-channels – Liste aller importierten Kanäle
// ---------------------------------------------------------------------------
router.get('/', asyncHandler(async (req, res) => {
  const rows = await db.query('SELECT * FROM youtube_channels ORDER BY created_at DESC');
  sendData(res, rows.map(normalizeChannel));
}));

// ---------------------------------------------------------------------------
// GET /api/youtube-channels/:id – Kanal-Details mit Videos
// ---------------------------------------------------------------------------
router.get('/:id', asyncHandler(async (req, res) => {
  const id = parseId(req.params.id);
  const channel = await db.one('SELECT * FROM youtube_channels WHERE id = ?', [id]);
  if (!channel) throw new HttpError(404, 'not_found', 'Kanal nicht gefunden.');

  const videos = await loadVideos(id);
  sendData(res, { ...normalizeChannel(channel), videos: videos.map(normalizeVideo) });
}));

// ---------------------------------------------------------------------------
// GET /api/youtube-channels/:id/status – Import-Status
// ---------------------------------------------------------------------------
router.get('/:id/status', asyncHandler(async (req, res) => {
  const id = parseId(req.params.id);
  const channel = await db.one('SELECT * FROM youtube_channels WHERE id = ?', [id]);
  if (!channel) throw new HttpError(404, 'not_found', 'Kanal nicht gefunden.');
  sendData(res, {
    id: channel.id,
    status: channel.status,
    fortschritt: channel.fortschritt,
    nachricht: channel.nachricht,
    fehler: channel.fehler,
    videoCount: channel.video_count,
    finishedAt: channel.finished_at,
  });
}));

// ---------------------------------------------------------------------------
// GET /api/youtube-channels/:id/videos – Videos eines Kanals
// ---------------------------------------------------------------------------
router.get('/:id/videos', asyncHandler(async (req, res) => {
  const id = parseId(req.params.id);
  const limit = intParam(req.query.limit, 100, { min: 1, max: 500 });
  const offset = intParam(req.query.offset, 0, { min: 0 });
  const videos = await db.query(
    `SELECT v.*, t.titel AS assigned_tree_titel, s.titel AS proposed_tree_titel
     FROM youtube_channel_videos v
     LEFT JOIN joshua_tree t ON t.id = v.assigned_tree_id
     LEFT JOIN joshua_tree s ON s.id = v.vorgeschlagener_tree_id
     WHERE v.kanal_id = ?
     ORDER BY v.veroeffentlicht DESC
     LIMIT ? OFFSET ?`,
    [id, limit, offset],
  );
  sendData(res, videos.map(normalizeVideo));
}));

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

function parseId(value) {
  const id = intParam(value, NaN, { min: 1 });
  if (!Number.isFinite(id)) {
    throw new HttpError(400, 'validation_error', 'id muss eine positive Ganzzahl sein.');
  }
  return id;
}

function loadVideos(channelId) {
  return db.query(
    `SELECT v.*, t.titel AS assigned_tree_titel, s.titel AS proposed_tree_titel
     FROM youtube_channel_videos v
     LEFT JOIN joshua_tree t ON t.id = v.assigned_tree_id
     LEFT JOIN joshua_tree s ON s.id = v.vorgeschlagener_tree_id
     WHERE v.kanal_id = ?
     ORDER BY v.veroeffentlicht DESC`,
    [channelId],
  );
}

function extractKanalUrl(input) {
  const trimmed = input.trim();
  if (/^UC[a-zA-Z0-9_-]{22}$/.test(trimmed)) {
    return `https://www.youtube.com/channel/${trimmed}`;
  }
  const channelMatch = trimmed.match(/youtube\.com\/channel\/([^/?#]+)/);
  if (channelMatch) return `https://www.youtube.com/channel/${channelMatch[1]}`;

  const standaloneAt = trimmed.match(/^@([^/?#\s]+)$/);
  if (standaloneAt) return `https://www.youtube.com/@${standaloneAt[1]}`;

  const userMatch = trimmed.match(/youtube\.com\/(@[^/?#]+)/);
  if (userMatch) return `https://www.youtube.com/${userMatch[1]}`;

  const customMatch = trimmed.match(/youtube\.com\/(c\/[^/?#]+|user\/[^/?#]+)/);
  if (customMatch) return `https://www.youtube.com/${customMatch[1]}`;

  if (trimmed.startsWith('http')) return trimmed;
  return `https://www.youtube.com/@${encodeURIComponent(trimmed)}`;
}

function normalizeChannel(row) {
  return {
    id: row.id,
    kanalId: row.kanal_id,
    kanalName: row.kanal_name,
    kanalUrl: row.kanal_url,
    kanalBanner: row.kanal_banner,
    kanalBeschreibung: row.kanal_beschreibung,
    sprache: row.sprache || 'de',
    status: row.status,
    fortschritt: row.fortschritt,
    nachricht: row.nachricht,
    fehler: row.fehler,
    videoCount: row.video_count,
    createdAt: row.created_at,
    finishedAt: row.finished_at,
  };
}

function normalizeVideo(row) {
  return {
    id: row.id,
    kanalId: row.kanal_id,
    videoId: row.video_id,
    titel: row.titel,
    beschreibung: row.beschreibung,
    transkript: row.transkript,
    kanal: row.kanal,
    dauer: row.dauer,
    thumbnailUrl: row.thumbnail_url,
    url: row.url,
    sprache: row.sprache || 'de',
    sprachen: languageList(row.sprachen, row.sprache || 'de'),
    empfohlenesMindestalter: row.empfohlenes_mindestalter,
    aufrufe: row.aufrufe,
    veroeffentlicht: row.veroeffentlicht,
    analyseStatus: row.analyse_status,
    assignedTreeId: row.assigned_tree_id,
    assignedTreeTitel: row.assigned_tree_titel || null,
    vorgeschlagenerTreeId: row.vorgeschlagener_tree_id,
    vorgeschlagenerTreeTitel: row.proposed_tree_titel || null,
    zugeordnetesFach: row.zugeordnetes_fach,
    konfidenz: row.konfidenz === null || row.konfidenz === undefined
      ? null
      : Number(row.konfidenz),
    analyseNotiz: row.analyse_notiz,
    assignedAt: row.assigned_at,
    ahText: row.ahtext,
  };
}

module.exports = router;

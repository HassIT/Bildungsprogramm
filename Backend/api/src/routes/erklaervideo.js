'use strict';

const crypto = require('crypto');
const fs = require('fs');
const path = require('path');
const express = require('express');
const multer = require('multer');

const config = require('../config');
const db = require('../db');
const { resolveUser, requireAuth } = require('../auth');
const { HttpError, asyncHandler, intParam, sendData } = require('../http');
const { matchTopic, canEditTopic } = require('../topics');
const { trackContentAccess, setContentUnderstood } = require('../content_access');

const router = express.Router();

const MEDIA_ROOT = path.join(config.mediaDir, 'erklaervideo');
const UPLOAD_ROOT = path.join(MEDIA_ROOT, 'uploads');
const MAX_IMAGES = 12;
const MAX_IMAGE_BYTES = 25 * 1024 * 1024;
const MAX_VIDEO_BYTES = 200 * 1024 * 1024;

const IMAGE_TYPES = {
  'image/jpeg': '.jpg',
  'image/png': '.png',
  'image/webp': '.webp',
  'image/gif': '.gif',
};

const VIDEO_TYPES = {
  'video/mp4': '.mp4',
  'video/webm': '.webm',
  'video/quicktime': '.mov',
  'video/x-matroska': '.mkv',
};

fs.mkdirSync(UPLOAD_ROOT, { recursive: true });

const storage = multer.diskStorage({
  destination(req, _file, cb) {
    if (!req.uploadId) {
      req.uploadId = crypto.randomUUID();
      req.uploadDir = path.join(UPLOAD_ROOT, req.uploadId);
    }
    fs.mkdir(req.uploadDir, { recursive: true }, (err) => cb(err, req.uploadDir));
  },
  filename(_req, file, cb) {
    const ext = IMAGE_TYPES[file.mimetype] || VIDEO_TYPES[file.mimetype] || '.bin';
    cb(null, `${crypto.randomBytes(8).toString('hex')}${ext}`);
  },
});

const upload = multer({
  storage,
  limits: {
    files: MAX_IMAGES + 1,
    fileSize: MAX_VIDEO_BYTES,
    fields: 10,
  },
  fileFilter(_req, file, cb) {
    if (file.fieldname === 'images' && IMAGE_TYPES[file.mimetype]) return cb(null, true);
    if (file.fieldname === 'video' && VIDEO_TYPES[file.mimetype]) return cb(null, true);
    return cb(new HttpError(
      400,
      'invalid_file_type',
      `Dateityp ${file.mimetype} wird nicht unterstützt (Bilder: JPG/PNG/WebP/GIF, Video: MP4/WebM/MOV/MKV).`,
    ));
  },
});

function uploadFields(req, res, next) {
  upload.fields([
    { name: 'images', maxCount: MAX_IMAGES },
    { name: 'video', maxCount: 1 },
  ])(req, res, (err) => {
    if (!err) return next();
    if (err instanceof multer.MulterError) {
      const message = err.code === 'LIMIT_FILE_SIZE'
        ? 'Eine Datei ist zu groß (Bilder max. 25 MB, Video max. 200 MB).'
        : `Upload fehlgeschlagen: ${err.message}`;
      return next(new HttpError(400, 'upload_error', message));
    }
    return next(err);
  });
}

function toPublicPath(absPath) {
  return path.relative(config.mediaDir, absPath).split(path.sep).join('/');
}

function taskRow(row) {
  let eingaben = [];
  if (row.eingaben) {
    try {
      eingaben = JSON.parse(row.eingaben);
    } catch (_) {
      eingaben = [];
    }
  }
  return {
    id: row.id,
    typ: row.typ,
    status: row.status,
    fortschritt: row.fortschritt,
    nachricht: row.nachricht,
    prompt: row.prompt,
    titel: row.titel,
    dauerSekunden: row.dauer_sekunden,
    eingaben,
    ergebnisId: row.ergebnis_id,
    fehler: row.fehler,
    createdAt: row.created_at,
    startedAt: row.started_at,
    finishedAt: row.finished_at,
  };
}

function videoRow(row) {
  return {
    id: row.id,
    schedulerId: row.scheduler_id,
    titel: row.titel,
    prompt: row.prompt,
    sprachtext: row.sprachtext,
    dateiname: row.dateiname,
    thumbnail: row.thumbnail,
    mimeType: row.mime_type,
    dauerSekunden: row.dauer_sekunden,
    groesseBytes: row.groesse_bytes,
    breite: row.breite,
    hoehe: row.hoehe,
    status: row.status,
    treeId: row.tree_id ?? null,
    topicSource: row.topic_source ?? null,
    createdBy: row.created_by ?? null,
    topicTitle: row.topic_titel ?? row.topicTitle ?? null,
    understood: Boolean(Number(row.understood ?? 0)),
    viewCount: Number(row.viewCount ?? row.view_count ?? 0),
    createdAt: row.created_at,
  };
}

/** Prüft und normalisiert eine optionale Wissensknoten-ID. */
async function parseTopicId(value) {
  if (value === null || value === '' || value === undefined) return null;
  const id = Number.parseInt(value, 10);
  if (!Number.isFinite(id) || id <= 0) {
    throw new HttpError(400, 'validation_error', 'treeId muss eine positive Ganzzahl sein.');
  }
  const node = await db.one('SELECT id FROM joshua_tree WHERE id = ?', [id]);
  if (!node) throw new HttpError(404, 'not_found', 'Wissensknoten nicht gefunden.');
  return id;
}

const videoSelect = `
  SELECT e.*, t.titel AS topic_titel,
         COALESCE(a.view_count, 0) AS viewCount,
         COALESCE(a.understood, 0) AS understood
  FROM erklaervideo e
  LEFT JOIN joshua_tree t ON t.id = e.tree_id
  LEFT JOIN user_content_access a
    ON a.content_type = 'erklaervideo'
   AND a.content_id = CAST(e.id AS CHAR) COLLATE utf8mb4_unicode_ci
   AND a.user_id = ?
`;

// ---------------------------------------------------------------------------
// POST /api/erklaervideo – Auftrag anlegen (multipart/form-data)
// ---------------------------------------------------------------------------
router.post('/', uploadFields, asyncHandler(async (req, res) => {
  const prompt = typeof req.body.prompt === 'string' ? req.body.prompt.trim() : '';
  if (prompt.length < 10) {
    throw new HttpError(400, 'validation_error', 'Bitte einen Prompt mit mindestens 10 Zeichen angeben.');
  }
  if (prompt.length > 8000) {
    throw new HttpError(400, 'validation_error', 'Der Prompt darf maximal 8000 Zeichen enthalten.');
  }

  const images = (req.files && req.files.images) || [];
  const videos = (req.files && req.files.video) || [];
  if (images.some((file) => file.size > MAX_IMAGE_BYTES)) {
    throw new HttpError(400, 'validation_error', 'Ein Referenzbild ist zu groß (max. 25 MB).');
  }

  const maxSeconds = config.erklaervideoMaxSekunden;
  let dauerSekunden = null;
  if (req.body.dauerSekunden !== undefined && String(req.body.dauerSekunden).trim() !== '') {
    const parsed = Number.parseInt(req.body.dauerSekunden, 10);
    if (!Number.isFinite(parsed) || parsed < 5 || parsed > maxSeconds) {
      throw new HttpError(
        400,
        'validation_error',
        `Die Videolänge muss zwischen 5 und ${maxSeconds} Sekunden liegen.`,
      );
    }
    dauerSekunden = parsed;
  }

  const eingaben = [
    ...images.map((file) => ({
      typ: 'bild',
      name: file.originalname,
      pfad: toPublicPath(file.path),
      mime: file.mimetype,
      groesse: file.size,
    })),
    ...videos.map((file) => ({
      typ: 'video',
      name: file.originalname,
      pfad: toPublicPath(file.path),
      mime: file.mimetype,
      groesse: file.size,
    })),
  ];

  const titel = (typeof req.body.titel === 'string' && req.body.titel.trim())
    || prompt.split(/\r?\n/)[0].slice(0, 120);

  const user = await resolveUser(req);
  let treeId = null;
  let topicSource = null;
  if (req.body.treeId !== undefined) {
    treeId = await parseTopicId(req.body.treeId);
    topicSource = treeId ? 'manual' : null;
  } else {
    const match = await matchTopic({ title: titel, description: prompt });
    if (match) {
      treeId = match.treeId;
      topicSource = 'auto';
    }
  }

  const result = await db.query(
    `INSERT INTO scheduler
       (typ, status, fortschritt, nachricht, prompt, titel, tree_id, topic_source,
        created_by, dauer_sekunden, eingaben)
     VALUES ('erklaervideo', 'queued', 0, 'In Warteschlange', ?, ?, ?, ?, ?, ?, ?)`,
    [prompt, titel, treeId, topicSource, user?.id ?? null, dauerSekunden, JSON.stringify(eingaben)],
  );

  const row = await db.one('SELECT * FROM scheduler WHERE id = ?', [result.insertId]);
  res.status(202);
  sendData(res, taskRow(row));
}));

// ---------------------------------------------------------------------------
// GET /api/erklaervideo – fertige Videos (neueste zuerst)
// ---------------------------------------------------------------------------
router.get('/', asyncHandler(async (req, res) => {
  const limit = intParam(req.query.limit, 50, { min: 1, max: 200 });
  const user = await resolveUser(req);
  const rows = await db.query(
    `${videoSelect}
     WHERE e.status = 'fertig'
     ORDER BY e.created_at DESC, e.id DESC
     LIMIT ?`,
    [user?.id ?? 0, limit],
  );
  sendData(res, rows.map(videoRow));
}));

// ---------------------------------------------------------------------------
// GET /api/erklaervideo/:id – Detail eines fertigen Videos
// ---------------------------------------------------------------------------
router.get('/:id', asyncHandler(async (req, res) => {
  const id = intParam(req.params.id, NaN, { min: 1 });
  if (!Number.isFinite(id)) {
    throw new HttpError(400, 'validation_error', 'id muss eine positive Ganzzahl sein.');
  }
  const user = await resolveUser(req);
  const row = await db.one(`${videoSelect} WHERE e.id = ?`, [user?.id ?? 0, id]);
  if (!row) throw new HttpError(404, 'not_found', 'Erklär-Video nicht gefunden.');
  let access = null;
  if (user) {
    access = await trackContentAccess(user.id, 'erklaervideo', id);
  }
  sendData(res, {
    ...videoRow(row),
    understood: Boolean(access?.understood ?? row.understood),
    viewCount: Number(access?.viewCount ?? row.viewCount) || 0,
  });
}));

/** Manuelle Themenzuordnung durch Erfasser, Stellvertreter oder Admin. */
router.patch('/:id/topic', requireAuth, asyncHandler(async (req, res) => {
  const id = intParam(req.params.id, NaN, { min: 1 });
  if (!Number.isFinite(id)) {
    throw new HttpError(400, 'validation_error', 'id muss eine positive Ganzzahl sein.');
  }
  const row = await db.one('SELECT id, created_by FROM erklaervideo WHERE id = ?', [id]);
  if (!row) throw new HttpError(404, 'not_found', 'Erklär-Video nicht gefunden.');
  if (req.body?.treeId === undefined) {
    throw new HttpError(400, 'validation_error', 'treeId ist erforderlich (Zahl oder null).');
  }
  const allowed = await canEditTopic(req.user, { createdBy: row.created_by });
  if (!allowed) {
    throw new HttpError(
      403,
      'forbidden',
      'Nur Erfasser, Stellvertreter oder Administratoren dürfen das Thema ändern.',
    );
  }
  const treeId = await parseTopicId(req.body.treeId);
  await db.query(
    'UPDATE erklaervideo SET tree_id = ?, topic_source = ? WHERE id = ?',
    [treeId, treeId ? 'manual' : null, id],
  );
  const updated = await db.one(`${videoSelect} WHERE e.id = ?`, [req.user.id, id]);
  sendData(res, videoRow(updated));
}));

/** Erklärvideo als "kapiert" abhaken oder Markierung entfernen. */
router.patch('/:id/understood', requireAuth, asyncHandler(async (req, res) => {
  const id = intParam(req.params.id, NaN, { min: 1 });
  if (!Number.isFinite(id)) {
    throw new HttpError(400, 'validation_error', 'id muss eine positive Ganzzahl sein.');
  }
  if (typeof req.body?.understood !== 'boolean') {
    throw new HttpError(400, 'validation_error', 'understood muss true oder false sein.');
  }
  const row = await db.one('SELECT id FROM erklaervideo WHERE id = ?', [id]);
  if (!row) throw new HttpError(404, 'not_found', 'Erklär-Video nicht gefunden.');
  const access = await setContentUnderstood(
    req.user.id,
    'erklaervideo',
    id,
    req.body.understood,
  );
  sendData(res, {
    contentType: 'erklaervideo',
    contentId: String(id),
    understood: access.understood,
    viewCount: access.viewCount,
  });
}));

// ---------------------------------------------------------------------------
// Scheduler-Router: GET /api/scheduler/:id – Fortschritt eines Auftrags
// ---------------------------------------------------------------------------
const schedulerRouter = express.Router();

schedulerRouter.get('/:id', asyncHandler(async (req, res) => {
  const id = intParam(req.params.id, NaN, { min: 1 });
  if (!Number.isFinite(id)) {
    throw new HttpError(400, 'validation_error', 'id muss eine positive Ganzzahl sein.');
  }
  const row = await db.one('SELECT * FROM scheduler WHERE id = ?', [id]);
  if (!row) throw new HttpError(404, 'not_found', 'Auftrag nicht gefunden.');

  let ergebnis = null;
  if (row.ergebnis_id) {
    const video = await db.one('SELECT * FROM erklaervideo WHERE id = ?', [row.ergebnis_id]);
    if (video) ergebnis = videoRow(video);
  }
  sendData(res, { ...taskRow(row), ergebnis });
}));

module.exports = router;
module.exports.schedulerRouter = schedulerRouter;
module.exports.IMAGE_TYPES = IMAGE_TYPES;
module.exports.VIDEO_TYPES = VIDEO_TYPES;
module.exports.MAX_IMAGE_BYTES = MAX_IMAGE_BYTES;

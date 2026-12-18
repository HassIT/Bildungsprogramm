'use strict';

const crypto = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');
const express = require('express');
const multer = require('multer');

const config = require('../config');
const db = require('../db');
const { requireAuth } = require('../auth');
const { ensureDocumentPreview, removeDocumentPreview } = require('../document_preview');
const { HttpError, asyncHandler, requireString, requireUuid, sendData } = require('../http');

const router = express.Router();

const MANAGER_ROLES = new Set(['admin', 'lehrer', 'organisator']);
const CONTENT_TYPES = ['dokument', 'video', 'test', 'sonstiges'];
const MAX_DOCUMENT_BYTES = 25 * 1024 * 1024;
const MAX_VIDEO_BYTES = 200 * 1024 * 1024;

const IMAGE_TYPES = {
  'image/jpeg': '.jpg',
  'image/png': '.png',
  'image/webp': '.webp',
  'image/gif': '.gif',
};

const DOCUMENT_TYPES = {
  'application/pdf': '.pdf',
  'text/plain': '.txt',
  'text/markdown': '.md',
  'text/csv': '.csv',
  'application/msword': '.doc',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document': '.docx',
  'application/vnd.oasis.opendocument.text': '.odt',
  'application/rtf': '.rtf',
  'application/vnd.ms-excel': '.xls',
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': '.xlsx',
  'application/vnd.oasis.opendocument.spreadsheet': '.ods',
  'application/vnd.ms-powerpoint': '.ppt',
  'application/vnd.openxmlformats-officedocument.presentationml.presentation': '.pptx',
  'application/vnd.oasis.opendocument.presentation': '.odp',
  ...IMAGE_TYPES,
};

const DOCUMENT_EXTENSIONS = new Set([
  '.pdf', '.txt', '.md', '.csv', '.rtf',
  '.doc', '.docx', '.odt',
  '.xls', '.xlsx', '.ods',
  '.ppt', '.pptx', '.odp',
  '.jpg', '.jpeg', '.png', '.webp', '.gif',
]);

const VIDEO_TYPES = {
  'video/mp4': '.mp4',
  'video/webm': '.webm',
  'video/quicktime': '.mov',
  'video/x-matroska': '.mkv',
};

const VIDEO_EXTENSIONS = new Set(['.mp4', '.webm', '.mov', '.mkv']);

function extensionFor(file) {
  const fromName = path.extname(file.originalname || '').toLowerCase();
  return fromName ||
    IMAGE_TYPES[file.mimetype] ||
    DOCUMENT_TYPES[file.mimetype] ||
    VIDEO_TYPES[file.mimetype] ||
    '.bin';
}

function isVideoFile(file) {
  const ext = path.extname(file.originalname || '').toLowerCase();
  return Boolean(VIDEO_TYPES[file.mimetype]) || VIDEO_EXTENSIONS.has(ext);
}

function isAllowedDocument(file) {
  const ext = path.extname(file.originalname || '').toLowerCase();
  return Boolean(DOCUMENT_TYPES[file.mimetype]) || DOCUMENT_EXTENSIONS.has(ext);
}

function isAllowedVideo(file) {
  const ext = path.extname(file.originalname || '').toLowerCase();
  return Boolean(VIDEO_TYPES[file.mimetype]) || VIDEO_EXTENSIONS.has(ext);
}

function publicPath(absPath) {
  return path.relative(config.mediaDir, absPath).split(path.sep).join('/');
}

function removeFile(relative) {
  if (!relative) return;
  const abs = path.join(config.mediaDir, relative);
  fs.unlink(abs, () => {});
}

const storage = multer.diskStorage({
  destination(req, _file, cb) {
    const yearId = String(req.params.id || 'tmp').replace(/[^a-zA-Z0-9-]/g, '');
    const dir = path.join(config.mediaDir, 'school-years', yearId);
    fs.mkdir(dir, { recursive: true }, (err) => cb(err, dir));
  },
  filename(_req, file, cb) {
    cb(null, `${crypto.randomUUID()}${extensionFor(file)}`);
  },
});

const upload = multer({
  storage,
  limits: { files: 1, fileSize: MAX_VIDEO_BYTES },
  fileFilter(_req, file, cb) {
    if (!isAllowedDocument(file) && !isAllowedVideo(file)) {
      return cb(new HttpError(
        400,
        'invalid_file_type',
        'Dieser Dateityp wird nicht unterstützt (Dokumente, Bilder oder Video).',
      ));
    }
    return cb(null, true);
  },
});

function uploadSingle(req, res, next) {
  upload.single('file')(req, res, (err) => {
    if (!err) return next();
    if (err instanceof multer.MulterError) {
      const message = err.code === 'LIMIT_FILE_SIZE'
        ? 'Die Datei ist zu groß (Video max. 200 MB, Dokumente max. 25 MB).'
        : `Upload fehlgeschlagen: ${err.message}`;
      return next(new HttpError(400, 'upload_error', message));
    }
    return next(err);
  });
}

function requireManager(req, res, next) {
  requireAuth(req, res, (err) => {
    if (err) return next(err);
    if (!MANAGER_ROLES.has(req.user.role)) {
      return next(new HttpError(
        403,
        'forbidden',
        'Nur Admin, Lehrer oder Organisatoren dürfen Schuljahre und Inhalte bearbeiten.',
      ));
    }
    return next();
  });
}

function canManage(user) {
  return Boolean(user && MANAGER_ROLES.has(user.role));
}

function yearRow(row) {
  return {
    id: row.id,
    name: row.name,
    sprache: row.sprache || 'de',
    startDate: row.start_date,
    endDate: row.end_date,
    active: Boolean(Number(row.is_active)),
    itemCount: Number(row.item_count || 0),
    createdBy: row.created_by ?? null,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

function itemRow(row) {
  return {
    id: row.id,
    schoolYearId: row.school_year_id,
    treeId: row.tree_id,
    treeTitle: row.tree_title ?? null,
    contentType: row.content_type,
    sprache: row.sprache || 'de',
    title: row.title,
    description: row.description,
    filePath: row.file_path,
    fileName: row.file_name,
    mimeType: row.mime_type,
    fileSizeBytes: row.file_size_bytes === null || row.file_size_bytes === undefined
      ? null
      : Number(row.file_size_bytes),
    videoUrl: row.video_url,
    quizQuestionCount: Number(row.quiz_question_count || 0),
    createdBy: row.created_by ?? null,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

function parseOptionalDate(value, name) {
  if (value === null || value === undefined || value === '') return null;
  const text = String(value).trim();
  if (!/^\d{4}-\d{2}-\d{2}$/.test(text)) {
    throw new HttpError(400, 'validation_error', `${name} muss im Format JJJJ-MM-TT angegeben werden.`);
  }
  const date = new Date(`${text}T00:00:00Z`);
  if (Number.isNaN(date.getTime())) {
    throw new HttpError(400, 'validation_error', `${name} ist kein gültiges Datum.`);
  }
  return text;
}

function parseContentType(value) {
  const type = String(value || '').trim();
  if (!CONTENT_TYPES.includes(type)) {
    throw new HttpError(
      400,
      'validation_error',
      `contentType muss einer von ${CONTENT_TYPES.join(', ')} sein.`,
    );
  }
  return type;
}

function parseSprache(value, fallback = 'de') {
  if (value === undefined || value === null || String(value).trim() === '') {
    return fallback;
  }
  const code = String(value).trim().toLowerCase();
  if (!/^[a-z]{2}(?:-[a-z]{2})?$/.test(code) || code.length > 10) {
    throw new HttpError(400, 'validation_error', 'sprache muss ein gültiger Sprachcode sein (z. B. de, en, es, pl, fr).');
  }
  return code;
}

async function parseTreeId(value) {
  const id = Number.parseInt(value, 10);
  if (!Number.isFinite(id) || id <= 0) {
    throw new HttpError(400, 'validation_error', 'treeId muss eine positive Ganzzahl sein.');
  }
  const node = await db.one('SELECT id FROM joshua_tree WHERE id = ?', [id]);
  if (!node) throw new HttpError(404, 'not_found', 'Fach im Wissensbaum nicht gefunden.');
  return id;
}

function parseQuiz(raw) {
  if (raw === undefined || raw === null || raw === '') return [];
  let parsed = raw;
  if (typeof raw === 'string') {
    const text = raw.trim();
    if (!text) return [];
    try {
      parsed = JSON.parse(text);
    } catch (_) {
      throw new HttpError(400, 'validation_error', 'Quizfragen sind kein gültiges JSON.');
    }
  }
  if (!Array.isArray(parsed)) {
    throw new HttpError(400, 'validation_error', 'Quizfragen müssen eine Liste sein.');
  }
  return parsed.map((question, qIndex) => {
    if (!question || typeof question !== 'object') {
      throw new HttpError(400, 'validation_error', `Frage ${qIndex + 1} ist ungültig.`);
    }
    const prompt = String(question.prompt || '').trim();
    if (!prompt) {
      throw new HttpError(400, 'validation_error', `Frage ${qIndex + 1} benötigt einen Text.`);
    }
    if (prompt.length > 2000) {
      throw new HttpError(400, 'validation_error', `Frage ${qIndex + 1} ist zu lang (max. 2000 Zeichen).`);
    }
    const explanation = String(question.explanation || '').trim() || null;
    if (explanation && explanation.length > 4000) {
      throw new HttpError(400, 'validation_error', `Erklärung zu Frage ${qIndex + 1} ist zu lang.`);
    }
    const rawOptions = Array.isArray(question.options) ? question.options : [];
    if (rawOptions.length < 2 || rawOptions.length > 8) {
      throw new HttpError(
        400,
        'validation_error',
        `Frage ${qIndex + 1} benötigt 2 bis 8 Antwortmöglichkeiten.`,
      );
    }
    const options = rawOptions.map((option, oIndex) => {
      const text = String(option && option.text ? option.text : '').trim();
      if (!text) {
        throw new HttpError(
          400,
          'validation_error',
          `Antwort ${oIndex + 1} zu Frage ${qIndex + 1} benötigt einen Text.`,
        );
      }
      if (text.length > 500) {
        throw new HttpError(400, 'validation_error', `Antwort ${oIndex + 1} ist zu lang (max. 500 Zeichen).`);
      }
      return { text, correct: option.correct === true || option.correct === 1 || option.correct === 'true' };
    });
    if (!options.some((option) => option.correct)) {
      throw new HttpError(
        400,
        'validation_error',
        `Frage ${qIndex + 1} benötigt mindestens eine richtige Antwort.`,
      );
    }
    return { prompt, explanation, options };
  });
}

async function replaceQuiz(itemId, quiz) {
  await db.query('DELETE FROM school_year_quiz_questions WHERE item_id = ?', [itemId]);
  for (let qIndex = 0; qIndex < quiz.length; qIndex += 1) {
    const question = quiz[qIndex];
    const result = await db.query(
      `INSERT INTO school_year_quiz_questions (item_id, prompt, explanation, sort_order)
       VALUES (?, ?, ?, ?)`,
      [itemId, question.prompt, question.explanation, qIndex + 1],
    );
    const questionId = result.insertId;
    for (let oIndex = 0; oIndex < question.options.length; oIndex += 1) {
      const option = question.options[oIndex];
      await db.query(
        `INSERT INTO school_year_quiz_options (question_id, text, is_correct, sort_order)
         VALUES (?, ?, ?, ?)`,
        [questionId, option.text, option.correct ? 1 : 0, oIndex + 1],
      );
    }
  }
}

async function loadYear(id) {
  const row = await db.one(
    `SELECT y.*,
            (SELECT COUNT(*) FROM school_year_items i
              WHERE i.school_year_id = y.id AND i.deleted_at IS NULL) AS item_count
     FROM school_years y WHERE y.id = ?`,
    [id],
  );
  return row || null;
}

async function loadItem(yearId, itemId, withCorrect = false) {
  const row = await db.one(
    `SELECT i.*, t.titel AS tree_title,
            (SELECT COUNT(*) FROM school_year_quiz_questions q WHERE q.item_id = i.id)
              AS quiz_question_count
     FROM school_year_items i
     LEFT JOIN joshua_tree t ON t.id = i.tree_id
     WHERE i.id = ? AND i.school_year_id = ? AND i.deleted_at IS NULL`,
    [itemId, yearId],
  );
  if (!row) return null;
  const item = itemRow(row);
  item.quiz = await loadQuizQuestions(itemId, withCorrect);
  return item;
}

async function loadQuizQuestions(itemId, withCorrect = false) {
  const questions = await db.query(
    `SELECT id, prompt, explanation, sort_order
     FROM school_year_quiz_questions
     WHERE item_id = ?
     ORDER BY sort_order ASC, id ASC`,
    [itemId],
  );
  if (questions.length === 0) return [];
  const ids = questions.map((question) => question.id);
  const marks = ids.map(() => '?').join(', ');
  const options = await db.query(
    `SELECT id, question_id, text, is_correct, sort_order
     FROM school_year_quiz_options
     WHERE question_id IN (${marks})
     ORDER BY sort_order ASC, id ASC`,
    ids,
  );
  const byQuestion = new Map();
  for (const option of options) {
    const list = byQuestion.get(option.question_id) || [];
    list.push({
      id: option.id,
      text: option.text,
      ...(withCorrect ? { correct: Boolean(Number(option.is_correct)) } : {}),
    });
    byQuestion.set(option.question_id, list);
  }
  return questions.map((question) => ({
    id: question.id,
    prompt: question.prompt,
    explanation: question.explanation,
    options: byQuestion.get(question.id) || [],
  }));
}

function validateFileForType(file, contentType) {
  if (!file) return;
  if (contentType === 'video') {
    if (!isAllowedVideo(file)) {
      throw new HttpError(
        400,
        'invalid_file_type',
        'Für Videos werden MP4, WebM, MOV oder MKV unterstützt.',
      );
    }
    return;
  }
  if (!isAllowedDocument(file)) {
    throw new HttpError(
      400,
      'invalid_file_type',
      'Für Dokumente/Tests werden PDF, Office-Dateien, Text oder Bilder unterstützt.',
    );
  }
  if (file.size > MAX_DOCUMENT_BYTES) {
    throw new HttpError(400, 'upload_error', 'Die Datei ist zu groß (maximal 25 MB).');
  }
}

function failWithFileCleanup(file, error) {
  if (file) removeFile(publicPath(file.path));
  return error;
}

// ---------------------------------------------------------------------------
// Schuljahre
// ---------------------------------------------------------------------------

/** Alle Schuljahre auflisten. */
router.get('/', requireAuth, asyncHandler(async (req, res) => {
  const params = [];
  let where = '';
  if (req.query.sprache !== undefined && String(req.query.sprache).trim() !== '') {
    where = 'WHERE y.sprache = ?';
    params.push(parseSprache(req.query.sprache));
  }
  const rows = await db.query(
    `SELECT y.*,
            (SELECT COUNT(*) FROM school_year_items i
              WHERE i.school_year_id = y.id AND i.deleted_at IS NULL) AS item_count
     FROM school_years y
     ${where}
     ORDER BY y.is_active DESC, y.start_date DESC, y.name ASC`,
    params,
  );
  sendData(res, rows.map(yearRow));
}));

/** Fächer aus dem Wissensbaum (Kinder der Hauptkategorien). */
router.get('/subjects', requireAuth, asyncHandler(async (_req, res) => {
  const rows = await db.query(
    `SELECT t.id, t.titel, t.parent_id, p.titel AS parent_titel, t.beschreibung
     FROM joshua_tree t
     JOIN joshua_tree p ON p.id = t.parent_id
     WHERE p.parent_id IS NULL
     ORDER BY p.titel ASC, t.titel ASC`,
  );
  sendData(res, rows.map((row) => ({
    id: row.id,
    titel: row.titel,
    parentId: row.parent_id,
    parentTitle: row.parent_titel,
    beschreibung: row.beschreibung,
  })));
}));

/** Neues Schuljahr anlegen. */
router.post('/', requireManager, asyncHandler(async (req, res) => {
  const name = requireString(req.body?.name, 'name', { max: 120 });
  const sprache = parseSprache(req.body?.sprache);
  const startDate = parseOptionalDate(req.body?.startDate, 'startDate');
  const endDate = parseOptionalDate(req.body?.endDate, 'endDate');
  if (startDate && endDate && startDate > endDate) {
    throw new HttpError(400, 'validation_error', 'Das Startdatum darf nicht nach dem Enddatum liegen.');
  }
  const active = req.body?.active === true || req.body?.active === 1 ? 1 : 0;
  const id = crypto.randomUUID();
  await db.query(
    `INSERT INTO school_years (id, name, sprache, start_date, end_date, is_active, created_by)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [id, name, sprache, startDate, endDate, active, req.user.id],
  );
  sendData(res.status(201), yearRow(await loadYear(id)));
}));

/** Schuljahr bearbeiten. */
router.patch('/:id', requireManager, asyncHandler(async (req, res) => {
  const id = requireUuid(req.params.id, 'id');
  const existing = await loadYear(id);
  if (!existing) throw new HttpError(404, 'not_found', 'Schuljahr nicht gefunden.');

  const updates = [];
  const params = [];
  if (req.body?.name !== undefined) {
    updates.push('name = ?');
    params.push(requireString(req.body.name, 'name', { max: 120 }));
  }
  if (req.body?.sprache !== undefined) {
    updates.push('sprache = ?');
    params.push(parseSprache(req.body.sprache, existing.sprache || 'de'));
  }
  if (req.body?.startDate !== undefined) {
    updates.push('start_date = ?');
    params.push(parseOptionalDate(req.body.startDate, 'startDate'));
  }
  if (req.body?.endDate !== undefined) {
    updates.push('end_date = ?');
    params.push(parseOptionalDate(req.body.endDate, 'endDate'));
  }
  if (req.body?.active !== undefined) {
    updates.push('is_active = ?');
    params.push(req.body.active === true || req.body.active === 1 ? 1 : 0);
  }
  if (updates.length) {
    params.push(id);
    await db.query(`UPDATE school_years SET ${updates.join(', ')} WHERE id = ?`, params);
  }
  sendData(res, yearRow(await loadYear(id)));
}));

/** Schuljahr mit allen Inhalten löschen. */
router.delete('/:id', requireManager, asyncHandler(async (req, res) => {
  const id = requireUuid(req.params.id, 'id');
  const existing = await loadYear(id);
  if (!existing) throw new HttpError(404, 'not_found', 'Schuljahr nicht gefunden.');
  const items = await db.query(
    'SELECT id, file_path FROM school_year_items WHERE school_year_id = ?',
    [id],
  );
  await db.query('DELETE FROM school_years WHERE id = ?', [id]);
  for (const item of items) {
    removeFile(item.file_path);
    await removeDocumentPreview(id, item.id);
  }
  res.status(204).end();
}));

/** Ein Schuljahr laden. */
router.get('/:id', requireAuth, asyncHandler(async (req, res) => {
  const id = requireUuid(req.params.id, 'id');
  const row = await loadYear(id);
  if (!row) throw new HttpError(404, 'not_found', 'Schuljahr nicht gefunden.');
  sendData(res, yearRow(row));
}));

// ---------------------------------------------------------------------------
// Inhalte eines Schuljahres
// ---------------------------------------------------------------------------

/** Inhalte eines Schuljahres (optional nach Fach und Typ gefiltert). */
router.get('/:id/items', requireAuth, asyncHandler(async (req, res) => {
  const yearId = requireUuid(req.params.id, 'id');
  const year = await loadYear(yearId);
  if (!year) throw new HttpError(404, 'not_found', 'Schuljahr nicht gefunden.');

  const where = ['i.school_year_id = ?', 'i.deleted_at IS NULL'];
  const params = [yearId];
  if (req.query.treeId !== undefined && String(req.query.treeId).trim() !== '') {
    const treeId = Number.parseInt(req.query.treeId, 10);
    if (!Number.isFinite(treeId) || treeId <= 0) {
      throw new HttpError(400, 'validation_error', 'treeId muss eine positive Ganzzahl sein.');
    }
    where.push('i.tree_id = ?');
    params.push(treeId);
  }
  if (req.query.contentType !== undefined && String(req.query.contentType).trim() !== '') {
    where.push('i.content_type = ?');
    params.push(parseContentType(req.query.contentType));
  }
  if (req.query.sprache !== undefined && String(req.query.sprache).trim() !== '') {
    where.push('i.sprache = ?');
    params.push(parseSprache(req.query.sprache));
  }

  const rows = await db.query(
    `SELECT i.*, t.titel AS tree_title,
            (SELECT COUNT(*) FROM school_year_quiz_questions q WHERE q.item_id = i.id)
              AS quiz_question_count
     FROM school_year_items i
     LEFT JOIN joshua_tree t ON t.id = i.tree_id
     WHERE ${where.join(' AND ')}
     ORDER BY t.titel ASC, i.content_type ASC, i.title ASC`,
    params,
  );
  sendData(res, rows.map(itemRow));
}));

/** Neuen Inhalt anlegen (multipart: optional `file`, Felder inkl. `quiz`). */
router.post('/:id/items', requireManager, uploadSingle, asyncHandler(async (req, res) => {
  const yearId = requireUuid(req.params.id, 'id');
  const year = await loadYear(yearId);
  if (!year) {
    if (req.file) removeFile(publicPath(req.file.path));
    throw new HttpError(404, 'not_found', 'Schuljahr nicht gefunden.');
  }

  try {
    const contentType = parseContentType(req.body?.contentType || 'dokument');
    const sprache = parseSprache(req.body?.sprache);
    const treeId = await parseTreeId(req.body?.treeId);
    const title = requireString(req.body?.title, 'title', { max: 255 });
    const description = String(req.body?.description || '').trim() || null;
    const videoUrl = String(req.body?.videoUrl || '').trim() || null;
    if (videoUrl && videoUrl.length > 1000) {
      throw new HttpError(400, 'validation_error', 'Die Video-URL darf maximal 1000 Zeichen lang sein.');
    }
    const quiz = parseQuiz(req.body?.quiz);

    if (req.file) validateFileForType(req.file, contentType);

    if (contentType === 'dokument' && !req.file) {
      throw new HttpError(400, 'validation_error', 'Für ein Dokument wird eine Datei benötigt.');
    }
    if (contentType === 'video' && !req.file && !videoUrl) {
      throw new HttpError(400, 'validation_error', 'Für ein Video wird eine Datei oder eine Video-URL benötigt.');
    }
    if (contentType === 'test' && !req.file && quiz.length === 0) {
      throw new HttpError(
        400,
        'validation_error',
        'Ein Test benötigt eine Testdatei, Quizfragen oder beides.',
      );
    }
    if (contentType !== 'test' && quiz.length > 0) {
      throw new HttpError(400, 'validation_error', 'Quizfragen sind nur bei Tests erlaubt.');
    }

    const id = crypto.randomUUID();
    await db.query(
      `INSERT INTO school_year_items
        (id, school_year_id, tree_id, content_type, sprache, title, description,
         file_path, file_name, mime_type, file_size_bytes, video_url, created_by)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        id,
        yearId,
        treeId,
        contentType,
        sprache,
        title,
        description,
        req.file ? publicPath(req.file.path) : null,
        req.file ? (req.file.originalname || null) : null,
        req.file ? (req.file.mimetype || null) : null,
        req.file ? req.file.size : null,
        videoUrl,
        req.user.id,
      ],
    );
    if (quiz.length) await replaceQuiz(id, quiz);
    sendData(res.status(201), await loadItem(yearId, id, true));
  } catch (error) {
    if (req.file) removeFile(publicPath(req.file.path));
    throw error;
  }
}));

/** Einzelnen Inhalt laden (für Bearbeiter inklusive Quiz-Lösungen). */
router.get('/:id/items/:itemId', requireAuth, asyncHandler(async (req, res) => {
  const yearId = requireUuid(req.params.id, 'id');
  const itemId = requireUuid(req.params.itemId, 'itemId');
  const item = await loadItem(yearId, itemId, canManage(req.user));
  if (!item) throw new HttpError(404, 'not_found', 'Inhalt nicht gefunden.');
  sendData(res, item);
}));

/** Inhalt bearbeiten (Metadaten, Fach, Video-URL, Quizfragen). */
router.patch('/:id/items/:itemId', requireManager, asyncHandler(async (req, res) => {
  const yearId = requireUuid(req.params.id, 'id');
  const itemId = requireUuid(req.params.itemId, 'itemId');
  const item = await db.one(
    'SELECT * FROM school_year_items WHERE id = ? AND school_year_id = ? AND deleted_at IS NULL',
    [itemId, yearId],
  );
  if (!item) throw new HttpError(404, 'not_found', 'Inhalt nicht gefunden.');

  const updates = [];
  const params = [];
  let nextType = item.content_type;
  let nextVideoUrl = item.video_url;

  if (req.body?.contentType !== undefined) {
    nextType = parseContentType(req.body.contentType);
    updates.push('content_type = ?');
    params.push(nextType);
  }
  if (req.body?.sprache !== undefined) {
    updates.push('sprache = ?');
    params.push(parseSprache(req.body.sprache, item.sprache || 'de'));
  }
  if (req.body?.treeId !== undefined) {
    const treeId = await parseTreeId(req.body.treeId);
    updates.push('tree_id = ?');
    params.push(treeId);
  }
  if (req.body?.title !== undefined) {
    updates.push('title = ?');
    params.push(requireString(req.body.title, 'title', { max: 255 }));
  }
  if (req.body?.description !== undefined) {
    const description = req.body.description === null
      ? null
      : String(req.body.description).trim() || null;
    updates.push('description = ?');
    params.push(description);
  }
  if (req.body?.videoUrl !== undefined) {
    nextVideoUrl = req.body.videoUrl === null ? null : String(req.body.videoUrl).trim() || null;
    if (nextVideoUrl && nextVideoUrl.length > 1000) {
      throw new HttpError(400, 'validation_error', 'Die Video-URL darf maximal 1000 Zeichen lang sein.');
    }
    updates.push('video_url = ?');
    params.push(nextVideoUrl);
  }

  let quiz;
  if (req.body?.quiz !== undefined) {
    quiz = parseQuiz(req.body.quiz);
  } else {
    const count = await db.one(
      'SELECT COUNT(*) AS count FROM school_year_quiz_questions WHERE item_id = ?',
      [itemId],
    );
    quiz = Array(Number(count.count)).fill(null);
  }

  if (nextType !== 'test' && quiz.length > 0) {
    throw new HttpError(400, 'validation_error', 'Quizfragen sind nur bei Tests erlaubt.');
  }
  if (nextType === 'video' && !item.file_path && !nextVideoUrl) {
    throw new HttpError(400, 'validation_error', 'Für ein Video wird eine Datei oder eine Video-URL benötigt.');
  }
  if (nextType === 'dokument' && !item.file_path) {
    throw new HttpError(400, 'validation_error', 'Für ein Dokument wird eine Datei benötigt.');
  }
  if (nextType === 'test' && !item.file_path && quiz.length === 0) {
    throw new HttpError(400, 'validation_error', 'Ein Test benötigt eine Testdatei, Quizfragen oder beides.');
  }

  if (updates.length) {
    params.push(itemId);
    await db.query(`UPDATE school_year_items SET ${updates.join(', ')} WHERE id = ?`, params);
  }
  if (req.body?.quiz !== undefined) await replaceQuiz(itemId, quiz);
  sendData(res, await loadItem(yearId, itemId, true));
}));

/** Datei eines Inhalts ersetzen oder hinzufügen (multipart: `file`). */
router.post('/:id/items/:itemId/file', requireManager, uploadSingle, asyncHandler(async (req, res) => {
  const yearId = requireUuid(req.params.id, 'id');
  const itemId = requireUuid(req.params.itemId, 'itemId');
  const item = await db.one(
    'SELECT * FROM school_year_items WHERE id = ? AND school_year_id = ? AND deleted_at IS NULL',
    [itemId, yearId],
  );
  if (!item) {
    if (req.file) removeFile(publicPath(req.file.path));
    throw new HttpError(404, 'not_found', 'Inhalt nicht gefunden.');
  }
  if (!req.file) throw new HttpError(400, 'upload_error', 'Bitte eine Datei auswählen.');
  try {
    validateFileForType(req.file, req.body?.contentType || item.content_type);
    await db.query(
      `UPDATE school_year_items
       SET file_path = ?, file_name = ?, mime_type = ?, file_size_bytes = ?
       WHERE id = ?`,
      [
        publicPath(req.file.path),
        req.file.originalname || null,
        req.file.mimetype || null,
        req.file.size,
        itemId,
      ],
    );
    removeFile(item.file_path);
    await removeDocumentPreview(yearId, itemId);
    sendData(res, await loadItem(yearId, itemId, canManage(req.user)));
  } catch (error) {
    removeFile(publicPath(req.file.path));
    throw error;
  }
}));

/** Datei eines Inhalts entfernen. */
router.delete('/:id/items/:itemId/file', requireManager, asyncHandler(async (req, res) => {
  const yearId = requireUuid(req.params.id, 'id');
  const itemId = requireUuid(req.params.itemId, 'itemId');
  const item = await db.one(
    'SELECT * FROM school_year_items WHERE id = ? AND school_year_id = ? AND deleted_at IS NULL',
    [itemId, yearId],
  );
  if (!item) throw new HttpError(404, 'not_found', 'Inhalt nicht gefunden.');
  await db.query(
    `UPDATE school_year_items
     SET file_path = NULL, file_name = NULL, mime_type = NULL, file_size_bytes = NULL
     WHERE id = ?`,
    [itemId],
  );
  removeFile(item.file_path);
  await removeDocumentPreview(yearId, itemId);
  sendData(res, await loadItem(yearId, itemId, true));
}));

/** Inhalt löschen (Datei und Quizfragen werden mit entfernt). */
router.delete('/:id/items/:itemId', requireManager, asyncHandler(async (req, res) => {
  const yearId = requireUuid(req.params.id, 'id');
  const itemId = requireUuid(req.params.itemId, 'itemId');
  const item = await db.one(
    'SELECT id, file_path FROM school_year_items WHERE id = ? AND school_year_id = ? AND deleted_at IS NULL',
    [itemId, yearId],
  );
  if (!item) throw new HttpError(404, 'not_found', 'Inhalt nicht gefunden.');
  await db.query('DELETE FROM school_year_items WHERE id = ?', [itemId]);
  removeFile(item.file_path);
  await removeDocumentPreview(yearId, itemId);
  res.status(204).end();
}));

/** Vorschau einer Inhaltsdatei (Seitenbilder oder Text). */
router.get('/:id/items/:itemId/preview', requireAuth, asyncHandler(async (req, res) => {
  const yearId = requireUuid(req.params.id, 'id');
  const itemId = requireUuid(req.params.itemId, 'itemId');
  const item = await db.one(
    `SELECT id, school_year_id AS schoolYearId, title, description,
            file_path AS filePath, file_name AS fileName, mime_type AS mimeType
     FROM school_year_items
     WHERE id = ? AND school_year_id = ? AND deleted_at IS NULL`,
    [itemId, yearId],
  );
  if (!item) throw new HttpError(404, 'not_found', 'Inhalt nicht gefunden.');
  if (!item.filePath) throw new HttpError(404, 'not_found', 'Zu diesem Inhalt gibt es keine Datei.');
  const preview = await ensureDocumentPreview(yearId, item);
  sendData(res, {
    documentId: itemId,
    title: item.title,
    description: item.description,
    fileName: item.fileName,
    mimeType: item.mimeType,
    kind: preview.kind,
    pages: preview.pages.map((relative) => ({
      path: relative,
      url: `/api/media/${relative}`,
    })),
    text: preview.text,
    maxPages: 30,
  });
}));

/** Quizfragen eines Tests laden (ohne Lösungen). */
router.get('/:id/items/:itemId/quiz', requireAuth, asyncHandler(async (req, res) => {
  const yearId = requireUuid(req.params.id, 'id');
  const itemId = requireUuid(req.params.itemId, 'itemId');
  const item = await db.one(
    'SELECT id, title FROM school_year_items WHERE id = ? AND school_year_id = ? AND deleted_at IS NULL',
    [itemId, yearId],
  );
  if (!item) throw new HttpError(404, 'not_found', 'Inhalt nicht gefunden.');
  const questions = await loadQuizQuestions(itemId, false);
  sendData(res, { itemId, title: item.title, questions });
}));

/** Quiz abgeben und auswerten. */
router.post('/:id/items/:itemId/quiz/attempt', requireAuth, asyncHandler(async (req, res) => {
  const yearId = requireUuid(req.params.id, 'id');
  const itemId = requireUuid(req.params.itemId, 'itemId');
  const item = await db.one(
    'SELECT id, title FROM school_year_items WHERE id = ? AND school_year_id = ? AND deleted_at IS NULL',
    [itemId, yearId],
  );
  if (!item) throw new HttpError(404, 'not_found', 'Inhalt nicht gefunden.');

  const rawAnswers = Array.isArray(req.body?.answers) ? req.body.answers : [];
  const answerMap = new Map();
  for (const answer of rawAnswers) {
    if (answer && answer.questionId !== undefined && answer.optionId !== undefined) {
      answerMap.set(Number(answer.questionId), Number(answer.optionId));
    }
  }

  const questions = await loadQuizQuestions(itemId, true);
  if (questions.length === 0) {
    throw new HttpError(400, 'validation_error', 'Dieser Test enthält keine Quizfragen.');
  }
  let correctCount = 0;
  const results = questions.map((question) => {
    const correctOption = question.options.find((option) => option.correct);
    const selectedOptionId = answerMap.get(question.id) ?? null;
    const correct = correctOption !== undefined && selectedOptionId === correctOption.id;
    if (correct) correctCount += 1;
    return {
      questionId: question.id,
      prompt: question.prompt,
      explanation: question.explanation,
      selectedOptionId,
      correctOptionId: correctOption ? correctOption.id : null,
      correct,
    };
  });

  sendData(res, {
    itemId,
    title: item.title,
    total: questions.length,
    correctCount,
    scorePercent: Math.round((correctCount / questions.length) * 100),
    results,
  });
}));

module.exports = router;
module.exports.MANAGER_ROLES = MANAGER_ROLES;
module.exports.CONTENT_TYPES = CONTENT_TYPES;

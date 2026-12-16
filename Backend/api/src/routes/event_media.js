'use strict';

const crypto = require('node:crypto');
const fs = require('fs');
const path = require('path');
const express = require('express');
const multer = require('multer');

const config = require('../config');
const db = require('../db');
const { requireAdmin } = require('../auth');
const { ensureDocumentPreview, removeDocumentPreview, MAX_PAGES: MAX_PREVIEW_PAGES } = require('../document_preview');
const { HttpError, asyncHandler, requireUuid, sendData } = require('../http');

const router = express.Router();

const MAX_THUMBNAIL_BYTES = 10 * 1024 * 1024;
const MAX_DOCUMENT_BYTES = 25 * 1024 * 1024;
const MAX_DOCUMENTS = 30;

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

function safeExtension(file) {
  const fromName = path.extname(file.originalname || '').toLowerCase();
  if (fromName && DOCUMENT_EXTENSIONS.has(fromName)) return fromName;
  return IMAGE_TYPES[file.mimetype] || DOCUMENT_TYPES[file.mimetype] || '.bin';
}

function eventDir(eventId) {
  return path.join(config.mediaDir, 'events', eventId);
}

const storage = multer.diskStorage({
  destination(req, _file, cb) {
    const dir = eventDir(req.params.id);
    fs.mkdir(dir, { recursive: true }, (err) => cb(err, dir));
  },
  filename(_req, file, cb) {
    cb(null, `${crypto.randomUUID()}${safeExtension(file)}`);
  },
});

const upload = multer({
  storage,
  limits: { files: 1, fileSize: MAX_DOCUMENT_BYTES },
  fileFilter(req, file, cb) {
    if (file.fieldname === 'thumbnail') {
      const ext = path.extname(file.originalname || '').toLowerCase();
      const allowed = IMAGE_TYPES[file.mimetype] ||
        ['.jpg', '.jpeg', '.png', '.webp', '.gif'].includes(ext);
      if (!allowed) {
        return cb(new HttpError(
          400,
          'invalid_file_type',
          'Das Thumbnail muss ein Bild sein (JPG, PNG, WebP oder GIF).',
        ));
      }
      return cb(null, true);
    }
    if (file.fieldname === 'document') {
      const ext = path.extname(file.originalname || '').toLowerCase();
      const allowed = DOCUMENT_TYPES[file.mimetype] || DOCUMENT_EXTENSIONS.has(ext);
      if (!allowed) {
        return cb(new HttpError(
          400,
          'invalid_file_type',
          'Dieser Dateityp wird nicht unterstützt (PDF, Office-Dokumente, Text oder Bild).',
        ));
      }
      return cb(null, true);
    }
    return cb(new HttpError(400, 'upload_error', 'Unbekanntes Dateifeld.'));
  },
});

function uploadSingle(field) {
  return (req, res, next) => {
    upload.single(field)(req, res, (err) => {
      if (!err) return next();
      if (err instanceof multer.MulterError) {
        const message = err.code === 'LIMIT_FILE_SIZE'
          ? 'Die Datei ist zu groß (maximal 25 MB).'
          : `Upload fehlgeschlagen: ${err.message}`;
        return next(new HttpError(400, 'upload_error', message));
      }
      return next(err);
    });
  };
}

function publicPath(absPath) {
  return path.relative(config.mediaDir, absPath).split(path.sep).join('/');
}

function documentRow(row) {
  return {
    id: row.id,
    eventId: row.event_id,
    title: row.title,
    description: row.description,
    filePath: row.file_path,
    fileName: row.file_name,
    mimeType: row.mime_type,
    fileSizeBytes: row.file_size_bytes === null ? null : Number(row.file_size_bytes),
    sortOrder: Number(row.sort_order || 0),
    createdAt: row.created_at,
  };
}

async function loadEvent(id) {
  return db.one(
    'SELECT id FROM events WHERE id = ? AND deleted_at IS NULL',
    [id],
  );
}

function removeFile(relative) {
  if (!relative) return;
  const abs = path.join(config.mediaDir, relative);
  fs.unlink(abs, () => {});
}

/** Thumbnail hochladen (multipart: Feld `thumbnail`). */
router.post('/:id/thumbnail', requireAdmin, uploadSingle('thumbnail'), asyncHandler(async (req, res) => {
  const eventId = requireUuid(req.params.id, 'id');
  const event = await loadEvent(eventId);
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');
  if (!req.file) throw new HttpError(400, 'upload_error', 'Bitte ein Bild auswählen.');
  if (req.file.size > MAX_THUMBNAIL_BYTES) {
    removeFile(publicPath(req.file.path));
    throw new HttpError(400, 'upload_error', 'Das Thumbnail ist zu groß (maximal 10 MB).');
  }

  const existing = await db.one(
    'SELECT thumbnail_path AS thumbnailPath FROM events WHERE id = ?',
    [eventId],
  );
  const relative = publicPath(req.file.path);
  await db.query('UPDATE events SET thumbnail_path = ? WHERE id = ?', [relative, eventId]);
  removeFile(existing?.thumbnailPath);

  sendData(res, { eventId, thumbnailPath: relative });
}));

/** Thumbnail entfernen. */
router.delete('/:id/thumbnail', requireAdmin, asyncHandler(async (req, res) => {
  const eventId = requireUuid(req.params.id, 'id');
  const event = await db.one(
    'SELECT id, thumbnail_path AS thumbnailPath FROM events WHERE id = ? AND deleted_at IS NULL',
    [eventId],
  );
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');

  await db.query('UPDATE events SET thumbnail_path = NULL WHERE id = ?', [eventId]);
  removeFile(event.thumbnailPath);
  res.status(204).end();
}));

/** Dokument hinzufügen (multipart: `document`, `title`, `description`). */
router.post('/:id/documents', requireAdmin, uploadSingle('document'), asyncHandler(async (req, res) => {
  const eventId = requireUuid(req.params.id, 'id');
  const event = await loadEvent(eventId);
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');
  if (!req.file) throw new HttpError(400, 'upload_error', 'Bitte eine Datei auswählen.');

  const countRow = await db.one(
    'SELECT COUNT(*) AS count FROM event_documents WHERE event_id = ? AND deleted_at IS NULL',
    [eventId],
  );
  if (Number(countRow.count) >= MAX_DOCUMENTS) {
    removeFile(publicPath(req.file.path));
    throw new HttpError(400, 'limit_reached', `Maximal ${MAX_DOCUMENTS} Dokumente pro Termin.`);
  }

  const fallbackTitle = path.basename(
    req.file.originalname || 'Dokument',
    path.extname(req.file.originalname || ''),
  );
  const title = String(req.body.title || '').trim() || fallbackTitle || 'Dokument';
  const description = String(req.body.description || '').trim() || null;
  if (title.length > 255) {
    removeFile(publicPath(req.file.path));
    throw new HttpError(400, 'validation_error', 'Der Titel darf maximal 255 Zeichen lang sein.');
  }

  const id = crypto.randomUUID();
  await db.query(
    `INSERT INTO event_documents
      (id, event_id, title, description, file_path, file_name, mime_type, file_size_bytes, sort_order)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      id,
      eventId,
      title,
      description,
      publicPath(req.file.path),
      req.file.originalname || null,
      req.file.mimetype || null,
      req.file.size,
      Number(countRow.count) + 1,
    ],
  );

  const row = await db.one('SELECT * FROM event_documents WHERE id = ?', [id]);
  sendData(res.status(201), documentRow(row));
}));

/** Metadaten eines Dokuments ändern. */
router.patch('/:id/documents/:documentId', requireAdmin, asyncHandler(async (req, res) => {
  const eventId = requireUuid(req.params.id, 'id');
  const documentId = requireUuid(req.params.documentId, 'documentId');
  const document = await db.one(
    'SELECT id FROM event_documents WHERE id = ? AND event_id = ? AND deleted_at IS NULL',
    [documentId, eventId],
  );
  if (!document) throw new HttpError(404, 'not_found', 'Dokument nicht gefunden.');

  const updates = [];
  const params = [];
  if (req.body.title !== undefined) {
    const title = String(req.body.title || '').trim();
    if (!title) throw new HttpError(400, 'validation_error', 'Titel ist erforderlich.');
    if (title.length > 255) {
      throw new HttpError(400, 'validation_error', 'Der Titel darf maximal 255 Zeichen lang sein.');
    }
    updates.push('title = ?');
    params.push(title);
  }
  if (req.body.description !== undefined) {
    const description = String(req.body.description || '').trim() || null;
    updates.push('description = ?');
    params.push(description);
  }
  if (updates.length) {
    params.push(documentId);
    await db.query(`UPDATE event_documents SET ${updates.join(', ')} WHERE id = ?`, params);
  }

  const row = await db.one('SELECT * FROM event_documents WHERE id = ?', [documentId]);
  sendData(res, documentRow(row));
}));

/** Dokument entfernen. */
router.delete('/:id/documents/:documentId', requireAdmin, asyncHandler(async (req, res) => {
  const eventId = requireUuid(req.params.id, 'id');
  const documentId = requireUuid(req.params.documentId, 'documentId');
  const document = await db.one(
    'SELECT id, file_path AS filePath FROM event_documents WHERE id = ? AND event_id = ? AND deleted_at IS NULL',
    [documentId, eventId],
  );
  if (!document) throw new HttpError(404, 'not_found', 'Dokument nicht gefunden.');

  await db.query('UPDATE event_documents SET deleted_at = NOW() WHERE id = ?', [documentId]);
  removeFile(document.filePath);
  await removeDocumentPreview(eventId, documentId);
  res.status(204).end();
}));

/** Vorschau eines Dokuments (Seitenbilder oder Text) – wird gecacht. */
router.get('/:id/documents/:documentId/preview', asyncHandler(async (req, res) => {
  const eventId = requireUuid(req.params.id, 'id');
  const documentId = requireUuid(req.params.documentId, 'documentId');
  const document = await db.one(
    `SELECT id, event_id AS eventId, title, description,
            file_path AS filePath, file_name AS fileName, mime_type AS mimeType
     FROM event_documents
     WHERE id = ? AND event_id = ? AND deleted_at IS NULL`,
    [documentId, eventId],
  );
  if (!document) throw new HttpError(404, 'not_found', 'Dokument nicht gefunden.');

  const preview = await ensureDocumentPreview(eventId, document);
  sendData(res, {
    documentId,
    title: document.title,
    description: document.description,
    fileName: document.fileName,
    mimeType: document.mimeType,
    kind: preview.kind,
    pages: preview.pages.map((relative) => ({
      path: relative,
      url: `/api/media/${relative}`,
    })),
    text: preview.text,
    maxPages: MAX_PREVIEW_PAGES,
  });
}));

module.exports = router;
module.exports.MAX_PREVIEW_PAGES = MAX_PREVIEW_PAGES;
module.exports.MAX_THUMBNAIL_BYTES = MAX_THUMBNAIL_BYTES;
module.exports.MAX_DOCUMENT_BYTES = MAX_DOCUMENT_BYTES;

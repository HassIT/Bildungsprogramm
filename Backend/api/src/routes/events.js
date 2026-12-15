'use strict';

const crypto = require('node:crypto');
const express = require('express');
const db = require('../db');
const geocode = require('../geocode');
const { requireAdmin } = require('../auth');
const {
  HttpError,
  asyncHandler,
  buildWhere,
  pagination,
  requireString,
  requireUuid,
  sendData,
} = require('../http');

const router = express.Router();

const EVENT_STATUS = ['geplant', 'angemeldet', 'stattfinden', 'abgesagt', 'abgeschlossen'];

const baseSelect = `
  SELECT
    e.id, e.course_id AS courseId, c.name AS courseName,
    e.title, e.description, e.thumbnail_path AS thumbnailPath,
    e.location, e.address,
    e.latitude, e.longitude,
    e.start_time AS startTime, e.end_time AS endTime,
    e.max_participants AS maxParticipants,
    (SELECT COUNT(*) FROM registrations r
      WHERE r.event_id = e.id AND r.status <> 'abgemeldet') AS registeredCount,
    e.status, e.created_at AS createdAt, e.updated_at AS updatedAt
  FROM events e
  JOIN courses c ON c.id = e.course_id
`;

function optString(value, max = 5000) {
  if (value === undefined) return undefined;
  if (value === null) return null;
  const text = String(value).trim();
  if (text.length === 0) return null;
  if (text.length > max) {
    throw new HttpError(400, 'validation_error', `Text darf maximal ${max} Zeichen lang sein.`);
  }
  return text;
}

function optInt(value, fallback) {
  if (value === undefined || value === null || value === '') return fallback;
  const parsed = Number.parseInt(value, 10);
  if (!Number.isFinite(parsed)) {
    throw new HttpError(400, 'validation_error', 'Zahl erwartet.');
  }
  return parsed;
}

function optNumber(value, fallback = null) {
  if (value === undefined) return undefined;
  if (value === null || value === '') return null;
  const parsed = Number(value);
  if (!Number.isFinite(parsed)) {
    throw new HttpError(400, 'validation_error', 'Zahl erwartet.');
  }
  return parsed;
}

function optEnum(value, allowed, fallback) {
  if (value === undefined || value === null || value === '') return fallback;
  if (!allowed.includes(value)) {
    throw new HttpError(400, 'validation_error', `Wert muss einer von: ${allowed.join(', ')} sein.`);
  }
  return value;
}

/** Wandelt ISO-/Datums-Strings in das MySQL-DATETIME-Format um. */
function toMysqlDateTime(value) {
  if (value === undefined) return undefined;
  if (value === null || value === '') return null;
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) {
    throw new HttpError(400, 'validation_error', 'Ungültiges Datum.');
  }
  const pad = (n) => String(n).padStart(2, '0');
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())} ` +
    `${pad(date.getHours())}:${pad(date.getMinutes())}:${pad(date.getSeconds())}`;
}

async function loadEvent(id) {
  return db.one(`${baseSelect} WHERE e.id = ? AND e.deleted_at IS NULL`, [id]);
}

router.get('/', asyncHandler(async (req, res) => {
  const { limit, offset } = pagination(req);
  const filters = [
    { sql: 'e.deleted_at IS NULL', value: true },
    { sql: 'e.course_id = ?', value: req.query.courseId },
    { sql: 'e.status = ?', value: req.query.status },
    { sql: 'e.start_time >= ?', value: req.query.from },
    { sql: 'e.start_time <= ?', value: req.query.to },
  ];
  if (req.query.upcoming === 'true') {
    filters.push({ sql: 'e.start_time >= NOW()', value: true });
  }
  if (req.query.q) {
    filters.push({
      sql: '(e.title LIKE ? OR e.description LIKE ? OR e.location LIKE ?)',
      value: [`%${req.query.q}%`, `%${req.query.q}%`, `%${req.query.q}%`],
    });
  }

  const where = buildWhere(filters);
  const [rows, countRow] = await Promise.all([
    db.query(
      `${baseSelect} ${where.sql} ORDER BY e.start_time ASC LIMIT ? OFFSET ?`,
      [...where.params, limit, offset],
    ),
    db.one(`SELECT COUNT(*) AS total FROM events e ${where.sql}`, where.params),
  ]);

  sendData(res, rows, { total: Number(countRow.total), limit, offset });
}));

router.get('/:id', asyncHandler(async (req, res) => {
  const event = await loadEvent(req.params.id);
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');

  const [statusCounts, feedback, documents] = await Promise.all([
    db.query(
      `SELECT status, COUNT(*) AS count
       FROM registrations WHERE event_id = ? GROUP BY status`,
      [event.id],
    ),
    db.one(
      `SELECT COUNT(*) AS count, ROUND(AVG(rating), 2) AS averageRating
       FROM feedbacks WHERE event_id = ?`,
      [event.id],
    ),
    db.query(
      `SELECT id, event_id AS eventId, title, description,
              file_path AS filePath, file_name AS fileName,
              mime_type AS mimeType, file_size_bytes AS fileSizeBytes,
              sort_order AS sortOrder, created_at AS createdAt
       FROM event_documents
       WHERE event_id = ? AND deleted_at IS NULL
       ORDER BY sort_order ASC, created_at ASC`,
      [event.id],
    ),
  ]);

  sendData(res, {
    ...event,
    documents: documents.map((row) => ({
      ...row,
      fileSizeBytes: row.fileSizeBytes === null ? null : Number(row.fileSizeBytes),
      sortOrder: Number(row.sortOrder || 0),
    })),
    registrationStatus: Object.fromEntries(
      statusCounts.map((row) => [row.status, Number(row.count)]),
    ),
    feedback: {
      count: Number(feedback.count),
      averageRating: feedback.averageRating === null ? null : Number(feedback.averageRating),
    },
  });
}));

router.post('/', requireAdmin, asyncHandler(async (req, res) => {
  const courseId = requireUuid(req.body.courseId, 'courseId');
  const title = requireString(req.body.title, 'title', { max: 255 });
  const startTime = toMysqlDateTime(req.body.startTime);
  if (!startTime) throw new HttpError(400, 'validation_error', 'startTime ist erforderlich.');

  const course = await db.one('SELECT id FROM courses WHERE id = ? AND deleted_at IS NULL', [courseId]);
  if (!course) throw new HttpError(404, 'not_found', 'Kurs nicht gefunden.');

  const address = optString(req.body.address, 500) ?? null;
  let latitude = optNumber(req.body.latitude);
  let longitude = optNumber(req.body.longitude);
  // Fehlende Koordinaten automatisch aus der Adresse ermitteln.
  if (address && (latitude == null || longitude == null)) {
    const hit = await geocode.geocodeBest(address).catch(() => null);
    if (hit) {
      latitude = hit.latitude;
      longitude = hit.longitude;
    }
  }

  const id = crypto.randomUUID();
  await db.query(
    `INSERT INTO events
      (id, course_id, title, description, location, address, latitude, longitude,
       start_time, end_time, max_participants, status)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      id,
      courseId,
      title,
      optString(req.body.description) ?? null,
      optString(req.body.location, 255) ?? null,
      address,
      latitude ?? null,
      longitude ?? null,
      startTime,
      toMysqlDateTime(req.body.endTime) ?? null,
      optInt(req.body.maxParticipants, 50),
      optEnum(req.body.status, EVENT_STATUS, 'geplant'),
    ],
  );

  sendData(res.status(201), await loadEvent(id));
}));

router.patch('/:id', requireAdmin, asyncHandler(async (req, res) => {
  const event = await loadEvent(req.params.id);
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');

  const updates = [];
  const params = [];
  const add = (column, value) => {
    if (value === undefined) return;
    updates.push(`${column} = ?`);
    params.push(value);
  };

  if (req.body.courseId !== undefined) {
    const courseId = requireUuid(req.body.courseId, 'courseId');
    const course = await db.one('SELECT id FROM courses WHERE id = ? AND deleted_at IS NULL', [courseId]);
    if (!course) throw new HttpError(404, 'not_found', 'Kurs nicht gefunden.');
    add('course_id', courseId);
  }
  if (req.body.title !== undefined) {
    add('title', requireString(req.body.title, 'title', { max: 255 }));
  }
  add('description', optString(req.body.description));
  add('location', optString(req.body.location, 255));
  const address = optString(req.body.address, 500);
  add('address', address);
  add('latitude', optNumber(req.body.latitude));
  add('longitude', optNumber(req.body.longitude));
  // Adresse geändert, aber keine Koordinaten mitgeliefert → neu geokodieren.
  if (
    address !== undefined &&
    address !== null &&
    address !== event.address &&
    req.body.latitude === undefined &&
    req.body.longitude === undefined
  ) {
    const hit = await geocode.geocodeBest(address).catch(() => null);
    if (hit) {
      add('latitude', hit.latitude);
      add('longitude', hit.longitude);
    }
  }
  add('start_time', toMysqlDateTime(req.body.startTime));
  add('end_time', toMysqlDateTime(req.body.endTime));
  add('max_participants', optInt(req.body.maxParticipants, event.maxParticipants));
  add('status', optEnum(req.body.status, EVENT_STATUS, undefined));

  if (updates.length) {
    params.push(event.id);
    await db.query(`UPDATE events SET ${updates.join(', ')} WHERE id = ?`, params);
  }

  sendData(res, await loadEvent(event.id));
}));

router.delete('/:id', requireAdmin, asyncHandler(async (req, res) => {
  const event = await loadEvent(req.params.id);
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');

  await db.query('UPDATE events SET deleted_at = NOW() WHERE id = ?', [event.id]);
  res.status(204).end();
}));

module.exports = router;

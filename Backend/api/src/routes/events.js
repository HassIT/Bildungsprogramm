'use strict';

const crypto = require('node:crypto');
const express = require('express');
const db = require('../db');
const geocode = require('../geocode');
const { resolveUser, requireAdmin, requireAuth } = require('../auth');
const { matchTopic, canEditTopic } = require('../topics');
const { trackContentAccess, setContentUnderstood } = require('../content_access');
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
    e.tree_id AS treeId, e.topic_source AS topicSource,
    e.created_by AS createdBy, t.titel AS topicTitle,
    e.location, e.address,
    e.latitude, e.longitude,
    e.start_time AS startTime, e.end_time AS endTime,
    e.max_participants AS maxParticipants,
    (SELECT COUNT(*) FROM registrations r
      WHERE r.event_id = e.id AND r.status <> 'abgemeldet') AS registeredCount,
    e.status, e.created_at AS createdAt, e.updated_at AS updatedAt
  FROM events e
  JOIN courses c ON c.id = e.course_id
  LEFT JOIN joshua_tree t ON t.id = e.tree_id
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

const DISTANCE_SQL = `(6371 * ACOS(LEAST(1, GREATEST(-1,
  COS(RADIANS(?)) * COS(RADIANS(e.latitude)) *
  COS(RADIANS(e.longitude) - RADIANS(?)) +
  SIN(RADIANS(?)) * SIN(RADIANS(e.latitude))
))))`;

function parseCoordinates(rawLat, rawLng) {
  if (rawLat === undefined && rawLng === undefined) return null;
  const lat = Number(rawLat);
  const lng = Number(rawLng);
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) {
    throw new HttpError(400, 'validation_error', 'lat und lng müssen Zahlen sein.');
  }
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
    throw new HttpError(400, 'validation_error', 'Ungültige Koordinaten für lat/lng.');
  }
  return { lat, lng };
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

  const center = parseCoordinates(req.query.lat, req.query.lng);
  let radiusKm = null;
  if (req.query.radiusKm !== undefined && req.query.radiusKm !== '') {
    radiusKm = Number(req.query.radiusKm);
    if (!Number.isFinite(radiusKm) || radiusKm <= 0 || radiusKm > 2000) {
      throw new HttpError(
        400,
        'validation_error',
        'radiusKm muss eine Zahl zwischen 1 und 2000 sein.',
      );
    }
  }
  if (center) {
    filters.push({ sql: 'e.latitude IS NOT NULL AND e.longitude IS NOT NULL', value: true });
    if (radiusKm !== null) {
      filters.push({
        sql: `${DISTANCE_SQL} <= ?`,
        value: [center.lat, center.lng, center.lat, radiusKm],
      });
    }
  }

  const where = buildWhere(filters);
  const rowsQuery = center
    ? db.query(
      `SELECT sub.*,
              ${DISTANCE_SQL.replace(/e\./g, 'sub.')} AS distanceKm
       FROM (${baseSelect} ${where.sql}) sub
       ORDER BY sub.startTime ASC LIMIT ? OFFSET ?`,
      [center.lat, center.lng, center.lat, ...where.params, limit, offset],
    )
    : db.query(
      `${baseSelect} ${where.sql} ORDER BY e.start_time ASC LIMIT ? OFFSET ?`,
      [...where.params, limit, offset],
    );
  const [rows, countRow] = await Promise.all([
    rowsQuery,
    db.one(`SELECT COUNT(*) AS total FROM events e ${where.sql}`, where.params),
  ]);

  const normalized = center || radiusKm !== null
    ? rows.map((row) => ({
      ...row,
      distanceKm: row.distanceKm === null || row.distanceKm === undefined
        ? null
        : Number(row.distanceKm),
    }))
    : rows;
  sendData(res, normalized, { total: Number(countRow.total), limit, offset });
}));

router.get('/:id', asyncHandler(async (req, res) => {
  const event = await loadEvent(req.params.id);
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');

  const user = await resolveUser(req);
  const [statusCounts, feedback, documents, access] = await Promise.all([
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
    user ? trackContentAccess(user.id, 'event', event.id) : Promise.resolve(null),
  ]);

  sendData(res, {
    ...event,
    understood: Boolean(access?.understood),
    viewCount: Number(access?.viewCount) || 0,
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

  const course = await db.one('SELECT id, name FROM courses WHERE id = ? AND deleted_at IS NULL', [courseId]);
  if (!course) throw new HttpError(404, 'not_found', 'Kurs nicht gefunden.');

  const description = optString(req.body.description) ?? null;
  let treeId = null;
  let topicSource = null;
  if (req.body.treeId !== undefined) {
    treeId = await parseTopicId(req.body.treeId);
    topicSource = treeId ? 'manual' : null;
  } else {
    const match = await matchTopic({ title, description, extra: course.name });
    if (match) {
      treeId = match.treeId;
      topicSource = 'auto';
    }
  }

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
      (id, course_id, title, description, tree_id, topic_source, created_by,
       location, address, latitude, longitude,
       start_time, end_time, max_participants, status)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      id,
      courseId,
      title,
      description,
      treeId,
      topicSource,
      req.user?.id ?? null,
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
  if (req.body.treeId !== undefined) {
    const treeId = await parseTopicId(req.body.treeId);
    add('tree_id', treeId);
    add('topic_source', treeId ? 'manual' : null);
  }

  if (updates.length) {
    params.push(event.id);
    await db.query(`UPDATE events SET ${updates.join(', ')} WHERE id = ?`, params);
  }

  // Automatische Zuordnung neu berechnen, solange keine manuelle gesetzt ist.
  if (req.body.treeId === undefined) {
    const current = await loadEvent(event.id);
    if (current && current.topicSource !== 'manual') {
      const match = await matchTopic({
        title: current.title,
        description: current.description,
        extra: current.courseName,
      });
      const nextTreeId = match ? match.treeId : null;
      if ((current.treeId ?? null) !== nextTreeId) {
        await db.query(
          'UPDATE events SET tree_id = ?, topic_source = ? WHERE id = ?',
          [nextTreeId, nextTreeId ? 'auto' : null, event.id],
        );
      }
    }
  }

  sendData(res, await loadEvent(event.id));
}));

router.delete('/:id', requireAdmin, asyncHandler(async (req, res) => {
  const event = await loadEvent(req.params.id);
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');

  await db.query('UPDATE events SET deleted_at = NOW() WHERE id = ?', [event.id]);
  res.status(204).end();
}));


/** Manuelle Themenzuordnung durch Erfasser, Stellvertreter oder Admin. */
router.patch('/:id/topic', requireAuth, asyncHandler(async (req, res) => {
  const event = await loadEvent(req.params.id);
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');
  if (req.body?.treeId === undefined) {
    throw new HttpError(400, 'validation_error', 'treeId ist erforderlich (Zahl oder null).');
  }
  const allowed = await canEditTopic(req.user, {
    createdBy: event.createdBy,
    eventId: event.id,
  });
  if (!allowed) {
    throw new HttpError(
      403,
      'forbidden',
      'Nur Erfasser, Stellvertreter oder Administratoren dürfen das Thema ändern.',
    );
  }
  const treeId = await parseTopicId(req.body.treeId);
  await db.query(
    'UPDATE events SET tree_id = ?, topic_source = ? WHERE id = ?',
    [treeId, treeId ? 'manual' : null, event.id],
  );
  sendData(res, await loadEvent(event.id));
}));

/** Event als "kapiert" abhaken oder Markierung entfernen. */
router.patch('/:id/understood', requireAuth, asyncHandler(async (req, res) => {
  if (typeof req.body?.understood !== 'boolean') {
    throw new HttpError(400, 'validation_error', 'understood muss true oder false sein.');
  }
  const event = await loadEvent(req.params.id);
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');
  const access = await setContentUnderstood(
    req.user.id,
    'event',
    event.id,
    req.body.understood,
  );
  sendData(res, {
    contentType: 'event',
    contentId: event.id,
    understood: access.understood,
    viewCount: access.viewCount,
  });
}));

module.exports = router;

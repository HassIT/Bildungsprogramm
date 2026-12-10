'use strict';

const crypto = require('node:crypto');
const express = require('express');
const db = require('../db');
const { requireAdmin, resolveUser } = require('../auth');
const {
  HttpError,
  asyncHandler,
  buildWhere,
  pagination,
  requireString,
  sendData,
} = require('../http');

const router = express.Router();

const COURSE_STATUS = ['entwurf', 'aktiv', 'pausiert', 'beendet'];

const baseSelect = `
  SELECT
    id, name, description, category,
    target_group AS targetGroup,
    max_participants AS maxParticipants,
    min_age AS minAge,
    max_age AS maxAge,
    status, created_at AS createdAt, updated_at AS updatedAt
  FROM courses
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

function optEnum(value, allowed, fallback) {
  if (value === undefined || value === null || value === '') return fallback;
  if (!allowed.includes(value)) {
    throw new HttpError(
      400,
      'validation_error',
      `Wert muss einer von: ${allowed.join(', ')} sein.`,
    );
  }
  return value;
}

async function loadCourse(id) {
  return db.one(`${baseSelect} WHERE id = ? AND deleted_at IS NULL`, [id]);
}

router.get('/', asyncHandler(async (req, res) => {
  const { limit, offset } = pagination(req);
  const where = buildWhere([
    { sql: 'deleted_at IS NULL', value: true },
    { sql: 'category = ?', value: req.query.category },
    { sql: 'status = ?', value: req.query.status },
    {
      sql: '(name LIKE ? OR description LIKE ?)',
      value: req.query.q ? [`%${req.query.q}%`, `%${req.query.q}%`] : undefined,
    },
  ]);

  const [rows, countRow] = await Promise.all([
    db.query(
      `${baseSelect} ${where.sql} ORDER BY name ASC LIMIT ? OFFSET ?`,
      [...where.params, limit, offset],
    ),
    db.one(`SELECT COUNT(*) AS total FROM courses ${where.sql}`, where.params),
  ]);

  sendData(res, rows, { total: Number(countRow.total), limit, offset });
}));

router.get('/:id', asyncHandler(async (req, res) => {
  const course = await loadCourse(req.params.id);
  if (!course) throw new HttpError(404, 'not_found', 'Kurs nicht gefunden.');

  const user = await resolveUser(req);

  const [events, materials, feedback, bookingCount, myBooking] = await Promise.all([
    db.query(
      `SELECT id, title, description, location, address, latitude, longitude,
              start_time AS startTime, end_time AS endTime,
              max_participants AS maxParticipants, status
       FROM events
       WHERE course_id = ? AND deleted_at IS NULL
       ORDER BY start_time ASC`,
      [course.id],
    ),
    db.query(
      `SELECT id, title, description,
              material_type AS materialType,
              CASE WHEN content IS NULL OR content = '' THEN 0 ELSE 1 END AS hasContent,
              file_size_bytes AS fileSizeBytes,
              download_count AS downloadCount
       FROM learning_materials
       WHERE course_id = ? AND deleted_at IS NULL
       ORDER BY title ASC`,
      [course.id],
    ),
    db.one(
      `SELECT COUNT(*) AS count, ROUND(AVG(rating), 2) AS averageRating
       FROM feedbacks WHERE course_id = ?`,
      [course.id],
    ),
    db.one('SELECT COUNT(*) AS count FROM course_bookings WHERE course_id = ?', [course.id]),
    user
      ? db.one('SELECT id FROM course_bookings WHERE user_id = ? AND course_id = ?', [user.id, course.id])
      : null,
  ]);

  sendData(res, {
    ...course,
    events,
    materials,
    feedback: {
      count: Number(feedback.count),
      averageRating: feedback.averageRating === null ? null : Number(feedback.averageRating),
    },
    bookingCount: Number(bookingCount.count),
    bookedByMe: Boolean(myBooking),
  });
}));

router.post('/', requireAdmin, asyncHandler(async (req, res) => {
  const name = requireString(req.body.name, 'name', { max: 255 });
  const id = crypto.randomUUID();

  await db.query(
    `INSERT INTO courses
      (id, name, description, category, target_group, max_participants, min_age, max_age, status)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      id,
      name,
      optString(req.body.description) ?? null,
      optString(req.body.category, 100) || 'allgemein',
      optString(req.body.targetGroup, 100) || 'alle',
      optInt(req.body.maxParticipants, 30),
      optInt(req.body.minAge, 0),
      optInt(req.body.maxAge, 100),
      optEnum(req.body.status, COURSE_STATUS, 'entwurf'),
    ],
  );

  sendData(res.status(201), await loadCourse(id));
}));

router.patch('/:id', requireAdmin, asyncHandler(async (req, res) => {
  const course = await loadCourse(req.params.id);
  if (!course) throw new HttpError(404, 'not_found', 'Kurs nicht gefunden.');

  const updates = [];
  const params = [];
  const add = (column, value) => {
    if (value === undefined) return;
    updates.push(`${column} = ?`);
    params.push(value);
  };

  if (req.body.name !== undefined) {
    add('name', requireString(req.body.name, 'name', { max: 255 }));
  }
  add('description', optString(req.body.description));
  add('category', optString(req.body.category, 100));
  add('target_group', optString(req.body.targetGroup, 100));
  add('max_participants', optInt(req.body.maxParticipants, course.maxParticipants));
  add('min_age', optInt(req.body.minAge, course.minAge));
  add('max_age', optInt(req.body.maxAge, course.maxAge));
  add('status', optEnum(req.body.status, COURSE_STATUS, undefined));

  if (updates.length) {
    params.push(course.id);
    await db.query(`UPDATE courses SET ${updates.join(', ')} WHERE id = ?`, params);
  }

  sendData(res, await loadCourse(course.id));
}));

router.delete('/:id', requireAdmin, asyncHandler(async (req, res) => {
  const course = await loadCourse(req.params.id);
  if (!course) throw new HttpError(404, 'not_found', 'Kurs nicht gefunden.');

  await db.query('UPDATE courses SET deleted_at = NOW() WHERE id = ?', [course.id]);
  res.status(204).end();
}));

module.exports = router;

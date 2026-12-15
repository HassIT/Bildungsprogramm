'use strict';

const crypto = require('node:crypto');
const express = require('express');
const db = require('../db');
const { requireAuth, resolveUser } = require('../auth');
const { ensureCategory } = require('../category_registry');
const { COURSE_STATUS, syncCourseStatus } = require('../course_status');
const {
  HttpError,
  asyncHandler,
  buildWhere,
  pagination,
  requireString,
  sendData,
} = require('../http');

const router = express.Router();

const baseSelect = `
  SELECT
    c.id, c.name, c.description, c.category,
    cc.id AS categoryId,
    cc.status AS categoryStatus,
    c.target_group AS targetGroup,
    c.max_participants AS maxParticipants,
    c.min_age AS minAge,
    c.max_age AS maxAge,
    c.status, c.created_by AS createdBy,
    TRIM(CONCAT_WS(' ', u.first_name, u.last_name)) AS creatorName,
    u.email AS creatorEmail,
    c.created_at AS createdAt, c.updated_at AS updatedAt
  FROM courses c
  LEFT JOIN course_categories cc ON cc.name = c.category
  LEFT JOIN users u ON u.id = c.created_by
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
  return db.one(`${baseSelect} WHERE c.id = ? AND c.deleted_at IS NULL`, [id]);
}

/** Darf der Benutzer den Kurs verwalten (Erfasser oder Admin)? */
function canManageCourse(user, course) {
  if (!user) return false;
  if (user.role === 'admin') return true;
  return course.createdBy != null && String(course.createdBy) === String(user.id);
}

function requireCourseManager(user, course) {
  if (!canManageCourse(user, course)) {
    throw new HttpError(
      403,
      'forbidden',
      'Nur der Erfasser des Kurses oder ein Administrator darf diesen Vorgang ausführen.',
    );
  }
}

router.get('/', asyncHandler(async (req, res) => {
  const { limit, offset } = pagination(req);
  const where = buildWhere([
    { sql: 'c.deleted_at IS NULL', value: true },
    { sql: 'c.category = ?', value: req.query.category },
    { sql: 'c.status = ?', value: req.query.status },
    {
      sql: '(c.name LIKE ? OR c.description LIKE ?)',
      value: req.query.q ? [`%${req.query.q}%`, `%${req.query.q}%`] : undefined,
    },
  ]);

  const [rows, countRow] = await Promise.all([
    db.query(
      `${baseSelect} ${where.sql} ORDER BY c.name ASC LIMIT ? OFFSET ?`,
      [...where.params, limit, offset],
    ),
    db.one(`SELECT COUNT(*) AS total FROM courses c ${where.sql}`, where.params),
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

router.post('/', requireAuth, asyncHandler(async (req, res) => {
  const name = requireString(req.body.name, 'name', { max: 255 });
  const category = optString(req.body.category, 100) || 'allgemein';
  // Unbekannte Kategorien werden automatisch zur Prüfung vorgemerkt.
  await ensureCategory(category);
  const id = crypto.randomUUID();

  await db.query(
    `INSERT INTO courses
      (id, name, description, category, target_group, max_participants, min_age, max_age, status, created_by)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      id,
      name,
      optString(req.body.description) ?? null,
      category,
      optString(req.body.targetGroup, 100) || 'alle',
      optInt(req.body.maxParticipants, 30),
      optInt(req.body.minAge, 0),
      optInt(req.body.maxAge, 100),
      optEnum(req.body.status, COURSE_STATUS, 'geplant'),
      req.user.id,
    ],
  );
  await syncCourseStatus(id);

  sendData(res.status(201), await loadCourse(id));
}));

router.patch('/:id', requireAuth, asyncHandler(async (req, res) => {
  const course = await loadCourse(req.params.id);
  if (!course) throw new HttpError(404, 'not_found', 'Kurs nicht gefunden.');
  requireCourseManager(req.user, course);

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
  if (req.body.category !== undefined) {
    const category = optString(req.body.category, 100) || 'allgemein';
    await ensureCategory(category);
    add('category', category);
  }
  add('target_group', optString(req.body.targetGroup, 100));
  add('max_participants', optInt(req.body.maxParticipants, course.maxParticipants));
  add('min_age', optInt(req.body.minAge, course.minAge));
  add('max_age', optInt(req.body.maxAge, course.maxAge));
  add('status', optEnum(req.body.status, COURSE_STATUS, undefined));

  if (updates.length) {
    params.push(course.id);
    await db.query(`UPDATE courses SET ${updates.join(', ')} WHERE id = ?`, params);
    await syncCourseStatus(course.id);
  }

  sendData(res, await loadCourse(course.id));
}));

router.delete('/:id', requireAuth, asyncHandler(async (req, res) => {
  const course = await loadCourse(req.params.id);
  if (!course) throw new HttpError(404, 'not_found', 'Kurs nicht gefunden.');
  requireCourseManager(req.user, course);

  await db.query('UPDATE courses SET deleted_at = NOW() WHERE id = ?', [course.id]);
  // Verwaiste, automatisch angelegte Prüf-Kategorien aufräumen.
  await db.query(
    `DELETE FROM course_categories
     WHERE status = 'in_pruefung'
       AND NOT EXISTS (
         SELECT 1 FROM courses WHERE deleted_at IS NULL AND category = course_categories.name
       )`,
  );
  res.status(204).end();
}));

module.exports = router;

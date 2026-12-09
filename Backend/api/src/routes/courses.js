'use strict';

const express = require('express');
const db = require('../db');
const {
  HttpError,
  asyncHandler,
  buildWhere,
  pagination,
  sendData,
} = require('../http');

const router = express.Router();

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
  const course = await db.one(`${baseSelect} WHERE id = ? AND deleted_at IS NULL`, [req.params.id]);
  if (!course) throw new HttpError(404, 'not_found', 'Kurs nicht gefunden.');

  const [events, materials, feedback] = await Promise.all([
    db.query(
      `SELECT id, title, location, start_time AS startTime, end_time AS endTime,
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
  ]);

  sendData(res, {
    ...course,
    events,
    materials,
    feedback: {
      count: Number(feedback.count),
      averageRating: feedback.averageRating === null ? null : Number(feedback.averageRating),
    },
  });
}));

module.exports = router;

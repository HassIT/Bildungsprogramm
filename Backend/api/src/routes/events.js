'use strict';

const express = require('express');
const db = require('../db');
const { HttpError, asyncHandler, buildWhere, pagination, sendData } = require('../http');

const router = express.Router();

const baseSelect = `
  SELECT
    e.id, e.course_id AS courseId, c.name AS courseName,
    e.title, e.description, e.location,
    e.start_time AS startTime, e.end_time AS endTime,
    e.max_participants AS maxParticipants,
    (SELECT COUNT(*) FROM registrations r
      WHERE r.event_id = e.id AND r.status <> 'abgemeldet') AS registeredCount,
    e.status, e.created_at AS createdAt, e.updated_at AS updatedAt
  FROM events e
  JOIN courses c ON c.id = e.course_id
`;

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
  const event = await db.one(`${baseSelect} WHERE e.id = ? AND e.deleted_at IS NULL`, [req.params.id]);
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');

  const [statusCounts, feedback] = await Promise.all([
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
  ]);

  sendData(res, {
    ...event,
    registrationStatus: Object.fromEntries(
      statusCounts.map((row) => [row.status, Number(row.count)]),
    ),
    feedback: {
      count: Number(feedback.count),
      averageRating: feedback.averageRating === null ? null : Number(feedback.averageRating),
    },
  });
}));

module.exports = router;

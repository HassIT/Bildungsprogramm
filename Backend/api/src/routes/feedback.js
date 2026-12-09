'use strict';

const crypto = require('node:crypto');
const express = require('express');
const db = require('../db');
const {
  HttpError,
  asyncHandler,
  buildWhere,
  intParam,
  pagination,
  requireString,
  requireUuid,
  sendData,
} = require('../http');

const router = express.Router();

const baseSelect = `
  SELECT
    f.id, f.person_id AS personId, f.course_id AS courseId, f.event_id AS eventId,
    f.rating, f.comment, f.created_at AS createdAt,
    CONCAT(p.first_name, ' ', p.last_name) AS personName,
    c.name AS courseName
  FROM feedbacks f
  JOIN persons p ON p.id = f.person_id
  JOIN courses c ON c.id = f.course_id
`;

router.get('/', asyncHandler(async (req, res) => {
  const { limit, offset } = pagination(req);
  const where = buildWhere([
    { sql: '1 = 1', value: true },
    { sql: 'f.course_id = ?', value: req.query.courseId },
    { sql: 'f.event_id = ?', value: req.query.eventId },
    { sql: 'f.person_id = ?', value: req.query.personId },
  ]);

  const [rows, countRow] = await Promise.all([
    db.query(
      `${baseSelect} ${where.sql} ORDER BY f.created_at DESC LIMIT ? OFFSET ?`,
      [...where.params, limit, offset],
    ),
    db.one(`SELECT COUNT(*) AS total FROM feedbacks f ${where.sql}`, where.params),
  ]);

  sendData(res, rows, { total: Number(countRow.total), limit, offset });
}));

router.post('/', asyncHandler(async (req, res) => {
  const personId = requireUuid(req.body.personId, 'personId');
  const courseId = requireUuid(req.body.courseId, 'courseId');
  const eventId = req.body.eventId ? requireUuid(req.body.eventId, 'eventId') : null;
  const rating = intParam(req.body.rating, undefined, { min: 1, max: 5 });
  const comment = req.body.comment
    ? requireString(req.body.comment, 'comment', { max: 4000 })
    : null;

  if (!rating) throw new HttpError(400, 'validation_error', 'rating muss zwischen 1 und 5 liegen.');

  const [person, course] = await Promise.all([
    db.one('SELECT id FROM persons WHERE id = ? AND deleted_at IS NULL', [personId]),
    db.one('SELECT id FROM courses WHERE id = ? AND deleted_at IS NULL', [courseId]),
  ]);
  if (!person) throw new HttpError(404, 'not_found', 'Person nicht gefunden.');
  if (!course) throw new HttpError(404, 'not_found', 'Kurs nicht gefunden.');
  if (eventId) {
    const event = await db.one('SELECT id FROM events WHERE id = ?', [eventId]);
    if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');
  }

  const id = crypto.randomUUID();
  await db.query(
    `INSERT INTO feedbacks (id, person_id, course_id, event_id, rating, comment)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [id, personId, courseId, eventId, rating, comment],
  );

  const created = await db.one(`${baseSelect} WHERE f.id = ?`, [id]);
  sendData(res.status(201), created);
}));

module.exports = router;

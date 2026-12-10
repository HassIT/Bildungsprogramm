'use strict';

const crypto = require('node:crypto');
const express = require('express');
const db = require('../db');
const { requireAuth } = require('../auth');
const { HttpError, asyncHandler, requireUuid, sendData } = require('../http');

const router = express.Router();

const baseSelect = `
  SELECT
    b.id, b.course_id AS courseId, c.name AS courseName,
    b.status, b.created_at AS createdAt
  FROM course_bookings b
  JOIN courses c ON c.id = b.course_id
`;

/** Alle Buchungen des angemeldeten Benutzers. */
router.get('/', requireAuth, asyncHandler(async (req, res) => {
  const rows = await db.query(
    `${baseSelect} WHERE b.user_id = ? ORDER BY b.created_at DESC`,
    [req.user.id],
  );
  sendData(res, rows, { total: rows.length });
}));

/** Kurs buchen (idempotent). */
router.post('/:courseId', requireAuth, asyncHandler(async (req, res) => {
  const courseId = requireUuid(req.params.courseId, 'courseId');
  const course = await db.one(
    'SELECT id FROM courses WHERE id = ? AND deleted_at IS NULL',
    [courseId],
  );
  if (!course) throw new HttpError(404, 'not_found', 'Kurs nicht gefunden.');

  const existing = await db.one(
    'SELECT id FROM course_bookings WHERE user_id = ? AND course_id = ?',
    [req.user.id, courseId],
  );
  if (!existing) {
    await db.query(
      'INSERT INTO course_bookings (id, user_id, course_id, status) VALUES (?, ?, ?, ?)',
      [crypto.randomUUID(), req.user.id, courseId, 'gebucht'],
    );
  }

  const booking = await db.one(
    `${baseSelect} WHERE b.user_id = ? AND b.course_id = ?`,
    [req.user.id, courseId],
  );
  sendData(res.status(existing ? 200 : 201), booking);
}));

/** Buchung stornieren. */
router.delete('/:courseId', requireAuth, asyncHandler(async (req, res) => {
  const courseId = requireUuid(req.params.courseId, 'courseId');
  await db.query(
    'DELETE FROM course_bookings WHERE user_id = ? AND course_id = ?',
    [req.user.id, courseId],
  );
  res.status(204).end();
}));

module.exports = router;

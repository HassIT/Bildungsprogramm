'use strict';

const express = require('express');
const db = require('../db');
const { HttpError, asyncHandler, buildWhere, pagination, sendData } = require('../http');

const router = express.Router();

const baseSelect = `
  SELECT
    id, first_name AS firstName, last_name AS lastName,
    email, phone, date_of_birth AS dateOfBirth, role, notes,
    created_at AS createdAt, updated_at AS updatedAt
  FROM persons
`;

router.get('/', asyncHandler(async (req, res) => {
  const { limit, offset } = pagination(req);
  const where = buildWhere([
    { sql: 'deleted_at IS NULL', value: true },
    { sql: 'role = ?', value: req.query.role },
    {
      sql: '(first_name LIKE ? OR last_name LIKE ? OR email LIKE ?)',
      value: req.query.q
        ? [`%${req.query.q}%`, `%${req.query.q}%`, `%${req.query.q}%`]
        : undefined,
    },
  ]);

  const [rows, countRow] = await Promise.all([
    db.query(
      `${baseSelect} ${where.sql} ORDER BY last_name ASC, first_name ASC LIMIT ? OFFSET ?`,
      [...where.params, limit, offset],
    ),
    db.one(`SELECT COUNT(*) AS total FROM persons ${where.sql}`, where.params),
  ]);

  sendData(res, rows, { total: Number(countRow.total), limit, offset });
}));

router.get('/:id', asyncHandler(async (req, res) => {
  const person = await db.one(`${baseSelect} WHERE id = ? AND deleted_at IS NULL`, [req.params.id]);
  if (!person) throw new HttpError(404, 'not_found', 'Person nicht gefunden.');

  const [children, parents, registrations] = await Promise.all([
    db.query(
      `SELECT p.id, p.first_name AS firstName, p.last_name AS lastName,
              p.date_of_birth AS dateOfBirth, f.relationship_type AS relationshipType
       FROM family_relationships f
       JOIN persons p ON p.id = f.child_id
       WHERE f.parent_id = ?
       ORDER BY p.first_name ASC`,
      [person.id],
    ),
    db.query(
      `SELECT p.id, p.first_name AS firstName, p.last_name AS lastName,
              p.email, f.relationship_type AS relationshipType
       FROM family_relationships f
       JOIN persons p ON p.id = f.parent_id
       WHERE f.child_id = ?
       ORDER BY p.first_name ASC`,
      [person.id],
    ),
    db.query(
      `SELECT r.id, r.status, r.registered_at AS registeredAt,
              e.id AS eventId, e.title AS eventTitle, e.start_time AS startTime
       FROM registrations r
       JOIN events e ON e.id = r.event_id
       WHERE r.person_id = ?
       ORDER BY e.start_time DESC`,
      [person.id],
    ),
  ]);

  sendData(res, { ...person, children, parents, registrations });
}));

module.exports = router;

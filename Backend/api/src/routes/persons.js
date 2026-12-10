'use strict';

const crypto = require('node:crypto');
const express = require('express');
const db = require('../db');
const { requireAdmin } = require('../auth');
const {
  HttpError,
  asyncHandler,
  buildWhere,
  pagination,
  requireString,
  sendData,
} = require('../http');

const router = express.Router();

const PERSON_ROLES = ['teilnehmer', 'eltern', 'kind', 'lehrer', 'organisator'];

const baseSelect = `
  SELECT
    id, first_name AS firstName, last_name AS lastName,
    email, phone, date_of_birth AS dateOfBirth, role, notes,
    created_at AS createdAt, updated_at AS updatedAt
  FROM persons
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

function optEnum(value, allowed, fallback) {
  if (value === undefined || value === null || value === '') return fallback;
  if (!allowed.includes(value)) {
    throw new HttpError(400, 'validation_error', `Wert muss einer von: ${allowed.join(', ')} sein.`);
  }
  return value;
}

/** Wandelt ein Datum in das MySQL-DATE-Format (YYYY-MM-DD) um. */
function toMysqlDate(value) {
  if (value === undefined) return undefined;
  if (value === null || value === '') return null;
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) {
    throw new HttpError(400, 'validation_error', 'Ungültiges Datum.');
  }
  const pad = (n) => String(n).padStart(2, '0');
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

async function loadPerson(id) {
  return db.one(`${baseSelect} WHERE id = ? AND deleted_at IS NULL`, [id]);
}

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
  const person = await loadPerson(req.params.id);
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

router.post('/', requireAdmin, asyncHandler(async (req, res) => {
  const firstName = requireString(req.body.firstName, 'firstName', { max: 100 });
  const lastName = requireString(req.body.lastName, 'lastName', { max: 100 });
  const id = crypto.randomUUID();

  await db.query(
    `INSERT INTO persons
      (id, first_name, last_name, email, phone, date_of_birth, role, notes)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      id,
      firstName,
      lastName,
      optString(req.body.email, 255) ?? null,
      optString(req.body.phone, 30) ?? null,
      toMysqlDate(req.body.dateOfBirth) ?? null,
      optEnum(req.body.role, PERSON_ROLES, 'teilnehmer'),
      optString(req.body.notes) ?? null,
    ],
  );

  sendData(res.status(201), await loadPerson(id));
}));

router.patch('/:id', requireAdmin, asyncHandler(async (req, res) => {
  const person = await loadPerson(req.params.id);
  if (!person) throw new HttpError(404, 'not_found', 'Person nicht gefunden.');

  const updates = [];
  const params = [];
  const add = (column, value) => {
    if (value === undefined) return;
    updates.push(`${column} = ?`);
    params.push(value);
  };

  if (req.body.firstName !== undefined) {
    add('first_name', requireString(req.body.firstName, 'firstName', { max: 100 }));
  }
  if (req.body.lastName !== undefined) {
    add('last_name', requireString(req.body.lastName, 'lastName', { max: 100 }));
  }
  add('email', optString(req.body.email, 255));
  add('phone', optString(req.body.phone, 30));
  add('date_of_birth', toMysqlDate(req.body.dateOfBirth));
  add('role', optEnum(req.body.role, PERSON_ROLES, undefined));
  add('notes', optString(req.body.notes));

  if (updates.length) {
    params.push(person.id);
    await db.query(`UPDATE persons SET ${updates.join(', ')} WHERE id = ?`, params);
  }

  sendData(res, await loadPerson(person.id));
}));

router.delete('/:id', requireAdmin, asyncHandler(async (req, res) => {
  const person = await loadPerson(req.params.id);
  if (!person) throw new HttpError(404, 'not_found', 'Person nicht gefunden.');

  await db.query('UPDATE persons SET deleted_at = NOW() WHERE id = ?', [person.id]);
  res.status(204).end();
}));

module.exports = router;

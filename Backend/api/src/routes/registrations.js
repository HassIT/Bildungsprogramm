'use strict';

const crypto = require('node:crypto');
const express = require('express');
const db = require('../db');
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

const VALID_STATUS = ['angemeldet', 'bestaetigt', 'teilgenommen', 'abgemeldet', 'warteliste'];
const ACTIVE_STATUS = ['angemeldet', 'bestaetigt', 'teilgenommen'];

const baseSelect = `
  SELECT
    r.id, r.person_id AS personId, r.event_id AS eventId, r.status,
    r.registered_at AS registeredAt, r.cancelled_at AS cancelledAt, r.notes,
    CONCAT(p.first_name, ' ', p.last_name) AS personName,
    e.title AS eventTitle, e.start_time AS startTime
  FROM registrations r
  JOIN persons p ON p.id = r.person_id
  JOIN events e ON e.id = r.event_id
`;

async function loadRegistration(id) {
  return db.one(`${baseSelect} WHERE r.id = ?`, [id]);
}

router.get('/', asyncHandler(async (req, res) => {
  const { limit, offset } = pagination(req);
  const where = buildWhere([
    { sql: '1 = 1', value: true },
    { sql: 'r.person_id = ?', value: req.query.personId },
    { sql: 'r.event_id = ?', value: req.query.eventId },
    { sql: 'r.status = ?', value: req.query.status },
  ]);

  const [rows, countRow] = await Promise.all([
    db.query(
      `${baseSelect} ${where.sql} ORDER BY r.registered_at DESC LIMIT ? OFFSET ?`,
      [...where.params, limit, offset],
    ),
    db.one(`SELECT COUNT(*) AS total FROM registrations r ${where.sql}`, where.params),
  ]);

  sendData(res, rows, { total: Number(countRow.total), limit, offset });
}));

router.get('/:id', asyncHandler(async (req, res) => {
  const registration = await loadRegistration(req.params.id);
  if (!registration) throw new HttpError(404, 'not_found', 'Anmeldung nicht gefunden.');
  sendData(res, registration);
}));

router.post('/', asyncHandler(async (req, res) => {
  const personId = requireUuid(req.body.personId, 'personId');
  const eventId = requireUuid(req.body.eventId, 'eventId');
  const notes = req.body.notes ? requireString(req.body.notes, 'notes', { max: 2000 }) : null;

  const [person, event, existing] = await Promise.all([
    db.one('SELECT id FROM persons WHERE id = ? AND deleted_at IS NULL', [personId]),
    db.one(
      'SELECT id, max_participants AS maxParticipants FROM events WHERE id = ? AND deleted_at IS NULL',
      [eventId],
    ),
    db.one('SELECT id FROM registrations WHERE person_id = ? AND event_id = ?', [personId, eventId]),
  ]);

  if (!person) throw new HttpError(404, 'not_found', 'Person nicht gefunden.');
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');
  if (existing) {
    throw new HttpError(409, 'conflict', 'Für diese Person existiert bereits eine Anmeldung.');
  }

  const countRow = await db.one(
    `SELECT COUNT(*) AS count FROM registrations
     WHERE event_id = ? AND status IN (${ACTIVE_STATUS.map(() => '?').join(', ')})`,
    [eventId, ...ACTIVE_STATUS],
  );
  const isFull = Number(countRow.count) >= Number(event.maxParticipants || 0);
  const status = isFull ? 'warteliste' : 'angemeldet';

  const id = crypto.randomUUID();
  await db.query(
    `INSERT INTO registrations (id, person_id, event_id, status, notes)
     VALUES (?, ?, ?, ?, ?)`,
    [id, personId, eventId, status, notes],
  );

  sendData(res.status(201), await loadRegistration(id));
}));

router.patch('/:id', asyncHandler(async (req, res) => {
  const registration = await loadRegistration(req.params.id);
  if (!registration) throw new HttpError(404, 'not_found', 'Anmeldung nicht gefunden.');

  const status = req.body.status;
  if (!VALID_STATUS.includes(status)) {
    throw new HttpError(
      400,
      'validation_error',
      `status muss einer von: ${VALID_STATUS.join(', ')} sein.`,
    );
  }
  const notes = req.body.notes !== undefined
    ? requireString(req.body.notes, 'notes', { max: 2000 })
    : registration.notes;

  await db.query(
    `UPDATE registrations
     SET status = ?, notes = ?, cancelled_at = ?
     WHERE id = ?`,
    [status, notes, status === 'abgemeldet' ? new Date() : null, registration.id],
  );

  sendData(res, await loadRegistration(registration.id));
}));

router.delete('/:id', asyncHandler(async (req, res) => {
  const registration = await loadRegistration(req.params.id);
  if (!registration) throw new HttpError(404, 'not_found', 'Anmeldung nicht gefunden.');

  await db.query('DELETE FROM registrations WHERE id = ?', [registration.id]);
  res.status(204).end();
}));

module.exports = router;

'use strict';

/**
 * Ein-Klick-Anmeldung zu Veranstaltungen für den angemeldeten Benutzer.
 *
 * Die bestehende `registrations`-Tabelle arbeitet personenbasiert. Für
 * Benutzerkonten wird daher anhand der E-Mail eine Person gesucht und bei
 * Bedarf automatisch angelegt. So landen Anmeldungen dort, wo auch das
 * Backoffice sie erwartet (inkl. Kapazität und Warteliste).
 */

const crypto = require('node:crypto');
const express = require('express');
const db = require('../db');
const { requireAuth } = require('../auth');
const { trackContentAccess } = require('../content_access');
const { HttpError, asyncHandler, requireUuid, sendData } = require('../http');

const router = express.Router();

const ACTIVE_STATUS = ['angemeldet', 'bestaetigt', 'teilgenommen'];

const registrationSelect = `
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
  return db.one(`${registrationSelect} WHERE r.id = ?`, [id]);
}

async function findPersonForUser(user) {
  return db.one(
    `SELECT id FROM persons
     WHERE email = ? AND deleted_at IS NULL
     LIMIT 1`,
    [user.email],
  );
}

/** Findet oder erstellt die Person zum angemeldeten Benutzer. */
async function ensurePersonForUser(user) {
  const existing = await findPersonForUser(user);
  if (existing) return existing.id;

  const id = crypto.randomUUID();
  const firstName = String(user.firstName || '').trim() || 'Benutzer';
  const lastName = String(user.lastName || '').trim();

  await db.query(
    `INSERT INTO persons (id, first_name, last_name, email, phone, role)
     VALUES (?, ?, ?, ?, ?, 'teilnehmer')`,
    [id, firstName.slice(0, 100), lastName.slice(0, 100), user.email, user.phone || null],
  );
  return id;
}

/** Prüft, ob eine Person bereits eine Anmeldung zu einem Termin hat. */
async function findRegistration(personId, eventId) {
  return db.one(
    `SELECT * FROM registrations WHERE person_id = ? AND event_id = ? LIMIT 1`,
    [personId, eventId],
  );
}

async function loadEvent(eventId) {
  return db.one(
    `SELECT id, title, start_time AS startTime,
            max_participants AS maxParticipants, status,
            (e.start_time < NOW()) AS isPast
     FROM events e
     WHERE id = ? AND deleted_at IS NULL`,
    [eventId],
  );
}

async function nextStatus(event) {
  const countRow = await db.one(
    `SELECT COUNT(*) AS count FROM registrations
     WHERE event_id = ? AND status IN (${ACTIVE_STATUS.map(() => '?').join(', ')})`,
    [event.id, ...ACTIVE_STATUS],
  );
  const max = Number(event.maxParticipants || 0);
  const isFull = max > 0 && Number(countRow.count) >= max;
  return isFull ? 'warteliste' : 'angemeldet';
}

function validateBookable(event) {
  if (!event) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');
  if (event.status === 'abgesagt' || event.status === 'abgeschlossen') {
    throw new HttpError(400, 'not_bookable', 'Für diesen Termin ist keine Anmeldung mehr möglich.');
  }
  if (Number(event.isPast) === 1) {
    throw new HttpError(400, 'event_past', 'Dieser Termin liegt in der Vergangenheit.');
  }
}

/** Status der eigenen Anmeldung zu einem Termin. */
router.get('/:eventId', requireAuth, asyncHandler(async (req, res) => {
  const eventId = requireUuid(req.params.eventId, 'eventId');
  const person = await findPersonForUser(req.user);
  const registration = person ? await findRegistration(person.id, eventId) : null;

  sendData(res, {
    eventId,
    registered: Boolean(
      registration && registration.status !== 'abgemeldet' && registration.status !== 'storniert',
    ),
    status: registration && registration.status !== 'abgemeldet' ? registration.status : null,
    registrationId: registration ? registration.id : null,
  });
}));

/** Termin mit einem Klick buchen (idempotent). */
router.post('/:eventId', requireAuth, asyncHandler(async (req, res) => {
  const eventId = requireUuid(req.params.eventId, 'eventId');
  const event = await loadEvent(eventId);
  validateBookable(event);

  const personId = await ensurePersonForUser(req.user);
  const existing = await findRegistration(personId, eventId);

  if (existing) {
    // Abgemeldete Anmeldung reaktivieren, aktive unverändert zurückgeben.
    if (existing.status === 'abgemeldet' || existing.status === 'storniert') {
      const status = await nextStatus(event);
      await db.query(
        `UPDATE registrations
         SET status = ?, cancelled_at = NULL, registered_at = NOW()
         WHERE id = ?`,
        [status, existing.id],
      );
      await trackContentAccess(req.user.id, 'event', eventId);
      return sendData(res, await loadRegistration(existing.id));
    }
    await trackContentAccess(req.user.id, 'event', eventId);
    return sendData(res, await loadRegistration(existing.id));
  }

  const status = await nextStatus(event);
  const id = crypto.randomUUID();
  await db.query(
    `INSERT INTO registrations (id, person_id, event_id, status)
     VALUES (?, ?, ?, ?)`,
    [id, personId, eventId, status],
  );

  await trackContentAccess(req.user.id, 'event', eventId);
  sendData(res.status(201), await loadRegistration(id));
}));

/** Eigene Anmeldung zu einem Termin zurückziehen (idempotent). */
router.delete('/:eventId', requireAuth, asyncHandler(async (req, res) => {
  const eventId = requireUuid(req.params.eventId, 'eventId');
  const person = await db.one(
    `SELECT id FROM persons WHERE email = ? AND deleted_at IS NULL LIMIT 1`,
    [req.user.email],
  );
  if (!person) {
    res.status(204).end();
    return;
  }

  const registration = await findRegistration(person.id, eventId);
  if (registration && registration.status !== 'abgemeldet') {
    await db.query(
      `UPDATE registrations
       SET status = 'abgemeldet', cancelled_at = NOW()
       WHERE id = ?`,
      [registration.id],
    );
  }
  res.status(204).end();
}));

module.exports = router;

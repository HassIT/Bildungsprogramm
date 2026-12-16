'use strict';

const crypto = require('node:crypto');
const fs = require('fs/promises');
const os = require('node:os');
const path = require('node:path');
const express = require('express');
const multer = require('multer');

const db = require('../db');
const { ensureBarcodeCode, decodeBarcodeFromFile } = require('../barcode');
const { requireAuth } = require('../auth');
const { syncCourseStatus } = require('../course_status');
const { HttpError, asyncHandler, requireUuid, sendData } = require('../http');

const router = express.Router();

const MAX_IMAGE_BYTES = 10 * 1024 * 1024;
const IMAGE_EXTENSIONS = new Set(['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp']);

const upload = multer({
  dest: path.join(os.tmpdir(), 'bdp-barcode-'),
  limits: { files: 1, fileSize: MAX_IMAGE_BYTES },
  fileFilter(_req, file, cb) {
    const ext = path.extname(file.originalname || '').toLowerCase();
    const ok = file.mimetype.startsWith('image/') || IMAGE_EXTENSIONS.has(ext);
    if (!ok) {
      return cb(new HttpError(
        400,
        'invalid_file_type',
        'Bitte ein Foto bzw. Bild des Barcodes hochladen (JPG, PNG, GIF, BMP oder WebP).',
      ));
    }
    return cb(null, true);
  },
});

function uploadImage(req, res, next) {
  upload.single('image')(req, res, (err) => {
    if (!err) return next();
    if (err instanceof multer.MulterError) {
      const message = err.code === 'LIMIT_FILE_SIZE'
        ? 'Das Bild ist zu groß (maximal 10 MB).'
        : `Upload fehlgeschlagen: ${err.message}`;
      return next(new HttpError(400, 'upload_error', message));
    }
    return next(err);
  });
}

function parseUserId(value) {
  const id = Number.parseInt(value, 10);
  if (!Number.isInteger(id) || id <= 0) {
    throw new HttpError(400, 'validation_error', 'Benutzer-ID ist ungültig.');
  }
  return id;
}

function displayName(row) {
  return [row.firstName, row.lastName].filter((part) => part && part.trim()).join(' ').trim()
    || row.email;
}

function deputyRow(row) {
  const entry = {
    id: row.id,
    scope: row.eventId ? 'event' : 'all',
    eventId: row.eventId,
    eventTitle: row.eventTitle,
    deputyUserId: row.deputyUserId,
    firstName: row.firstName,
    lastName: row.lastName,
    email: row.email,
    barcodeCode: row.barcodeCode,
    createdAt: row.createdAt,
  };
  return { ...entry, displayName: displayName(entry) };
}

async function loadDeputy(id) {
  const row = await db.one(
    `SELECT d.id, d.event_id AS eventId, e.title AS eventTitle, d.created_at AS createdAt,
            u.id AS deputyUserId, u.first_name AS firstName, u.last_name AS lastName,
            u.email, u.barcode_code AS barcodeCode
     FROM user_deputies d
     JOIN users u ON u.id = d.deputy_user_id
     LEFT JOIN events e ON e.id = d.event_id
     WHERE d.id = ?`,
    [id],
  );
  return row ? deputyRow(row) : null;
}

/** Prüft, ob der angemeldete Benutzer für den Vertretenen stornieren darf. */
async function requireDeputyLink(req, representedUserId, { eventId = null, permanentOnly = false } = {}) {
  if (representedUserId === Number(req.user.id)) {
    throw new HttpError(400, 'validation_error', 'Eigene Buchungen bitte direkt stornieren.');
  }
  const represented = await db.one(
    'SELECT id, email, first_name AS firstName, last_name AS lastName, deputies_enabled AS deputiesEnabled FROM users WHERE id = ? AND deleted_at IS NULL',
    [representedUserId],
  );
  if (!represented) throw new HttpError(404, 'not_found', 'Benutzer nicht gefunden.');

  let link;
  if (permanentOnly) {
    link = await db.one(
      `SELECT id FROM user_deputies
       WHERE user_id = ? AND deputy_user_id = ? AND event_id IS NULL LIMIT 1`,
      [representedUserId, req.user.id],
    );
  } else {
    link = await db.one(
      `SELECT id FROM user_deputies
       WHERE user_id = ? AND deputy_user_id = ? AND (event_id IS NULL OR event_id = ?) LIMIT 1`,
      [representedUserId, req.user.id, eventId],
    );
  }
  if (!link) {
    throw new HttpError(403, 'forbidden', 'Du bist für diesen Benutzer nicht als Stellvertreter hinterlegt.');
  }
  if (!Number(represented.deputiesEnabled)) {
    throw new HttpError(403, 'deputies_disabled', 'Die Stellvertreter-Regelung ist für diesen Benutzer deaktiviert.');
  }
  return represented;
}

/** Eigene Barcode-Infos, Stellvertreter und vertretene Buchungen. */
router.get('/', requireAuth, asyncHandler(async (req, res) => {
  const barcodeCode = await ensureBarcodeCode(req.user.id);
  const me = await db.one(
    'SELECT deputies_enabled AS deputiesEnabled FROM users WHERE id = ?',
    [req.user.id],
  );

  const [deputies, representedRows] = await Promise.all([
    db.query(
      `SELECT d.id, d.event_id AS eventId, e.title AS eventTitle, d.created_at AS createdAt,
              u.id AS deputyUserId, u.first_name AS firstName, u.last_name AS lastName,
              u.email, u.barcode_code AS barcodeCode
       FROM user_deputies d
       JOIN users u ON u.id = d.deputy_user_id
       LEFT JOIN events e ON e.id = d.event_id
       WHERE d.user_id = ? AND u.deleted_at IS NULL
       ORDER BY d.created_at DESC`,
      [req.user.id],
    ),
    db.query(
      `SELECT d.id AS linkId, d.event_id AS eventId, e.title AS eventTitle,
              d.created_at AS createdAt, u.id AS userId, u.first_name AS firstName,
              u.last_name AS lastName, u.email, u.barcode_code AS barcodeCode,
              u.deputies_enabled AS deputiesEnabled
       FROM user_deputies d
       JOIN users u ON u.id = d.user_id
       LEFT JOIN events e ON e.id = d.event_id
       WHERE d.deputy_user_id = ? AND u.deleted_at IS NULL
       ORDER BY d.created_at DESC`,
      [req.user.id],
    ),
  ]);

  const represented = representedRows.map((row) => ({
    linkId: row.linkId,
    userId: row.userId,
    firstName: row.firstName,
    lastName: row.lastName,
    email: row.email,
    barcodeCode: row.barcodeCode,
    displayName: displayName(row),
    scope: row.eventId ? 'event' : 'all',
    eventId: row.eventId,
    eventTitle: row.eventTitle,
    enabled: Boolean(row.deputiesEnabled),
    createdAt: row.createdAt,
  }));

  const eventBookings = [];
  const courseBookings = [];
  const seenEvents = new Set();
  const seenCourses = new Set();

  for (const row of representedRows) {
    if (!Number(row.deputiesEnabled)) continue;
    const person = await db.one(
      'SELECT id, first_name AS firstName, last_name AS lastName FROM persons WHERE email = ? AND deleted_at IS NULL LIMIT 1',
      [row.email],
    );
    const representedName = displayName(row);

    if (person) {
      const params = [person.id];
      let eventFilter = '';
      if (row.eventId) {
        eventFilter = 'AND e.id = ?';
        params.push(row.eventId);
      }
      const bookings = await db.query(
        `SELECT r.id, r.status, r.registered_at AS registeredAt,
                e.id AS eventId, e.title AS eventTitle, e.start_time AS startTime,
                e.status AS eventStatus
         FROM registrations r
         JOIN events e ON e.id = r.event_id
         WHERE r.person_id = ?
           AND r.status IN ('angemeldet', 'bestaetigt', 'warteliste')
           AND e.deleted_at IS NULL
           AND e.start_time >= NOW()
           ${eventFilter}
         ORDER BY e.start_time ASC`,
        params,
      );
      for (const booking of bookings) {
        const key = `${row.userId}:${booking.eventId}`;
        if (seenEvents.has(key)) continue;
        seenEvents.add(key);
        eventBookings.push({
          ...booking,
          type: 'event',
          representedUserId: row.userId,
          representedName,
        });
      }
    }

    if (!row.eventId) {
      const bookings = await db.query(
        `SELECT b.id, b.course_id AS courseId, c.name AS courseName, b.status,
                b.created_at AS createdAt
         FROM course_bookings b
         JOIN courses c ON c.id = b.course_id
         WHERE b.user_id = ? AND c.deleted_at IS NULL
         ORDER BY b.created_at DESC`,
        [row.userId],
      );
      for (const booking of bookings) {
        const key = `${row.userId}:${booking.courseId}`;
        if (seenCourses.has(key)) continue;
        seenCourses.add(key);
        courseBookings.push({
          ...booking,
          type: 'course',
          representedUserId: row.userId,
          representedName,
        });
      }
    }
  }

  sendData(res, {
    barcodeCode,
    deputiesEnabled: Boolean(me?.deputiesEnabled),
    deputies: deputies.map(deputyRow),
    represented,
    bookings: { events: eventBookings, courses: courseBookings },
  });
}));

/** Stellvertreter-Regelung aktivieren/deaktivieren. */
router.patch('/settings', requireAuth, asyncHandler(async (req, res) => {
  if (typeof req.body.enabled !== 'boolean') {
    throw new HttpError(400, 'validation_error', 'enabled muss true oder false sein.');
  }
  await db.query('UPDATE users SET deputies_enabled = ? WHERE id = ?', [req.body.enabled ? 1 : 0, req.user.id]);
  sendData(res, { deputiesEnabled: req.body.enabled });
}));

/** Verknüpft einen gefundenen Benutzer als Stellvertreter (idempotent). */
async function linkDeputy(ownerUserId, deputy, eventId) {
  if (deputy.id === Number(ownerUserId)) {
    throw new HttpError(400, 'self_not_allowed', 'Der eigene Barcode kann nicht als Stellvertreter hinzugefügt werden.');
  }
  const existing = eventId
    ? await db.one(
      'SELECT id FROM user_deputies WHERE user_id = ? AND deputy_user_id = ? AND event_id = ? LIMIT 1',
      [ownerUserId, deputy.id, eventId],
    )
    : await db.one(
      'SELECT id FROM user_deputies WHERE user_id = ? AND deputy_user_id = ? AND event_id IS NULL LIMIT 1',
      [ownerUserId, deputy.id],
    );
  if (existing) {
    return { deputy: await loadDeputy(existing.id), created: false };
  }

  const id = crypto.randomUUID();
  await db.query(
    'INSERT INTO user_deputies (id, user_id, deputy_user_id, event_id) VALUES (?, ?, ?, ?)',
    [id, ownerUserId, deputy.id, eventId],
  );
  return { deputy: await loadDeputy(id), created: true };
}

/** Optionalen Termin aus dem Request-Body lesen und prüfen. */
async function parseOptionalEventId(raw) {
  const value = typeof raw === 'string' ? raw.trim() : '';
  if (!value) return null;
  const eventId = requireUuid(value, 'eventId');
  const event = await db.one('SELECT id FROM events WHERE id = ? AND deleted_at IS NULL', [eventId]);
  if (!event) throw new HttpError(404, 'not_found', 'Termin nicht gefunden.');
  return eventId;
}

/** Stellvertreter per Klartext-Code hinzufügen (Alternative zum Foto). */
router.post('/code', requireAuth, asyncHandler(async (req, res) => {
  const rawCode = typeof req.body.code === 'string' ? req.body.code.trim().toUpperCase() : '';
  if (!rawCode) {
    throw new HttpError(400, 'validation_error', 'Bitte den Barcode-Code eingeben.');
  }
  const eventId = await parseOptionalEventId(req.body.eventId);

  const deputy = await db.one(
    `SELECT id, first_name AS firstName, last_name AS lastName, email, barcode_code AS barcodeCode
     FROM users
     WHERE UPPER(barcode_code) = ? AND deleted_at IS NULL
     LIMIT 1`,
    [rawCode],
  );
  if (!deputy) {
    throw new HttpError(404, 'not_found', 'Zu diesem Barcode wurde kein Benutzer gefunden.');
  }

  const result = await linkDeputy(req.user.id, deputy, eventId);
  sendData(res.status(result.created ? 201 : 200), result.deputy);
}));

/** Stellvertreter per Foto/Upload eines fremden Barcodes hinzufügen. */
router.post('/scan', requireAuth, uploadImage, asyncHandler(async (req, res) => {
  const file = req.file;
  if (!file) {
    throw new HttpError(400, 'upload_error', 'Bitte ein Foto oder Bild des Barcodes auswählen.');
  }

  try {
    const eventId = await parseOptionalEventId(req.body.eventId);

    const decoded = await decodeBarcodeFromFile(file.path);
    if (!decoded) {
      throw new HttpError(
        400,
        'barcode_not_recognized',
        'Der Barcode konnte auf dem Bild nicht erkannt werden. Bitte ein scharfes Foto des QR-Codes hochladen.',
      );
    }

    const code = decoded.trim().toUpperCase();
    const deputy = await db.one(
      `SELECT id, first_name AS firstName, last_name AS lastName, email, barcode_code AS barcodeCode
       FROM users
       WHERE UPPER(barcode_code) = ? AND deleted_at IS NULL
       LIMIT 1`,
      [code],
    );
    if (!deputy) {
      throw new HttpError(404, 'not_found', 'Zu diesem Barcode wurde kein Benutzer gefunden.');
    }

    const result = await linkDeputy(req.user.id, deputy, eventId);
    sendData(res.status(result.created ? 201 : 200), result.deputy);
  } finally {
    await fs.unlink(file.path).catch(() => {});
  }
}));

/** Stellvertreter-Verknüpfung entfernen. */
router.delete('/:id', requireAuth, asyncHandler(async (req, res) => {
  const id = requireUuid(req.params.id, 'id');
  const link = await db.one('SELECT id FROM user_deputies WHERE id = ? AND user_id = ?', [id, req.user.id]);
  if (!link) throw new HttpError(404, 'not_found', 'Stellvertreter nicht gefunden.');
  await db.query('DELETE FROM user_deputies WHERE id = ?', [id]);
  res.status(204).end();
}));

/** Termin-Anmeldung eines Vertretenen stornieren. */
router.delete('/represented/:userId/events/:eventId', requireAuth, asyncHandler(async (req, res) => {
  const representedUserId = parseUserId(req.params.userId);
  const eventId = requireUuid(req.params.eventId, 'eventId');
  const represented = await requireDeputyLink(req, representedUserId, { eventId });

  const person = await db.one(
    'SELECT id FROM persons WHERE email = ? AND deleted_at IS NULL LIMIT 1',
    [represented.email],
  );
  if (!person) {
    res.status(204).end();
    return;
  }

  await db.query(
    `UPDATE registrations
     SET status = 'abgemeldet', cancelled_at = NOW()
     WHERE person_id = ? AND event_id = ?
       AND status IN ('angemeldet', 'bestaetigt', 'warteliste')`,
    [person.id, eventId],
  );
  res.status(204).end();
}));

/** Kurs-Buchung eines Vertretenen stornieren (nur dauerhafte Stellvertretung). */
router.delete('/represented/:userId/courses/:courseId', requireAuth, asyncHandler(async (req, res) => {
  const representedUserId = parseUserId(req.params.userId);
  const courseId = requireUuid(req.params.courseId, 'courseId');
  await requireDeputyLink(req, representedUserId, { permanentOnly: true });

  await db.query(
    'DELETE FROM course_bookings WHERE user_id = ? AND course_id = ?',
    [representedUserId, courseId],
  );
  await syncCourseStatus(courseId);
  res.status(204).end();
}));

module.exports = router;

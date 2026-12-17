'use strict';

const express = require('express');
const cors = require('cors');
const config = require('./config');
const db = require('./db');
const { HttpError } = require('./http');

const app = express();

app.disable('x-powered-by');
app.use(cors({ origin: config.corsOrigin }));
app.use(express.json({ limit: '1mb' }));

// API-Antworten nicht cachen – verhindert veraltete CORS-/Datenantworten.
app.use((_req, res, next) => {
  res.set('Cache-Control', 'no-store');
  next();
});

// Request-Log (kompakt, ohne sensible Daten)
app.use((req, res, next) => {
  const started = Date.now();
  res.on('finish', () => {
    // eslint-disable-next-line no-console
    console.log(`${req.method} ${req.originalUrl} -> ${res.statusCode} (${Date.now() - started}ms)`);
  });
  next();
});

app.get('/', (_req, res) => {
  res.json({
    name: 'Bildungsprogramm API',
    version: require('../package.json').version,
    endpoints: [
      'GET /api/health',
      'GET /api/stats',
      'GET /api/courses',
      'GET /api/courses/:id',
      'GET /api/course-categories',
      'GET /api/course-categories/check?name=...',
      'POST /api/course-categories',
      'PATCH /api/course-categories/:id',
      'GET /api/events',
      'GET /api/events/:id',
      'POST /api/events/:id/thumbnail',
      'DELETE /api/events/:id/thumbnail',
      'POST /api/events/:id/documents',
      'PATCH /api/events/:id/documents/:documentId',
      'DELETE /api/events/:id/documents/:documentId',
      'GET /api/events/:id/documents/:documentId/preview',
      'GET /api/geocode?q=...',
      'GET /api/persons',
      'GET /api/persons/:id',
      'GET /api/registrations',
      'POST /api/registrations',
      'PATCH /api/registrations/:id',
      'DELETE /api/registrations/:id',
      'GET /api/event-bookings/:eventId',
      'POST /api/event-bookings/:eventId',
      'DELETE /api/event-bookings/:eventId',
      'GET /api/feedback',
      'POST /api/feedback',
      'GET /api/tree',
      'GET /api/tree/:id',
      'GET /api/tree/:id/descendants',
      'PATCH /api/tree/:id/understood',
      'GET /api/challenge',
      'POST /api/challenge/answer',
      'GET /api/groups',
      'POST /api/groups',
      'GET /api/groups/:id',
      'PATCH /api/groups/:id',
      'DELETE /api/groups/:id',
      'POST /api/groups/:id/members',
      'DELETE /api/groups/:id/members/:userId',
      'GET /api/school-years',
      'GET /api/school-years/subjects',
      'POST /api/school-years',
      'GET /api/school-years/:id',
      'PATCH /api/school-years/:id',
      'DELETE /api/school-years/:id',
      'GET /api/school-years/:id/items',
      'POST /api/school-years/:id/items',
      'GET /api/school-years/:id/items/:itemId',
      'PATCH /api/school-years/:id/items/:itemId',
      'DELETE /api/school-years/:id/items/:itemId',
      'POST /api/school-years/:id/items/:itemId/file',
      'DELETE /api/school-years/:id/items/:itemId/file',
      'GET /api/school-years/:id/items/:itemId/preview',
      'GET /api/school-years/:id/items/:itemId/quiz',
      'POST /api/school-years/:id/items/:itemId/quiz/attempt',
      'PATCH /api/events/:id/topic',
      'PATCH /api/events/:id/understood',
      'PATCH /api/erklaervideo/:id/topic',
      'PATCH /api/erklaervideo/:id/understood',
      'GET /api/videos',
      'GET /api/videos/:id',
      'POST /api/erklaervideo',
      'GET /api/erklaervideo',
      'GET /api/erklaervideo/:id',
      'GET /api/scheduler/:id',
      'GET /api/materials/:id',
      'GET /api/notes',
      'GET /api/mime',
      'GET /api/config',
      'POST /api/auth/register',
      'POST /api/auth/login',
      'GET /api/auth/me',
      'PATCH /api/auth/profile',
      'POST /api/auth/avatar',
      'DELETE /api/auth/avatar',
      'POST /api/auth/geolocation',
      'POST /api/auth/logout',
      'GET /api/barcode/:code',
      'GET /api/deputies',
      'PATCH /api/deputies/settings',
      'POST /api/deputies/scan',
      'POST /api/deputies/code',
      'DELETE /api/deputies/:id',
      'DELETE /api/deputies/represented/:userId/events/:eventId',
      'DELETE /api/deputies/represented/:userId/courses/:courseId',
    ],
  });
});

// Statische Medien (Lernclips, Erklär-Videos) – über /api/media erreichbar.
app.use('/api/media', express.static(config.mediaDir, {
  maxAge: '1h',
}));

app.use('/api/courses', require('./routes/courses'));
app.use('/api/course-categories', require('./routes/course_categories'));
app.use('/api/events', require('./routes/event_media'));
app.use('/api/events', require('./routes/events'));
app.use('/api/geocode', require('./routes/geocode'));
app.use('/api/persons', require('./routes/persons'));
app.use('/api/registrations', require('./routes/registrations'));
app.use('/api/event-bookings', require('./routes/event_bookings'));
app.use('/api/bookings', require('./routes/bookings'));
app.use('/api/feedback', require('./routes/feedback'));
app.use('/api/tree', require('./routes/tree'));
app.use('/api/challenge', require('./routes/challenge'));
app.use('/api/groups', require('./routes/groups'));
app.use('/api/school-years', require('./routes/school_years'));
app.use('/api/videos', require('./routes/videos'));
app.use('/api/materials', require('./routes/materials'));
app.use('/api/notes', require('./routes/notes'));
app.use('/api/erklaervideo', require('./routes/erklaervideo'));
app.use('/api/scheduler', require('./routes/erklaervideo').schedulerRouter);
app.use('/api/auth', require('./routes/users'));
app.use('/api/barcode', require('./routes/barcodes'));
app.use('/api/deputies', require('./routes/deputies'));
app.use('/api/youtube-channels', require('./routes/youtube_channels'));
app.use('/api', require('./routes/meta'));

// 404
app.use((req, res) => {
  res.status(404).json({
    error: { code: 'not_found', message: `Route ${req.method} ${req.originalUrl} existiert nicht.` },
  });
});

// Zentraler Fehler-Handler
// eslint-disable-next-line no-unused-vars
app.use((err, _req, res, _next) => {
  if (err instanceof HttpError) {
    return res.status(err.status).json({
      error: { code: err.code, message: err.message, details: err.details },
    });
  }

  if (err && err.code === 'ER_DUP_ENTRY') {
    return res.status(409).json({
      error: { code: 'conflict', message: 'Der Datensatz existiert bereits.' },
    });
  }

  if (err && (err.code === 'ER_NO_REFERENCED_ROW_2' || err.code === 'ER_ROW_IS_REFERENCED_2')) {
    return res.status(400).json({
      error: { code: 'reference_error', message: 'Referenzierter Datensatz existiert nicht oder wird noch verwendet.' },
    });
  }

  // eslint-disable-next-line no-console
  console.error('Unbehandelter Fehler:', err);
  return res.status(500).json({
    error: { code: 'internal_error', message: 'Interner Serverfehler.' },
  });
});

const server = app.listen(config.port, () => {
  // eslint-disable-next-line no-console
  console.log(`Bildungsprogramm API läuft auf Port ${config.port} (${config.nodeEnv})`);
});

async function shutdown(signal) {
  // eslint-disable-next-line no-console
  console.log(`${signal} empfangen – API wird beendet.`);
  server.close(async () => {
    await db.close().catch(() => {});
    process.exit(0);
  });
}

process.on('SIGTERM', () => shutdown('SIGTERM'));
process.on('SIGINT', () => shutdown('SIGINT'));

module.exports = app;

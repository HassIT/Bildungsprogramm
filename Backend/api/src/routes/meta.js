'use strict';

const express = require('express');
const db = require('../db');
const { asyncHandler, sendData } = require('../http');
const pkg = require('../../package.json');

const router = express.Router();

router.get('/health', asyncHandler(async (_req, res) => {
  let database = 'up';
  try {
    await db.ping();
  } catch {
    database = 'down';
  }

  res.status(database === 'up' ? 200 : 503).json({
    data: {
      status: database === 'up' ? 'ok' : 'degraded',
      service: pkg.name,
      version: pkg.version,
      database,
      uptimeSeconds: Math.round(process.uptime()),
      timestamp: new Date().toISOString(),
    },
  });
}));

router.get('/stats', asyncHandler(async (_req, res) => {
  const [courses, events, persons, tree, videos, notes, registrations, feedback] = await Promise.all([
    db.one('SELECT COUNT(*) AS count FROM courses WHERE deleted_at IS NULL'),
    db.one('SELECT COUNT(*) AS count FROM events WHERE deleted_at IS NULL AND start_time >= NOW()'),
    db.one('SELECT COUNT(*) AS count FROM persons WHERE deleted_at IS NULL'),
    db.one('SELECT COUNT(*) AS count FROM jushua_tree'),
    db.one('SELECT COUNT(*) AS count FROM youtube_videos'),
    db.one('SELECT COUNT(*) AS count FROM community_notes'),
    db.one('SELECT COUNT(*) AS count FROM registrations'),
    db.one('SELECT COUNT(*) AS count, ROUND(AVG(rating), 2) AS averageRating FROM feedbacks'),
  ]);

  sendData(res, {
    courses: Number(courses.count),
    upcomingEvents: Number(events.count),
    persons: Number(persons.count),
    treeNodes: Number(tree.count),
    videos: Number(videos.count),
    notes: Number(notes.count),
    registrations: Number(registrations.count),
    feedback: {
      count: Number(feedback.count),
      averageRating: feedback.averageRating === null ? null : Number(feedback.averageRating),
    },
  });
}));

router.get('/mime', asyncHandler(async (_req, res) => {
  const rows = await db.query(
    `SELECT id, mime_type AS mimeType, dateiendung, medienkategorie, beschreibung
     FROM mime_references ORDER BY id ASC`,
  );
  sendData(res, rows, { total: rows.length });
}));

router.get('/config', asyncHandler(async (_req, res) => {
  const rows = await db.query('SELECT key_name, value, description FROM system_config ORDER BY key_name ASC');
  sendData(res, Object.fromEntries(rows.map((row) => [row.key_name, row.value])));
}));

module.exports = router;

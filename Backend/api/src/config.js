'use strict';

const path = require('path');

/**
 * Zentrale Konfiguration der API.
 * Alle Werte lassen sich über Umgebungsvariablen überschreiben.
 */
const config = {
  port: Number(process.env.API_PORT || 4000),
  nodeEnv: process.env.NODE_ENV || 'development',
  corsOrigin: process.env.CORS_ORIGIN || '*',
  // Gemeinsames Medienverzeichnis (Uploads + fertige Erklär-Videos).
  mediaDir: process.env.MEDIA_DIR || path.join(__dirname, '..', 'media'),
  // Wie oft der Worker nach neuen Aufträgen sucht.
  workerPollMs: Number(process.env.WORKER_POLL_MS || 3000),
  // Optionale Obergrenze für gerenderte Erklär-Videos (Sekunden).
  erklaervideoMaxSekunden: Number(process.env.ERKLAERVIDEO_MAX_SEKUNDEN || 120),
  db: {
    host: process.env.DB_HOST || 'db',
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER || 'bp_user',
    password: process.env.DB_PASSWORD || 'bp_secret_2026',
    database: process.env.DB_NAME || 'bildungsprogramm',
    connectionLimit: Number(process.env.DB_POOL_SIZE || 10),
  },
};

module.exports = config;

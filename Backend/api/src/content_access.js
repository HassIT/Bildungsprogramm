'use strict';

const db = require('./db');

const CONTENT_TYPES = Object.freeze(['event', 'erklaervideo']);

function assertType(contentType) {
  if (!CONTENT_TYPES.includes(contentType)) {
    throw new Error(`Unbekannter Inhaltstyp: ${contentType}`);
  }
}

/** Zählt einen Zugriff auf ein Event oder Erklärvideo für den Benutzer. */
async function trackContentAccess(userId, contentType, contentId) {
  assertType(contentType);
  if (!userId) return null;
  await db.query(
    `INSERT INTO user_content_access (user_id, content_type, content_id, view_count)
     VALUES (?, ?, ?, 1)
     ON DUPLICATE KEY UPDATE view_count = view_count + 1, last_accessed_at = NOW()`,
    [userId, contentType, String(contentId)],
  );
  return getContentAccess(userId, contentType, contentId);
}

/** Liefert Zugriffszahl und "kapiert"-Status eines Inhalts. */
async function getContentAccess(userId, contentType, contentId) {
  assertType(contentType);
  if (!userId) return { viewCount: 0, understood: false };
  const row = await db.one(
    `SELECT view_count AS viewCount, understood
     FROM user_content_access
     WHERE user_id = ? AND content_type = ? AND content_id = ?`,
    [userId, contentType, String(contentId)],
  );
  return {
    viewCount: Number(row?.viewCount) || 0,
    understood: Boolean(Number(row?.understood)),
  };
}

/** Markiert ein Event/Erklärvideo als "kapiert" oder entfernt die Markierung. */
async function setContentUnderstood(userId, contentType, contentId, understood) {
  assertType(contentType);
  await db.query(
    `INSERT INTO user_content_access
       (user_id, content_type, content_id, view_count, understood, understood_at)
     VALUES (?, ?, ?, 1, ?, ${understood ? 'NOW()' : 'NULL'})
     ON DUPLICATE KEY UPDATE
       understood = VALUES(understood),
       understood_at = ${understood ? 'COALESCE(understood_at, NOW())' : 'NULL'}`,
    [userId, contentType, String(contentId), understood ? 1 : 0],
  );
  return getContentAccess(userId, contentType, contentId);
}

module.exports = {
  CONTENT_TYPES,
  trackContentAccess,
  getContentAccess,
  setContentUnderstood,
};

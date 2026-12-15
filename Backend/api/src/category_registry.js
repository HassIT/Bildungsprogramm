'use strict';

const db = require('./db');

/** Vereinheitlicht einen Kategorienamen (getrimmt, mehrfache Leerzeichen weg). */
function normalizeCategoryName(value) {
  return String(value || '').trim().replace(/\s+/g, ' ');
}

/** Sucht eine Kategorie (Groß-/Kleinschreibung egal). */
async function findCategory(name) {
  const clean = normalizeCategoryName(name);
  if (!clean) return null;
  return db.one(
    `SELECT id, name, status, created_at AS createdAt,
            updated_at AS updatedAt, reviewed_at AS reviewedAt
     FROM course_categories
     WHERE name = ?
     LIMIT 1`,
    [clean],
  );
}

/**
 * Stellt sicher, dass eine Kategorie existiert.
 * Unbekannte Kategorien werden mit Status "in_pruefung" angelegt.
 */
async function ensureCategory(name) {
  const clean = normalizeCategoryName(name) || 'allgemein';
  const existing = await findCategory(clean);
  if (existing) return existing;

  try {
    await db.query(
      `INSERT INTO course_categories (name, status)
       VALUES (?, 'in_pruefung')`,
      [clean.slice(0, 100)],
    );
  } catch (error) {
    // Parallel angelegt → vorhandenen Eintrag verwenden.
    if (error && error.code !== 'ER_DUP_ENTRY') throw error;
  }
  return findCategory(clean);
}

module.exports = { normalizeCategoryName, findCategory, ensureCategory };

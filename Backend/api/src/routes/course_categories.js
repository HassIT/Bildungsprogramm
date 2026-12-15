'use strict';

const express = require('express');
const db = require('../db');
const { requireAdmin } = require('../auth');
const { HttpError, asyncHandler, requireString, sendData } = require('../http');
const {
  normalizeCategoryName,
  findCategory,
  ensureCategory,
} = require('../category_registry');

const router = express.Router();

const CATEGORY_STATUS = ['geprueft', 'in_pruefung', 'abgelehnt'];

const baseSelect = `
  SELECT
    c.id, c.name, c.status,
    c.created_at AS createdAt, c.updated_at AS updatedAt,
    c.reviewed_at AS reviewedAt,
    (SELECT COUNT(*) FROM courses k
      WHERE k.deleted_at IS NULL AND k.category = c.name) AS courseCount
  FROM course_categories c
`;

async function loadCategory(id) {
  return db.one(`${baseSelect} WHERE c.id = ?`, [id]);
}

/** Alle Kategorien inkl. Prüfstatus. */
router.get('/', asyncHandler(async (_req, res) => {
  const rows = await db.query(
    `${baseSelect}
     ORDER BY FIELD(c.status, 'in_pruefung', 'geprueft', 'abgelehnt'), c.name ASC`,
  );
  sendData(res, rows, { total: rows.length });
}));

/** Sofortige Prüfung, ob eine Kategorie bereits existiert. */
router.get('/check', asyncHandler(async (req, res) => {
  const name = normalizeCategoryName(req.query.name);
  if (!name) {
    throw new HttpError(400, 'validation_error', 'Kategoriename ist erforderlich.');
  }
  if (name.length > 100) {
    throw new HttpError(400, 'validation_error', 'Kategoriename darf maximal 100 Zeichen lang sein.');
  }
  const existing = await findCategory(name);
  sendData(res, {
    name,
    exists: Boolean(existing),
    status: existing ? existing.status : null,
    category: existing
      ? {
          id: existing.id,
          name: existing.name,
          status: existing.status,
        }
      : null,
  });
}));

/** Neue Kategorie anlegen – landet standardmäßig in der Prüfung. */
router.post('/', requireAdmin, asyncHandler(async (req, res) => {
  const name = normalizeCategoryName(requireString(req.body.name, 'name', { max: 100 }));
  const existing = await findCategory(name);
  if (existing) {
    sendData(res, existing);
    return;
  }
  const created = await ensureCategory(name);
  sendData(res.status(201), created);
}));

/** Prüfstatus einer Kategorie ändern (nur Admin). */
router.patch('/:id', requireAdmin, asyncHandler(async (req, res) => {
  const category = await loadCategory(req.params.id);
  if (!category) throw new HttpError(404, 'not_found', 'Kategorie nicht gefunden.');

  const status = String(req.body.status || '').trim();
  if (!CATEGORY_STATUS.includes(status)) {
    throw new HttpError(
      400,
      'validation_error',
      `Status muss einer von: ${CATEGORY_STATUS.join(', ')} sein.`,
    );
  }
  const reviewed = status === 'in_pruefung' ? null : new Date();
  await db.query(
    `UPDATE course_categories
     SET status = ?, reviewed_at = ?
     WHERE id = ?`,
    [status, reviewed, category.id],
  );
  sendData(res, await loadCategory(category.id));
}));

module.exports = router;

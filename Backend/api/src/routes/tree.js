'use strict';

const express = require('express');
const db = require('../db');
const { resolveUser, requireAuth } = require('../auth');
const { HttpError, asyncHandler, buildWhere, intParam, sendData } = require('../http');

const router = express.Router();

const baseSelect = `
  SELECT
    t.id, t.parent_id AS parentId, t.detailgrad, t.status, t.sprache,
    (SELECT GROUP_CONCAT(s.sprache ORDER BY s.sprache)
       FROM joshua_tree_sprachen s
      WHERE s.tree_id = t.id) AS sprachen,
    t.titel, t.beschreibung, t.schwierigkeit,
    t.lernzeit_min AS lernzeitMin,
    t.voraussetzung_id AS voraussetzungId,
    t.mime_id AS mimeId,
    t.created_at AS createdAt, t.updated_at AS updatedAt,
    (SELECT COUNT(*) FROM joshua_tree c WHERE c.parent_id = t.id) AS childCount,
    (SELECT COUNT(*) FROM youtube_videos v WHERE v.tree_id = t.id) AS videoCount,
    (SELECT COUNT(*) FROM community_notes n WHERE n.tree_id = t.id) AS noteCount
  FROM joshua_tree t
`;

function parseTreeId(value) {
  const id = intParam(value, NaN, { min: 1, max: 2_000_000_000 });
  if (!Number.isFinite(id)) {
    throw new HttpError(400, 'validation_error', 'id muss eine positive Ganzzahl sein.');
  }
  return id;
}

async function loadVideos(treeId) {
  return db.query(
    `SELECT id, tree_id AS treeId, video_id AS videoId, titel, beschreibung,
            kanal, dauer, thumbnail_url AS thumbnailUrl, url, sprache, sprachen,
            schwierigkeit, aufrufe, veroeffentlicht
     FROM youtube_videos
     WHERE tree_id = ?
     ORDER BY veroeffentlicht DESC, titel ASC`,
    [treeId],
  );
}

async function loadNotes(treeId) {
  return db.query(
    `SELECT note_id AS noteId, tree_id AS treeId, autor,
            erstellt_am AS erstelltAm, kategorie,
            notiz_text AS notizText, verifiziert
     FROM community_notes
     WHERE tree_id = ?
     ORDER BY erstellt_am DESC`,
    [treeId],
  );
}

router.get('/', asyncHandler(async (req, res) => {
  const filters = [];
  const flat = req.query.flat === 'true';

  if (!flat) {
    if (req.query.parentId === undefined || req.query.parentId === 'root') {
      filters.push({ sql: 't.parent_id IS NULL', value: true });
    } else if (req.query.parentId === 'all') {
      filters.push({ sql: '1 = 1', value: true });
    } else {
      filters.push({ sql: 't.parent_id = ?', value: parseTreeId(req.query.parentId) });
    }
  } else {
    filters.push({ sql: '1 = 1', value: true });
  }

  if (req.query.status) filters.push({ sql: 't.status = ?', value: req.query.status });
  if (req.query.sprache !== undefined && String(req.query.sprache).trim() !== '') {
    const sprache = String(req.query.sprache).trim().toLowerCase();
    if (!/^[a-z]{2}(?:-[a-z]{2})?$/.test(sprache) || sprache.length > 10) {
      throw new HttpError(400, 'validation_error', 'sprache muss ein gültiger Sprachcode sein (z. B. de, en, es, pl, fr).');
    }
    filters.push({
      sql: `(EXISTS (
               SELECT 1 FROM joshua_tree_sprachen s
               WHERE s.tree_id = t.id AND s.sprache = ?
             )
             OR (NOT EXISTS (
               SELECT 1 FROM joshua_tree_sprachen s2 WHERE s2.tree_id = t.id
             ) AND t.sprache = ?))`,
      value: [sprache, sprache],
    });
  }
  if (req.query.detailgrad !== undefined) {
    filters.push({
      sql: 't.detailgrad = ?',
      value: intParam(req.query.detailgrad, 0, { min: 0, max: 3 }),
    });
  }
  if (req.query.q) {
    filters.push({
      sql: '(t.titel LIKE ? OR t.beschreibung LIKE ?)',
      value: [`%${req.query.q}%`, `%${req.query.q}%`],
    });
  }

  const where = buildWhere(filters);
  const rows = await db.query(
    `${baseSelect} ${where.sql} ORDER BY t.detailgrad ASC, t.titel ASC`,
    where.params,
  );
  sendData(res, rows, { total: rows.length });
}));

router.get('/:id', asyncHandler(async (req, res) => {
  const id = parseTreeId(req.params.id);
  const node = await db.one(`${baseSelect} WHERE t.id = ?`, [id]);
  if (!node) throw new HttpError(404, 'not_found', 'Wissensknoten nicht gefunden.');

  // Angemeldete Benutzer: Zugriff zählen und "kapiert"-Status mitliefern.
  const user = await resolveUser(req);
  let access = null;
  if (user) {
    await db.query(
      `INSERT INTO user_tree_access (user_id, tree_id, view_count)
       VALUES (?, ?, 1)
       ON DUPLICATE KEY UPDATE view_count = view_count + 1, last_accessed_at = NOW()`,
      [user.id, id],
    );
    access = await db.one(
      `SELECT view_count AS viewCount, understood
       FROM user_tree_access WHERE user_id = ? AND tree_id = ?`,
      [user.id, id],
    );
  }

  const [children, videos, notes, ancestors, mime] = await Promise.all([
    db.query(`${baseSelect} WHERE t.parent_id = ? ORDER BY t.detailgrad ASC, t.titel ASC`, [id]),
    loadVideos(id),
    loadNotes(id),
    db.query(
      `WITH RECURSIVE ancestors AS (
         SELECT id, parent_id, titel, detailgrad FROM joshua_tree WHERE id = ?
         UNION ALL
         SELECT p.id, p.parent_id, p.titel, p.detailgrad
         FROM joshua_tree p
         JOIN ancestors a ON p.id = a.parent_id
       )
       SELECT a.id, a.titel, a.detailgrad,
              (SELECT GROUP_CONCAT(s.sprache ORDER BY s.sprache)
                 FROM joshua_tree_sprachen s
                WHERE s.tree_id = a.id) AS sprachen
       FROM ancestors a ORDER BY a.detailgrad ASC, a.id ASC`,
      [node.parentId || id],
    ),
    node.mimeId
      ? db.one(
        `SELECT id, mime_type AS mimeType, dateiendung, medienkategorie, beschreibung
         FROM mime_references WHERE id = ?`,
        [node.mimeId],
      )
      : Promise.resolve(null),
  ]);

  sendData(res, {
    ...node,
    understood: Boolean(Number(access?.understood)),
    viewCount: Number(access?.viewCount) || 0,
    mime,
    children,
    videos,
    notes,
    ancestors,
  });
}));

/** Wissensknoten als "kapiert" abhaken oder Markierung entfernen. */
router.patch('/:id/understood', requireAuth, asyncHandler(async (req, res) => {
  const id = parseTreeId(req.params.id);
  if (typeof req.body?.understood !== 'boolean') {
    throw new HttpError(400, 'validation_error', 'understood muss true oder false sein.');
  }
  const node = await db.one('SELECT id FROM joshua_tree WHERE id = ?', [id]);
  if (!node) throw new HttpError(404, 'not_found', 'Wissensknoten nicht gefunden.');

  const understood = req.body.understood;
  await db.query(
    `INSERT INTO user_tree_access (user_id, tree_id, view_count, understood, understood_at)
     VALUES (?, ?, 1, ?, ${understood ? 'NOW()' : 'NULL'})
     ON DUPLICATE KEY UPDATE understood = VALUES(understood),
       understood_at = ${understood ? 'COALESCE(understood_at, NOW())' : 'NULL'}`,
    [req.user.id, id, understood ? 1 : 0],
  );
  const row = await db.one(
    `SELECT view_count AS viewCount, understood
     FROM user_tree_access WHERE user_id = ? AND tree_id = ?`,
    [req.user.id, id],
  );
  sendData(res, {
    treeId: id,
    understood: Boolean(Number(row?.understood)),
    viewCount: Number(row?.viewCount) || 0,
  });
}));

router.get('/:id/descendants', asyncHandler(async (req, res) => {
  const id = parseTreeId(req.params.id);
  const node = await db.one('SELECT id FROM joshua_tree WHERE id = ?', [id]);
  if (!node) throw new HttpError(404, 'not_found', 'Wissensknoten nicht gefunden.');

  const rows = await db.query(
    `WITH RECURSIVE subtree AS (
       SELECT id, parent_id, detailgrad, status, titel, beschreibung
       FROM joshua_tree WHERE id = ?
       UNION ALL
       SELECT c.id, c.parent_id, c.detailgrad, c.status, c.titel, c.beschreibung
       FROM joshua_tree c
       JOIN subtree s ON c.parent_id = s.id
     )
     SELECT id, parent_id AS parentId, detailgrad, status, titel, beschreibung
     FROM subtree
     ORDER BY detailgrad ASC, id ASC`,
    [id],
  );

  sendData(res, rows, { total: rows.length });
}));

module.exports = router;

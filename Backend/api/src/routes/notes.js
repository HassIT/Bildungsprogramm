'use strict';

const express = require('express');
const db = require('../db');
const { asyncHandler, buildWhere, intParam, pagination, sendData } = require('../http');

const router = express.Router();

const baseSelect = `
  SELECT
    n.note_id AS noteId, n.tree_id AS treeId, n.autor,
    n.erstellt_am AS erstelltAm, n.kategorie,
    n.notiz_text AS notizText, n.verifiziert,
    t.titel AS treeTitel
  FROM community_notes n
  JOIN jushua_tree t ON t.id = n.tree_id
`;

router.get('/', asyncHandler(async (req, res) => {
  const { limit, offset } = pagination(req, { defaultLimit: 50, maxLimit: 200 });
  const filters = [
    { sql: '1 = 1', value: true },
    {
      sql: 'n.tree_id = ?',
      value: req.query.treeId !== undefined
        ? intParam(req.query.treeId, 0, { min: 1 })
        : undefined,
    },
    { sql: 'n.kategorie = ?', value: req.query.kategorie },
  ];
  if (req.query.verifiziert !== undefined) {
    filters.push({
      sql: 'n.verifiziert = ?',
      value: req.query.verifiziert === 'true' ? 1 : 0,
    });
  }

  const where = buildWhere(filters);
  const [rows, countRow] = await Promise.all([
    db.query(
      `${baseSelect} ${where.sql} ORDER BY n.erstellt_am DESC LIMIT ? OFFSET ?`,
      [...where.params, limit, offset],
    ),
    db.one(`SELECT COUNT(*) AS total FROM community_notes n ${where.sql}`, where.params),
  ]);

  sendData(res, rows, { total: Number(countRow.total), limit, offset });
}));

module.exports = router;

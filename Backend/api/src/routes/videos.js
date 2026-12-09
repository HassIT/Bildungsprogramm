'use strict';

const express = require('express');
const db = require('../db');
const { asyncHandler, buildWhere, intParam, pagination, sendData } = require('../http');

const router = express.Router();

const baseSelect = `
  SELECT
    id, tree_id AS treeId, video_id AS videoId, titel, beschreibung,
    kanal, dauer, thumbnail_url AS thumbnailUrl, url, sprache, schwierigkeit
  FROM youtube_videos
`;

router.get('/', asyncHandler(async (req, res) => {
  const { limit, offset } = pagination(req, { defaultLimit: 50, maxLimit: 200 });
  const where = buildWhere([
    { sql: '1 = 1', value: true },
    {
      sql: 'tree_id = ?',
      value: req.query.treeId !== undefined
        ? intParam(req.query.treeId, 0, { min: 1 })
        : undefined,
    },
    { sql: 'sprache = ?', value: req.query.sprache },
    { sql: 'kanal = ?', value: req.query.kanal },
    {
      sql: '(titel LIKE ? OR beschreibung LIKE ?)',
      value: req.query.q
        ? [`%${req.query.q}%`, `%${req.query.q}%`]
        : undefined,
    },
  ]);

  const [rows, countRow] = await Promise.all([
    db.query(
      `${baseSelect} ${where.sql} ORDER BY titel ASC LIMIT ? OFFSET ?`,
      [...where.params, limit, offset],
    ),
    db.one(`SELECT COUNT(*) AS total FROM youtube_videos ${where.sql}`, where.params),
  ]);

  sendData(res, rows, { total: Number(countRow.total), limit, offset });
}));

module.exports = router;

'use strict';

const express = require('express');
const db = require('../db');
const { asyncHandler, buildWhere, intParam, pagination, sendData, HttpError } = require('../http');

const router = express.Router();

const baseSelect = `
  SELECT
    id, tree_id AS treeId, video_id AS videoId, titel, beschreibung,
    kanal, dauer, thumbnail_url AS thumbnailUrl, url, sprache, sprachen, schwierigkeit,
    aufrufe, veroeffentlicht
  FROM youtube_videos
`;

// Detailansicht inklusive Transkript (wird erst beim Öffnen geladen).
router.get('/:id', asyncHandler(async (req, res) => {
  const video = await db.one(
    `SELECT
       v.id, v.tree_id AS treeId, v.video_id AS videoId, v.titel, v.beschreibung,
       v.transkript, v.kanal, v.dauer, v.thumbnail_url AS thumbnailUrl,
       v.url, v.sprache, v.sprachen, v.schwierigkeit, v.aufrufe, v.veroeffentlicht,
       t.titel AS treeTitel
     FROM youtube_videos v
     JOIN joshua_tree t ON t.id = v.tree_id
     WHERE v.id = ?`,
    [req.params.id],
  );

  if (!video) {
    throw new HttpError(404, 'not_found', 'Video nicht gefunden.');
  }

  sendData(res, video);
}));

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
    {
      sql: '(sprache = ? OR FIND_IN_SET(?, sprachen) > 0)',
      value: req.query.sprache
        ? [req.query.sprache, req.query.sprache]
        : undefined,
    },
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

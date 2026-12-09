'use strict';

const express = require('express');
const db = require('../db');
const { HttpError, asyncHandler, sendData } = require('../http');

const router = express.Router();

// Detailansicht eines Materials inklusive standardisiertem Inhalt.
router.get('/:id', asyncHandler(async (req, res) => {
  const material = await db.one(
    `SELECT
       m.id, m.course_id AS courseId, c.name AS courseName,
       m.title, m.description, m.content,
       m.material_type AS materialType,
       m.file_size_bytes AS fileSizeBytes,
       m.download_count AS downloadCount,
       m.created_at AS createdAt, m.updated_at AS updatedAt
     FROM learning_materials m
     JOIN courses c ON c.id = m.course_id
     WHERE m.id = ? AND m.deleted_at IS NULL`,
    [req.params.id],
  );

  if (!material) {
    throw new HttpError(404, 'not_found', 'Material nicht gefunden.');
  }

  sendData(res, material);
}));

module.exports = router;

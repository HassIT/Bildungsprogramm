'use strict';

const express = require('express');
const db = require('../db');
const { requireAuth } = require('../auth');
const { HttpError, asyncHandler, intParam, sendData } = require('../http');
const {
  computeKnowledge,
  buildQuestions,
  verifyToken,
  evaluateAnswer,
} = require('../challenge');

const router = express.Router();

async function loadAccesses(userId) {
  return db.query(
    `SELECT a.tree_id AS treeId, a.view_count AS viewCount, a.understood,
            t.titel, t.beschreibung, t.schwierigkeit
     FROM user_tree_access a
     JOIN jushua_tree t ON t.id = a.tree_id
     WHERE a.user_id = ?
     ORDER BY a.last_accessed_at DESC`,
    [userId],
  );
}

/** Wissenstand und daraus erzeugte Multiple-Choice-Fragen. */
router.get('/', requireAuth, asyncHandler(async (req, res) => {
  const count = req.query.count === undefined
    ? 5
    : intParam(req.query.count, 5, { min: 1, max: 10 });

  const [accesses, allNodes] = await Promise.all([
    loadAccesses(req.user.id),
    db.query('SELECT id, titel, beschreibung, schwierigkeit FROM jushua_tree'),
  ]);

  const knowledge = computeKnowledge(accesses);
  const questions = buildQuestions({ accessed: accesses, allNodes, knowledge, count });
  sendData(res, { knowledge, questions });
}));

/** Antwort serverseitig gegen das signierte Quiz-Token prüfen. */
router.post('/answer', requireAuth, asyncHandler(async (req, res) => {
  const token = req.body?.token ?? req.body?.id;
  const optionId = req.body?.optionId;
  if (typeof token !== 'string' || !token.trim()) {
    throw new HttpError(400, 'validation_error', 'Quiz-Token fehlt.');
  }
  if (typeof optionId !== 'string' || !optionId.trim()) {
    throw new HttpError(400, 'validation_error', 'Bitte eine Antwort auswählen.');
  }

  const trimmedToken = token.trim();
  const payload = verifyToken(trimmedToken);
  if (!payload) {
    throw new HttpError(400, 'invalid_token', 'Quiz-Token ist ungültig oder abgelaufen.');
  }

  const node = await db.one(
    'SELECT id, titel, beschreibung FROM jushua_tree WHERE id = ?',
    [payload.nid],
  );
  if (!node) {
    throw new HttpError(404, 'not_found', 'Wissensknoten nicht gefunden.');
  }

  const result = evaluateAnswer({
    token: trimmedToken,
    optionId,
    nodesById: new Map([[Number(node.id), node]]),
  });
  if (result.error) {
    throw new HttpError(400, result.error, 'Antwort konnte nicht geprüft werden.');
  }
  sendData(res, { ...result, selectedOptionId: String(optionId).trim().toUpperCase() });
}));

module.exports = router;

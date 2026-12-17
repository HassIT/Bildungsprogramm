'use strict';

const express = require('express');
const db = require('../db');
const { requireAuth } = require('../auth');
const { HttpError, asyncHandler, intParam, requireUuid, sendData } = require('../http');
const {
  computeKnowledge,
  buildQuestions,
  verifyToken,
  evaluateAnswer,
  evaluateContentAnswer,
} = require('../challenge');

const router = express.Router();

function placeholders(list) {
  return list.map(() => '?').join(', ');
}

async function loadGroupContext(groupId, userId) {
  const group = await db.one(
    `SELECT g.id, g.name, g.owner_user_id AS ownerUserId,
            (SELECT COUNT(*) FROM learning_group_members m WHERE m.group_id = g.id) AS memberCount,
            me.role AS myRole
     FROM learning_groups g
     JOIN learning_group_members me ON me.group_id = g.id AND me.user_id = ?
     WHERE g.id = ?`,
    [userId, groupId],
  );
  if (!group) throw new HttpError(404, 'not_found', 'Lerngruppe nicht gefunden oder kein Zugriff.');
  const members = await db.query(
    'SELECT user_id AS userId FROM learning_group_members WHERE group_id = ?',
    [groupId],
  );
  return {
    group: {
      id: group.id,
      name: group.name,
      ownerUserId: group.ownerUserId,
      memberCount: Number(group.memberCount),
      myRole: group.myRole,
    },
    userIds: [...new Set([userId, ...members.map((row) => Number(row.userId))])],
  };
}

async function loadTreeAccesses(userIds) {
  const marks = placeholders(userIds);
  return db.query(
    `SELECT a.tree_id AS treeId, t.titel, t.beschreibung, t.schwierigkeit,
            SUM(a.view_count) AS viewCount,
            MAX(a.understood) AS understood,
            COUNT(DISTINCT a.user_id) AS userCount
     FROM user_tree_access a
     JOIN joshua_tree t ON t.id = a.tree_id
     WHERE a.user_id IN (${marks})
     GROUP BY a.tree_id, t.titel, t.beschreibung, t.schwierigkeit
     ORDER BY MAX(a.last_accessed_at) DESC`,
    userIds,
  );
}

async function loadContentAccesses(userIds) {
  const marks = placeholders(userIds);
  return db.query(
    `SELECT ca.content_type AS contentType, ca.content_id AS contentId,
            SUM(ca.view_count) AS viewCount,
            MAX(ca.understood) AS understood,
            COUNT(DISTINCT ca.user_id) AS userCount,
            COALESCE(e.title, v.titel) AS titel,
            COALESCE(
              NULLIF(TRIM(e.description), ''),
              NULLIF(TRIM(v.sprachtext), ''),
              NULLIF(TRIM(v.prompt), '')
            ) AS beschreibung,
            COALESCE(e.tree_id, v.tree_id) AS treeId,
            t.titel AS topicTitle,
            t.schwierigkeit AS schwierigkeit
     FROM user_content_access ca
     LEFT JOIN events e
       ON ca.content_type = 'event' AND CAST(e.id AS CHAR) COLLATE utf8mb4_unicode_ci = ca.content_id AND e.deleted_at IS NULL
     LEFT JOIN erklaervideo v
       ON ca.content_type = 'erklaervideo' AND ca.content_id = CAST(v.id AS CHAR) COLLATE utf8mb4_unicode_ci
       AND v.status = 'fertig'
     LEFT JOIN joshua_tree t ON t.id = COALESCE(e.tree_id, v.tree_id)
     WHERE ca.user_id IN (${marks})
       AND (e.id IS NOT NULL OR v.id IS NOT NULL)
     GROUP BY ca.content_type, ca.content_id, e.title, v.titel, e.description,
              v.sprachtext, v.prompt, e.tree_id, v.tree_id, t.titel, t.schwierigkeit
     ORDER BY MAX(ca.last_accessed_at) DESC`,
    userIds,
  );
}

/** Wissenstand und daraus erzeugte Multiple-Choice-Fragen. */
router.get('/', requireAuth, asyncHandler(async (req, res) => {
  const count = req.query.count === undefined
    ? 5
    : intParam(req.query.count, 5, { min: 1, max: 10 });

  let userIds = [req.user.id];
  let group = null;
  if (req.query.groupId !== undefined && String(req.query.groupId).trim() !== '') {
    const groupId = requireUuid(req.query.groupId, 'groupId');
    const context = await loadGroupContext(groupId, req.user.id);
    userIds = context.userIds;
    group = context.group;
  }

  const [accesses, contentAccesses, allNodes] = await Promise.all([
    loadTreeAccesses(userIds),
    loadContentAccesses(userIds),
    db.query('SELECT id, titel, beschreibung, schwierigkeit FROM joshua_tree'),
  ]);

  const normalizedTree = accesses.map((row) => ({
    ...row,
    contentType: 'tree',
    contentId: String(row.treeId),
  }));
  const normalizedContent = contentAccesses.map((row) => ({
    ...row,
    contentType: row.contentType,
    contentId: String(row.contentId),
  }));

  const knowledge = computeKnowledge([...normalizedTree, ...normalizedContent]);
  const questions = buildQuestions({
    accessed: normalizedTree,
    content: normalizedContent,
    allNodes,
    knowledge,
    count,
  });

  sendData(res, {
    knowledge,
    questions,
    group,
    scope: {
      userIds: userIds.length,
      contentCount: normalizedContent.length,
      eventCount: normalizedContent.filter((row) => row.contentType === 'event').length,
      videoCount: normalizedContent.filter((row) => row.contentType === 'erklaervideo').length,
    },
  });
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

  const kind = payload.k || 'tree';
  let result;

  if (kind === 'event') {
    const item = await db.one(
      `SELECT id, title AS titel, COALESCE(description, '') AS beschreibung
       FROM events WHERE id = ? AND deleted_at IS NULL`,
      [payload.cid],
    );
    if (!item) throw new HttpError(404, 'not_found', 'Veranstaltung nicht gefunden.');
    result = evaluateContentAnswer({ token: trimmedToken, optionId, item });
  } else if (kind === 'erklaervideo') {
    const item = await db.one(
      `SELECT id, titel,
              COALESCE(NULLIF(TRIM(sprachtext), ''), NULLIF(TRIM(prompt), ''), '') AS beschreibung
       FROM erklaervideo WHERE id = ? AND status = 'fertig'`,
      [payload.cid],
    );
    if (!item) throw new HttpError(404, 'not_found', 'Erklärvideo nicht gefunden.');
    result = evaluateContentAnswer({ token: trimmedToken, optionId, item });
  } else {
    const node = await db.one(
      'SELECT id, titel, beschreibung FROM joshua_tree WHERE id = ?',
      [payload.nid ?? payload.id],
    );
    if (!node) {
      throw new HttpError(404, 'not_found', 'Wissensknoten nicht gefunden.');
    }
    result = evaluateAnswer({
      token: trimmedToken,
      optionId,
      nodesById: new Map([[Number(node.id), node]]),
    });
  }

  if (result.error) {
    throw new HttpError(400, result.error, 'Antwort konnte nicht geprüft werden.');
  }
  sendData(res, { ...result, selectedOptionId: String(optionId).trim().toUpperCase() });
}));

module.exports = router;

'use strict';

const crypto = require('node:crypto');

const DIFFICULTY_WEIGHTS = Object.freeze({
  basis: 1,
  fortgeschritten: 2,
  experte: 3,
});
const DEFAULT_WEIGHT = 1;
const MAX_VIEW_FACTOR = 3;
const TOKEN_TTL_MS = 24 * 60 * 60 * 1000;

const SECRET = process.env.CHALLENGE_SECRET || 'bildungsprogramm-challenge-local-secret';

/** Gewicht eines Wissensknotens nach seiner Schwierigkeit. */
function weightFor(difficulty) {
  return DIFFICULTY_WEIGHTS[difficulty] || DEFAULT_WEIGHT;
}

/** Ordnet Punktestand einem Wissenslevel zu. */
function levelForScore(score) {
  if (score <= 0) return { level: 'neu', label: 'Noch keine Kenntnisse' };
  if (score < 6) return { level: 'basis', label: 'Basiswissen' };
  if (score < 15) return { level: 'fortgeschritten', label: 'Fortgeschritten' };
  return { level: 'experte', label: 'Experte' };
}

/**
 * Berechnet den Wissenstand aus den Zugriffen je Schwierigkeit.
 * Jeder Zugriff zählt mit dem Schwierigkeitsgewicht, mehrfache Aufrufe
 * (bis 3) und als "kapiert" markierte Knoten erhöhen den Punktestand.
 */
function computeKnowledge(accessRows) {
  let score = 0;
  let understoodCount = 0;
  const byDifficulty = { basis: 0, fortgeschritten: 0, experte: 0, unbekannt: 0 };

  for (const row of accessRows || []) {
    const difficulty = row.schwierigkeit || null;
    const weight = weightFor(difficulty);
    const views = Math.max(1, Number(row.viewCount) || 1);
    const viewFactor = Math.min(views, MAX_VIEW_FACTOR);
    const understood = Boolean(Number(row.understood));
    score += weight * viewFactor + (understood ? weight : 0);
    if (understood) understoodCount += 1;
    if (difficulty && Object.prototype.hasOwnProperty.call(byDifficulty, difficulty)) {
      byDifficulty[difficulty] += 1;
    } else {
      byDifficulty.unbekannt += 1;
    }
  }

  const { level, label } = levelForScore(score);
  return {
    level,
    label,
    score,
    visitedCount: (accessRows || []).length,
    understoodCount,
    difficultyCounts: byDifficulty,
  };
}

/** Bevorzugt Knoten, die zum aktuellen Wissenslevel passen. */
function matchesLevel(difficulty, level) {
  if (level === 'basis') return !difficulty || difficulty === 'basis';
  if (level === 'fortgeschritten') {
    return difficulty === 'fortgeschritten' || difficulty === 'basis';
  }
  if (level === 'experte') {
    return difficulty === 'experte' || difficulty === 'fortgeschritten';
  }
  return true;
}

function shuffle(items, random = Math.random) {
  const list = [...items];
  for (let i = list.length - 1; i > 0; i -= 1) {
    const j = Math.floor(random() * (i + 1));
    [list[i], list[j]] = [list[j], list[i]];
  }
  return list;
}

function truncate(text, max) {
  const value = String(text || '').trim();
  if (value.length <= max) return value;
  return `${value.slice(0, max - 1).trimEnd()}…`;
}

/** Signiert eine kompakte Quiz-Nutzlast (HMAC-SHA256). */
function signToken(payload) {
  const body = Buffer.from(JSON.stringify(payload), 'utf8').toString('base64url');
  const signature = crypto.createHmac('sha256', SECRET).update(body).digest('base64url');
  return `${body}.${signature}`;
}

/** Prüft ein signiertes Quiz-Token und gibt die Nutzlast zurück. */
function verifyToken(token) {
  if (typeof token !== 'string') return null;
  const parts = token.split('.');
  if (parts.length !== 2) return null;
  const [body, signature] = parts;
  const expected = crypto.createHmac('sha256', SECRET).update(body).digest('base64url');
  const sigBuf = Buffer.from(signature);
  const expBuf = Buffer.from(expected);
  if (sigBuf.length !== expBuf.length) return null;
  if (!crypto.timingSafeEqual(sigBuf, expBuf)) return null;
  try {
    const payload = JSON.parse(Buffer.from(body, 'base64url').toString('utf8'));
    if (!payload || typeof payload !== 'object') return null;
    if (payload.exp && Date.now() > Number(payload.exp)) return null;
    return payload;
  } catch (_error) {
    return null;
  }
}

/**
 * Baut eine Multiple-Choice-Frage zu einem besuchten Wissensknoten.
 * `type` = 'title-to-description' oder 'description-to-title'.
 */
function buildQuestion(node, type, allNodes, { random = Math.random, now = Date.now } = {}) {
  const description = String(node.beschreibung || '').trim();
  const title = String(node.titel || '').trim();
  if (!title || !description) return null;

  const byTitle = type === 'description-to-title';
  const correctText = byTitle ? title : description;
  const field = byTitle ? 'titel' : 'beschreibung';
  const seen = new Set([correctText.toLowerCase()]);
  const pool = [];

  for (const other of shuffle(allNodes || [], random)) {
    if (!other || Number(other.id) === Number(node.id)) continue;
    const text = String(other[field] || '').trim();
    if (!text) continue;
    const key = text.toLowerCase();
    if (seen.has(key)) continue;
    seen.add(key);
    pool.push(text);
    if (pool.length === 3) break;
  }
  if (pool.length < 1) return null;

  const prompt = byTitle
    ? `Welcher Wissensknoten wird so beschrieben: „${truncate(description, 180)}“?`
    : `Welche Beschreibung passt zum Wissensknoten „${title}“?`;

  const optionTexts = shuffle([correctText, ...pool], random);
  const letters = ['A', 'B', 'C', 'D', 'E', 'F'];
  const correctIndex = optionTexts.indexOf(correctText);
  const options = optionTexts.map((text, index) => ({
    id: letters[index],
    text,
  }));
  const correctOptionId = letters[correctIndex];

  const nowMs = typeof now === 'function' ? now() : (Number(now) || Date.now());
  const nodeId = Number(node.id);
  const token = signToken({
    v: 2,
    k: 'tree',
    nid: nodeId,
    id: nodeId,
    q: type,
    c: correctOptionId,
    exp: nowMs + TOKEN_TTL_MS,
  });

  return {
    id: token,
    type,
    prompt,
    options,
    contentType: 'tree',
    contentId: String(nodeId),
    topicId: nodeId,
    topicTitle: node.titel,
    difficulty: node.schwierigkeit || null,
    understood: Boolean(Number(node.understood)),
  };
}

/**
 * Baut eine Multiple-Choice-Frage zu einem Event oder Erklärvideo.
 * Ablenkungen stammen bevorzugt aus Inhalten desselben Typs, sonst aus dem
 * Wissensbaum.
 */
function buildContentQuestion(item, type, treeNodes, { random = Math.random, now = Date.now } = {}) {
  const title = String(item.titel || '').trim();
  const description = String(item.beschreibung || '').trim();
  if (!title || !description) return null;

  const byTitle = type === 'description-to-title';
  const correctText = byTitle ? title : description;
  const field = byTitle ? 'titel' : 'beschreibung';
  const seen = new Set([correctText.toLowerCase()]);
  const pool = [];

  const candidates = [
    ...(item.distractors || []),
    ...(treeNodes || []),
  ];
  for (const other of shuffle(candidates, random)) {
    if (!other) continue;
    if (other.contentType === item.contentType &&
        String(other.contentId) === String(item.contentId)) continue;
    if (other.contentType === undefined && item.treeId &&
        Number(other.id) === Number(item.treeId)) continue;
    if (other.contentType === 'tree' && item.treeId &&
        Number(other.id) === Number(item.treeId)) continue;
    const text = String(other[field] || '').trim();
    if (!text) continue;
    const key = text.toLowerCase();
    if (seen.has(key)) continue;
    seen.add(key);
    pool.push(text);
    if (pool.length === 3) break;
  }
  if (pool.length < 1) return null;

  const label = item.contentType === 'event'
    ? 'Veranstaltung'
    : 'Erklärvideo';
  const prompt = byTitle
    ? `Welche ${label} wird so beschrieben: „${truncate(description, 180)}“?`
    : `Welche Beschreibung passt zur ${label} „${title}“?`;

  const optionTexts = shuffle([correctText, ...pool], random);
  const letters = ['A', 'B', 'C', 'D', 'E', 'F'];
  const correctIndex = optionTexts.indexOf(correctText);
  const options = optionTexts.map((text, index) => ({
    id: letters[index],
    text,
  }));
  const correctOptionId = letters[correctIndex];

  const nowMs = typeof now === 'function' ? now() : (Number(now) || Date.now());
  const token = signToken({
    v: 2,
    k: item.contentType,
    cid: String(item.contentId),
    tid: item.treeId ? Number(item.treeId) : null,
    q: type,
    c: correctOptionId,
    exp: nowMs + TOKEN_TTL_MS,
  });

  return {
    id: token,
    type,
    prompt,
    options,
    contentType: item.contentType,
    contentId: String(item.contentId),
    topicId: item.treeId ? Number(item.treeId) : null,
    topicTitle: item.topicTitle || null,
    difficulty: item.schwierigkeit || null,
    understood: Boolean(Number(item.understood)),
  };
}

/**
 * Erzeugt Quizfragen aus den vom Benutzer besuchten Wissensknoten sowie
 * Events und Erklärvideos. Die Auswahl bevorzugt Inhalte passend zum
 * Wissenstand; als Ablenkungen dienen andere Inhalte oder Knoten des Baums.
 */
function buildQuestions({
  accessed,
  content,
  allNodes,
  knowledge,
  count = 5,
  random = Math.random,
  now = Date.now,
} = {}) {
  const treeRows = (accessed || [])
    .filter((row) => String(row.titel || '').trim() && String(row.beschreibung || '').trim())
    .map((row) => ({
      ...row,
      contentType: 'tree',
      contentId: String(row.treeId ?? row.id),
      treeId: Number(row.treeId ?? row.id),
    }));

  const rawContent = (content || [])
    .filter((row) => String(row.titel || '').trim() && String(row.beschreibung || '').trim())
    .map((row) => ({
      ...row,
      contentType: row.contentType === 'erklaervideo' ? 'erklaervideo' : 'event',
      contentId: String(row.contentId),
    }));

  const contentRows = rawContent.map((row) => ({
    ...row,
    distractors: rawContent.filter(
      (other) => other.contentType === row.contentType && other.contentId !== row.contentId,
    ),
  }));

  const rows = [...treeRows, ...contentRows];
  if (rows.length === 0) return [];

  const targetCount = Math.max(1, Math.min(10, Number(count) || 5));
  const level = knowledge?.level || 'neu';

  const ordered = shuffle(rows, random)
    .map((row) => ({
      row,
      priority: [
        matchesLevel(row.schwierigkeit, level) ? 0 : 1,
        Number(row.understood) ? 1 : 0,
      ],
    }))
    .sort((a, b) => a.priority[0] - b.priority[0] || a.priority[1] - b.priority[1])
    .map((entry) => entry.row);

  const questions = [];
  const usedTypes = new Map();

  // Erste Runde: je Inhalt eine Frage, danach die zweite Fragerichtung.
  for (let round = 0; round < 2 && questions.length < targetCount; round += 1) {
    for (const row of ordered) {
      if (questions.length >= targetCount) break;
      const key = `${row.contentType}:${row.contentId}`;
      const alreadyTypes = usedTypes.get(key) || new Set();
      const types = round === 0
        ? ['title-to-description', 'description-to-title']
        : ['description-to-title', 'title-to-description'];
      const type = types.find((candidate) => !alreadyTypes.has(candidate));
      if (!type) continue;

      const question = row.contentType === 'tree'
        ? buildQuestion(
          { ...row, id: row.treeId ?? row.id },
          type,
          allNodes,
          { random, now },
        )
        : buildContentQuestion(row, type, allNodes, { random, now });
      if (!question) continue;
      alreadyTypes.add(type);
      usedTypes.set(key, alreadyTypes);
      questions.push(question);
    }
  }

  return questions;
}

/** Prüft eine Antwort gegen das signierte Quiz-Token (Wissensknoten). */
function evaluateAnswer({ token, optionId, nodesById }) {
  const payload = verifyToken(token);
  if (!payload) {
    return { error: 'invalid_token' };
  }
  const selected = String(optionId || '').trim().toUpperCase();
  if (!selected) {
    return { error: 'missing_option' };
  }
  const id = payload.nid ?? payload.id;
  const node = nodesById ? nodesById.get(Number(id)) : null;
  if (!node) {
    return { error: 'node_not_found' };
  }
  const correct = selected === String(payload.c).toUpperCase();
  const description = String(node.beschreibung || '').trim();
  const explanation = payload.q === 'description-to-title'
    ? `Gesucht war „${node.titel}“. ${description}`
    : `„${node.titel}“: ${description}`;
  return {
    correct,
    correctOptionId: payload.c,
    contentType: 'tree',
    contentId: String(node.id),
    nodeId: Number(node.id),
    nodeTitle: node.titel,
    explanation,
  };
}

/** Prüft eine Antwort auf eine Event-/Erklärvideo-Frage. */
function evaluateContentAnswer({ token, optionId, item }) {
  const payload = verifyToken(token);
  if (!payload) {
    return { error: 'invalid_token' };
  }
  const selected = String(optionId || '').trim().toUpperCase();
  if (!selected) {
    return { error: 'missing_option' };
  }
  if (!item) {
    return { error: 'content_not_found' };
  }
  const correct = selected === String(payload.c).toUpperCase();
  const description = String(item.beschreibung || '').trim();
  const explanation = payload.q === 'description-to-title'
    ? `Gesucht war „${item.titel}“. ${description}`
    : `„${item.titel}“: ${description}`;
  return {
    correct,
    correctOptionId: payload.c,
    contentType: payload.k,
    contentId: String(payload.cid),
    nodeId: payload.tid ? Number(payload.tid) : 0,
    nodeTitle: item.titel,
    explanation,
  };
}

module.exports = {
  DIFFICULTY_WEIGHTS,
  weightFor,
  levelForScore,
  computeKnowledge,
  matchesLevel,
  buildQuestion,
  buildContentQuestion,
  buildQuestions,
  signToken,
  verifyToken,
  evaluateAnswer,
  evaluateContentAnswer,
};

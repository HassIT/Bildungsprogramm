'use strict';

const db = require('./db');

const STOPWORDS = new Set([
  'und', 'oder', 'aber', 'der', 'die', 'das', 'den', 'dem', 'des', 'ein', 'eine', 'einen',
  'einem', 'einer', 'eines', 'mit', 'von', 'vom', 'zu', 'zum', 'zur', 'im', 'in', 'am', 'an',
  'auf', 'aus', 'fuer', 'ueber', 'unter', 'zwischen', 'ist', 'sind', 'war', 'waren', 'wird',
  'werden', 'wurde', 'wie', 'was', 'warum', 'wieso', 'welche', 'welcher', 'welches', 'beim',
  'als', 'auch', 'nicht', 'sich', 'bei', 'nach', 'vor', 'durch', 'gegen', 'ohne', 'um', 'bis',
  'seit', 'kann', 'koennen', 'konnen', 'hat', 'haben', 'ich', 'du', 'er', 'sie', 'es', 'wir',
  'ihr', 'man', 'mehr', 'sehr', 'diese', 'dieser', 'dieses', 'diesem', 'diesen', 'dass', 'dann',
  'nur', 'schon', 'noch', 'alle', 'allen', 'aller', 'allem', 'andere', 'anderen', 'the', 'and',
  'for', 'with', 'from', 'that', 'this', 'are', 'was', 'were', 'has', 'have', 'how', 'why',
  'what', 'which', 'who', 'will', 'can', 'into', 'about', 'your', 'you', 'our', 'its', 'not',
  'erklaert', 'erklaeren', 'erklaerung', 'erklart', 'erklaren', 'erklarung', 'einfach',
  'einfache', 'grundlagen', 'grundlage', 'einfuehrung', 'einfuhrung', 'video', 'videos',
  'beispiel', 'beispiele', 'thema', 'themen', 'teil', 'folge', 'kurs', 'termin', 'veranstaltung',
  'workshop', 'seminar', 'lernen', 'wissen',
]);

let cache = { at: 0, nodes: [] };
const CACHE_TTL_MS = 30 * 1000;

function normalize(value) {
  return String(value || '')
    .toLowerCase()
    .replace(/ä/g, 'ae')
    .replace(/ö/g, 'oe')
    .replace(/ü/g, 'ue')
    .replace(/ß/g, 'ss');
}

/** Zerlegt Text in normalisierte, bedeutungstragende Wortstämme. */
function tokenize(value) {
  const tokens = normalize(value)
    .split(/[^a-z0-9]+/)
    .map((token) => token.trim())
    .filter((token) => token.length >= 3 && !STOPWORDS.has(token))
    .map((token) => (token.length > 6 ? token.slice(0, 6) : token));
  return [...new Set(tokens)];
}

function tokensOverlap(a, b) {
  if (!a || !b) return false;
  if (a === b) return true;
  const shorter = a.length <= b.length ? a : b;
  const longer = a.length <= b.length ? b : a;
  return shorter.length >= 4 && longer.startsWith(shorter);
}

function countMatches(queryTokens, targetTokens) {
  let count = 0;
  for (const q of queryTokens) {
    if (targetTokens.some((t) => tokensOverlap(q, t))) count += 1;
  }
  return count;
}

async function loadNodes(force = false) {
  const now = Date.now();
  if (!force && cache.nodes.length && now - cache.at < CACHE_TTL_MS) return cache.nodes;
  const nodes = await db.query(
    `SELECT id, parent_id AS parentId, titel, beschreibung, schwierigkeit,
            COALESCE(detailgrad, 0) AS detailgrad
     FROM joshua_tree`,
  );
  cache = { at: now, nodes };
  return nodes;
}

function clearCache() {
  cache = { at: 0, nodes: [] };
}

/** Bewertet, wie gut ein Text zu einem Wissensknoten passt. */
function scoreNode(node, queryTokens) {
  const titleTokens = tokenize(node.titel);
  const descTokens = tokenize(node.beschreibung);
  if (titleTokens.length === 0 && descTokens.length === 0) return 0;

  const titleOverlap = countMatches(queryTokens, titleTokens);
  const descOverlap = countMatches(queryTokens, descTokens);
  const titleCoverage = titleTokens.length
    ? titleOverlap / titleTokens.length
    : 0;

  return titleOverlap * 4 + descOverlap + titleCoverage * 3 + Number(node.detailgrad || 0) * 0.05;
}

/**
 * Ermittelt automatisch per Textabgleich den passendsten Wissensknoten.
 * Liefert `{ treeId, score }` oder null, wenn die Übereinstimmung zu schwach ist.
 */
async function matchTopic({ title, description, extra, nodes } = {}) {
  const text = [title, description, extra].filter((part) => part && String(part).trim()).join(' ');
  const queryTokens = tokenize(text);
  if (queryTokens.length === 0) return null;

  const pool = nodes || await loadNodes();
  let best = null;
  for (const node of pool) {
    const score = scoreNode(node, queryTokens);
    if (!best || score > best.score) best = { node, score };
  }
  if (!best || best.score < 4) return null;

  // Mindestens ein Titel-Treffer oder zwei Treffer in der Beschreibung.
  const titleTokens = tokenize(best.node.titel);
  const descTokens = tokenize(best.node.beschreibung);
  const titleHits = countMatches(queryTokens, titleTokens);
  const descHits = countMatches(queryTokens, descTokens);
  if (titleHits < 1 && descHits < 2) return null;

  return { treeId: Number(best.node.id), score: Number(best.score.toFixed(2)) };
}

/**
 * Prüft, ob der Benutzer die Themenzuordnung eines Events/Erklärvideos
 * manuell ändern darf: Admin, Erfasser oder dessen Stellvertreter.
 */
async function canEditTopic(user, { createdBy, eventId = null } = {}) {
  if (!user) return false;
  if (user.role === 'admin') return true;
  if (!createdBy) return false;
  if (Number(createdBy) === Number(user.id)) return true;

  const params = [Number(createdBy), Number(user.id)];
  let eventFilter = 'AND d.event_id IS NULL';
  if (eventId) {
    eventFilter = 'AND (d.event_id IS NULL OR d.event_id = ?)';
    params.push(eventId);
  }
  const link = await db.one(
    `SELECT d.id
     FROM user_deputies d
     JOIN users u ON u.id = d.user_id
     WHERE d.user_id = ? AND d.deputy_user_id = ?
       AND u.deputies_enabled = 1
       ${eventFilter}
     LIMIT 1`,
    params,
  );
  return Boolean(link);
}

module.exports = {
  tokenize,
  scoreNode,
  matchTopic,
  canEditTopic,
  loadNodes,
  clearCache,
};

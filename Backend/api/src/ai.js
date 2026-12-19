'use strict';

/**
 * Anbindung an eine lokale KI (Qwen über llama.cpp/OpenAI-kompatible API).
 *
 * Die URL ist per Umgebungsvariable konfigurierbar und darf sowohl auf einen
 * llama.cpp-Server ( …/v1 ) als auch auf Ollama ( http://host:11434 ) zeigen.
 * Alle Aufrufe sind optional: Ist die KI nicht erreichbar, liefern die
 * Funktionen `null` zurück und die Aufrufer nutzen ihre regelbasierten
 * Fallbacks. Es werden keine externen KI-Dienste kontaktiert.
 */

const DEFAULT_BASE_URL = 'http://10.10.10.20:11434/v1';
const DEFAULT_MODEL = 'Qwen2.5-7B-Instruct-abliterated';

function baseUrl() {
  const raw = process.env.AI_BASE_URL || process.env.OLLAMA_URL || DEFAULT_BASE_URL;
  const trimmed = raw.trim().replace(/\/+$/, '');
  return trimmed.endsWith('/v1') ? trimmed : `${trimmed}/v1`;
}

function model() {
  return process.env.AI_MODEL || process.env.ERKLAERVIDEO_AI_MODEL || DEFAULT_MODEL;
}

function timeoutMs() {
  const value = Number(process.env.AI_TIMEOUT_MS);
  return Number.isFinite(value) && value > 0 ? value : 120000;
}

function isConfigured() {
  return process.env.AI_ENABLED !== '0' && baseUrl().length > 0;
}

function headers() {
  const result = { 'Content-Type': 'application/json' };
  if (process.env.AI_API_KEY) {
    result.Authorization = `Bearer ${process.env.AI_API_KEY}`;
  }
  return result;
}

/**
 * Sendet einen Chat-Aufruf an die OpenAI-kompatible API.
 * @returns {Promise<string|null>} Antworttext oder null bei Fehlern.
 */
async function chat(messages, { maxTokens = 1024, temperature = 0.2 } = {}) {
  if (!isConfigured()) return null;

  try {
    const response = await fetch(`${baseUrl()}/chat/completions`, {
      method: 'POST',
      headers: headers(),
      body: JSON.stringify({
        model: model(),
        messages,
        temperature,
        max_tokens: maxTokens,
        stream: false,
      }),
      signal: AbortSignal.timeout(timeoutMs()),
    });
    if (!response.ok) {
      console.error(`[ai] HTTP ${response.status} von ${baseUrl()}`);
      return null;
    }
    const data = await response.json();
    const content = data?.choices?.[0]?.message?.content;
    return typeof content === 'string' && content.trim() ? content.trim() : null;
  } catch (error) {
    console.error(`[ai] Anfrage fehlgeschlagen: ${error?.message || error}`);
    return null;
  }
}

/** Kurzer Text-Aufruf (z. B. für die TTS-Anreicherung). */
async function generateText(prompt, options = {}) {
  return chat([{ role: 'user', content: prompt }], options);
}

/** Extrahiert das erste JSON-Objekt/-Array aus einer Modellantwort. */
function extractJson(text) {
  if (!text) return null;
  let value = String(text).trim();
  value = value.replace(/^```(?:json)?\s*/i, '').replace(/```\s*$/i, '').trim();

  const firstArray = value.indexOf('[');
  const firstObject = value.indexOf('{');
  let start = -1;
  if (firstArray >= 0 && (firstObject < 0 || firstArray < firstObject)) start = firstArray;
  else if (firstObject >= 0) start = firstObject;
  if (start < 0) return null;

  const open = value[start];
  const close = open === '[' ? ']' : '}';
  let depth = 0;
  let inString = false;
  let escaped = false;

  for (let i = start; i < value.length; i++) {
    const char = value[i];
    if (inString) {
      if (escaped) escaped = false;
      else if (char === '\\') escaped = true;
      else if (char === '"') inString = false;
      continue;
    }
    if (char === '"') inString = true;
    else if (char === open) depth++;
    else if (char === close) {
      depth--;
      if (depth === 0) {
        try {
          return JSON.parse(value.slice(start, i + 1));
        } catch (_) {
          return null;
        }
      }
    }
  }
  return null;
}

function toConfidence(value) {
  const number = Number(value);
  if (!Number.isFinite(number)) return 0;
  return Math.max(0, Math.min(1, number));
}

/**
 * Validiert und normalisiert die Zuordnungen des Modells.
 * @returns {Map<number, object>} Zuordnung nach Video-Nummer (1-basiert).
 */
function parseAssignments(raw, nodeIds) {
  const list = Array.isArray(raw)
    ? raw
    : Array.isArray(raw?.videos)
      ? raw.videos
      : [];
  const result = new Map();

  for (const entry of list) {
    if (!entry || typeof entry !== 'object') continue;
    const nr = Number(entry.nr ?? entry.index ?? entry.video);
    if (!Number.isFinite(nr) || nr < 1) continue;

    const rawTreeId = entry.treeId ?? entry.tree_id ?? entry.knoten;
    let treeId = Number(rawTreeId);
    if (!Number.isFinite(treeId) || !nodeIds.has(treeId)) treeId = null;

    const confidence = toConfidence(
      entry.konfidenz ?? entry.confidence ?? entry.sicherheit,
    );

    const proposal = entry.neuesThema ?? entry.neues_thema ?? entry.newTopic;
    let newTopic = null;
    if (proposal && typeof proposal === 'object') {
      const parentId = Number(proposal.elternId ?? proposal.parentId ?? proposal.parent_id);
      const titel = String(proposal.titel ?? proposal.title ?? '').trim().slice(0, 255);
      if (Number.isFinite(parentId) && nodeIds.has(parentId) && titel) {
        newTopic = { parentId, titel };
      }
    }

    result.set(nr, {
      treeId,
      confidence,
      fach: String(entry.fach ?? entry.subject ?? '').trim().slice(0, 255) || null,
      begruendung: String(entry.begruendung ?? entry.reason ?? '').trim().slice(0, 2000) || null,
      newTopic,
    });
  }

  return result;
}

function buildClassifyPrompt(videos, nodes, channelName) {
  const nodeLines = nodes.slice(0, 200).map((node) => {
    const parent = node.parentTitel ? ` | Elternknoten: ${node.parentTitel}` : ' | Wurzelknoten';
    return `- ${node.id} | ${node.titel}${parent}`;
  });

  const videoLines = videos.map((video, index) => {
    const description = (video.beschreibung || '').replace(/\s+/g, ' ').slice(0, 600);
    return JSON.stringify({
      nr: index + 1,
      titel: video.titel,
      beschreibung: description,
      dauer: video.dauer || null,
    });
  });

  return [
    'Du bist Redakteur eines deutschsprachigen Bildungs-Wissensbaums.',
    `Ordne die folgenden Videos des Kanals "${channelName || 'YouTube'}" dem passendsten Wissensknoten zu.`,
    '',
    'Vorhandene Wissensknoten (ID | Titel | Kontext):',
    ...nodeLines,
    '',
    'Videos:',
    ...videoLines,
    '',
    'Regeln:',
    '- Verwende ausschließlich IDs aus der Liste oben. Erfinde keine IDs.',
    '- Passt kein Knoten gut, setze "treeId": null und schlage ein neues Unterthema vor.',
    '- "konfidenz" ist eine Zahl zwischen 0 und 1.',
    '- Videos können in Deutsch, Englisch, Spanisch, Polnisch oder Französisch sein; ordne sie inhaltlich unabhängig von der Sprache zu.',
    '- Antworte ausschließlich mit einem JSON-Array, ohne Erklärtext davor oder danach.',
    '',
    'Format:',
    '[{"nr":1,"treeId":62,"konfidenz":0.9,"fach":"Physik","begruendung":"kurz","neuesThema":null}]',
    'Neues Thema: {"nr":2,"treeId":null,"konfidenz":0.8,"fach":"Astronomie",' +
      '"begruendung":"kurz","neuesThema":{"elternId":60,"titel":"Schwarze Löcher"}}',
  ].join('\n');
}

/**
 * Lässt die KI eine Gruppe von Videos einordnen.
 * @returns {Promise<Map<number, object>|null>} Map nach Video-Nummer oder null.
 */
async function classifyBatch(videos, nodes, { channelName } = {}) {
  if (!isConfigured() || !videos.length || !nodes.length) return null;

  const messages = [
    {
      role: 'system',
      content: 'Du antwortest ausschließlich mit gültigem JSON. Keine Markdown-Blöcke.',
    },
    { role: 'user', content: buildClassifyPrompt(videos, nodes, channelName) },
  ];

  const answer = await chat(messages, { maxTokens: 2200, temperature: 0.15 });
  if (!answer) return null;

  const parsed = extractJson(answer);
  if (!parsed) {
    console.error('[ai] Antwort konnte nicht als JSON gelesen werden.');
    return null;
  }

  const nodeIds = new Set(nodes.map((node) => Number(node.id)));
  return parseAssignments(parsed, nodeIds);
}

module.exports = {
  DEFAULT_BASE_URL,
  DEFAULT_MODEL,
  baseUrl,
  model,
  isConfigured,
  chat,
  generateText,
  extractJson,
  parseAssignments,
  classifyBatch,
};

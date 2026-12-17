'use strict';

/**
 * Import- und Analyse-Lauf für YouTube-Kanäle.
 *
 * 1. Kanal auflösen (Handle/URL → Channel-ID, Name, Beschreibung, Banner).
 * 2. Die neuesten Videos über Innertube laden (Standard: 100).
 * 3. Videos in `youtube_channel_videos` speichern.
 * 4. Titel/Beschreibung über die lokale KI (Qwen) dem Wissensbaum zuordnen.
 * 5. Zugeordnete Videos zusätzlich in `youtube_videos` eintragen, damit sie
 *    im Wissensbaum angezeigt werden.
 */

const db = require('./db');
const ai = require('./ai');
const youtube = require('./youtube');

const DEFAULT_LIMIT = Number(process.env.YOUTUBE_IMPORT_LIMIT || 100);
const AI_BATCH_SIZE = Math.max(1, Math.min(20, Number(process.env.AI_BATCH_SIZE || 8)));
const CONFIDENCE_THRESHOLD = Number(process.env.AI_CONFIDENCE_THRESHOLD || 0.7);
// Importierte Kanal-Inhalte gehören in den regulären Wissensbaum. Der Zweig
// "Grenzen des Wissens" bleibt seinen kuratierten Inhalten vorbehalten.
const EXCLUDED_TREE_ID = Number(process.env.YOUTUBE_EXCLUDE_TREE_ID || 60);

function log(...args) {
  // eslint-disable-next-line no-console
  console.log('[youtube-import]', ...args);
}

async function setChannel(channelId, progress, message) {
  await db.query(
    `UPDATE youtube_channels
     SET fortschritt = ?, nachricht = ?
     WHERE id = ?`,
    [Math.max(0, Math.min(100, Math.round(progress))), String(message).slice(0, 255), channelId],
  );
}

function dateOnly(value) {
  if (!value) return null;
  const text = String(value).trim();
  const match = text.match(/^(\d{4})-(\d{2})-(\d{2})/);
  if (match) return `${match[1]}-${match[2]}-${match[3]}`;
  const parsed = new Date(text);
  if (Number.isNaN(parsed.getTime())) return null;
  return parsed.toISOString().slice(0, 10);
}

/** Prüft, ob ein Knoten im ausgeschlossenen Zweig (standardmäßig #60) liegt. */
function isExcludedNode(node, nodeById) {
  let current = node;
  const seen = new Set();
  while (current) {
    if (Number(current.id) === EXCLUDED_TREE_ID) return true;
    if (current.parentId === null || current.parentId === undefined) return false;
    const parentId = Number(current.parentId);
    if (seen.has(parentId)) return false;
    seen.add(parentId);
    current = nodeById.get(parentId) || null;
  }
  return false;
}

async function loadTreeNodes() {
  const rows = await db.query(
    `SELECT t.id, t.parent_id AS parentId, t.detailgrad, t.titel,
            p.titel AS parentTitel
     FROM joshua_tree t
     LEFT JOIN joshua_tree p ON p.id = t.parent_id
     ORDER BY t.id`,
  );
  const nodeById = new Map(rows.map((node) => [Number(node.id), node]));
  return rows.filter((node) => !isExcludedNode(node, nodeById));
}

const FACHA_BEGRIFFE = [
  {
    fach: 'Physik',
    keywords: [
      'physik', 'kraft', 'energie', 'geschwindigkeit', 'beschleunigung', 'welle',
      'licht', 'schall', 'magnet', 'elektrizität', 'quanten', 'relativität',
      'teilchen', 'schwerkraft', 'gravitation', 'materie', 'antimaterie', 'spin',
      'schrödinger', 'schrodinger', 'feldgleichung', 'eigenwert', 'eigenvektor',
      'operator', 'plasma', 'fusion', 'stellarator', 'bellsche', 'verschränkung',
      'higgs', 'standardmodell', 'raumzeit', 'gravitationswelle',
    ],
  },
  {
    fach: 'Astronomie',
    keywords: [
      'astronomie', 'kosmos', 'kosmologie', 'universum', 'stern', 'galaxie',
      'planet', 'schwarzes loch', 'urknall', 'teleskop', 'sonnensystem',
      'exoplanet', 'meteorit', 'supernova', 'neutronenstern', 'dunkle materie',
      'dunkle energie', 'kosmische inflation', 'komet', 'orbit', 'satellit',
    ],
  },
  { fach: 'Mathematik', keywords: ['mathematik', 'algebra', 'geometrie', 'gleichung', 'funktion', 'integral', 'ableitung', 'bruch', 'vektor', 'trigonometrie', 'sinus', 'kosinus', 'tangens', 'wahrscheinlichkeit'] },
  { fach: 'Chemie', keywords: ['chemie', 'molekül', 'atom', 'reaktion', 'element', 'periodensystem', 'ion', 'bindung', 'säure', 'base', 'redox', 'mol', 'stoffmenge', 'neutralisation'] },
  { fach: 'Biologie', keywords: ['biologie', 'zelle', 'dna', 'evolution', 'organismus', 'ökosystem', 'photosynthese', 'leben', 'gehirn', 'genetik', 'protein'] },
  { fach: 'Informatik', keywords: ['informatik', 'programmierung', 'algorithmus', 'datenstruktur', 'javascript', 'python', 'html', 'css', 'api', 'datenbank', 'computer', 'software'] },
  { fach: 'Geschichte', keywords: ['geschichte', 'krieg', 'revolution', 'kaiser', 'dynastie', 'antike', 'mittelalter', 'nationalsozialismus', 'gulag', 'marshallplan', 'sowjetunion', 'zar', 'epoche'] },
  { fach: 'Klima', keywords: ['klima', 'erde', 'wetter', 'atmosphäre', 'co2', 'erderwärmung', 'ozean', 'klimawandel', 'umwelt'] },
  { fach: 'Gesellschaft', keywords: ['gesellschaft', 'politik', 'demokratie', 'sozial', 'ethik', 'ungleichheit', 'demografie', 'demografischer', 'europa', 'eu', 'staat'] },
  {
    fach: 'Wirtschaft',
    keywords: [
      'wirtschaft', 'wirtschaftspolitik', 'konjunktur', 'inflation', 'finanz',
      'finanzen', 'steuern', 'unternehmen', 'markt', 'handel', 'wachstum',
      'freihandel', 'berufsbildung', 'wealth', 'growth', 'investition',
    ],
  },
  { fach: 'Philosophie', keywords: ['philosophie', 'glaube', 'religion', 'bewusstsein', 'metaphysik', 'sloterdijk'] },
  {
    fach: 'Sprache',
    keywords: [
      'deutsch', 'spanisch', 'grammatik', 'rechtschreibung', 'literatur',
      'gedicht', 'vokabeln', 'verben', 'aufsatz', 'textanalyse', 'konnektoren',
      'literaturepochen', 'literaturepoche', 'drama', 'roman', 'sprache',
      'redactar', 'escribir', 'indirect speech', 'reported speech',
    ],
  },
  {
    fach: 'Medizin',
    keywords: [
      'medizin', 'klinik', 'patient', 'krankheit', 'therapie', 'operation',
      'arzt', 'gesundheit', 'pflege', 'diagnose', 'symptom', 'adipositas',
      'tumor', 'karzinom', 'basaliom', 'netzhaut', 'grauer star', 'grüner star',
      'chirurgie', 'aufklärungsvideo', 'krankheitsbild', 'stoffwechsel',
    ],
  },
  {
    fach: 'Ernährung',
    keywords: [
      'rezept', 'kochen', 'backen', 'zutaten', 'gericht', 'cookie', 'cheesecake',
      'hähnchen', 'brownie', 'kuchen', 'pommes', 'soße', 'nudeln', 'vegan',
      'ernährung', 'lebensmittel', 'limo', 'chicharrón', 'eissorte', 'eiscreme',
      'auflauf', 'schokolade',
    ],
  },
  {
    fach: 'Sport',
    keywords: [
      'workout', 'training', 'trainieren', 'calisthenics', 'fitness', 'muskel',
      'bodyweight', 'kettlebell', 'mobility', 'athletik', 'athletisch',
      'fettverbrennung', 'krafttraining', 'kondition', 'konditionstraining',
      'six pack', 'hiit', 'dehnen', 'sport', 'ganzkörper', 'bauchmuskel',
      'militärtraining', 'beweglichkeit',
    ],
  },
  {
    fach: 'Kinder',
    keywords: [
      'vorschule', 'kikaninchen', 'kinderbuch', 'kinderserie', 'für kinder',
      'feuerwehrmann sam', 'ab 3 jahren', 'kita', 'kindergarten', 'märchen',
      'kindergeschichte', 'grundschule',
    ],
  },
  {
    fach: 'Basteln',
    keywords: [
      'basteln', 'diy', 'selber machen', 'knete', 'beton',
      'paracord', 'kerzen', 'seife', 'stricken', 'filz', 'papier', 'malen',
      'marmorieren', 'linolschnitt', 'besticken', 'schrumpffolie', 'tonarbeiten',
      'töpfern', 'mosaik', 'bastelideen', 'bastel', 'verzieren', 'plusterpen',
      'pouring', 'acrylfarbe', 'weihnachtsgeschenk', 'muttertagsgeschenk',
    ],
  },
  {
    fach: 'Holz',
    keywords: [
      'holz', 'holzbau', 'holzbausatz', 'holzwerk', 'holzwerkprojekt',
      'holzprojekt', 'holzzuschnitt', 'sägen', 'bohren', 'schnitzen',
      'drechseln', 'schreinern', 'tischlern', 'werkprojekt', 'werkzeug',
    ],
  },
  {
    fach: 'Metall',
    keywords: ['metall', 'schweißen', 'schmieden', 'gießen', 'feilen', 'stahl', 'schleifen'],
  },
];

/** Zerlegt Text in kleingeschriebene Wörter (inkl. Umlaute/ß). */
function tokenize(text) {
  return String(text || '')
    .toLowerCase()
    .split(/[^a-zäöüß0-9]+/)
    .filter(Boolean);
}

function escapeRegExp(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

/**
 * Wortgrenzen-basiertes Keyword-Matching, damit kurze Begriffe wie "ion"
 * nicht in beliebigen Wörtern (z. B. "nutrition") treffen. Deutsche
 * Komposita wie "Quantenphysik" oder "Klimawandel" werden über Wortanfang
 * bzw. -ende erkannt.
 */
function matchesKeyword(tokens, text, keyword) {
  const kw = String(keyword || '').toLowerCase();
  if (!kw) return false;
  if (kw.includes(' ')) {
    const pattern = new RegExp(`(^|[^a-zäöüß0-9])${escapeRegExp(kw)}([^a-zäöüß0-9]|$)`);
    return pattern.test(text);
  }
  return tokens.some((token) => {
    if (token === kw || token.startsWith(kw)) return true;
    return kw.length >= 5 && token.endsWith(kw);
  });
}

function fachFor(text) {
  const value = String(text || '').toLowerCase();
  const tokens = tokenize(value);
  let best = null;
  let bestScore = 0;
  for (const entry of FACHA_BEGRIFFE) {
    let score = 0;
    for (const keyword of entry.keywords) {
      if (matchesKeyword(tokens, value, keyword)) score += keyword.length > 6 ? 2 : 1;
    }
    if (score > bestScore) {
      bestScore = score;
      best = entry.fach;
    }
  }
  return bestScore > 0 ? best : null;
}

/** Titel stärker gewichten als die oft langen Beschreibungen. */
function fachForVideo(video) {
  return fachFor(video.titel) || fachFor(`${video.titel || ''} ${video.beschreibung || ''}`);
}

function normalizeTitle(value) {
  return String(value || '').toLowerCase().replace(/[^a-zäöüß0-9]+/g, ' ').trim();
}

/** Zuordnung bekannter Themenkanäle (Kanalname → Fach). */
const KANAL_FACHA = [
  { fach: 'Sport', pattern: /califit|fitness|sport/i },
  { fach: 'Ernährung', pattern: /leckerschmecker|kochen|rezept/i },
  { fach: 'Medizin', pattern: /uniklinik|medizin|klinik/i },
  { fach: 'Kinder', pattern: /kikaninchen|kinder/i },
  { fach: 'Basteln', pattern: /aduis|bastel|diy/i },
  { fach: 'Holz', pattern: /werkkiste|holz/i },
  { fach: 'Wirtschaft', pattern: /wirtschaft/i },
  { fach: 'Gesellschaft', pattern: /guérot|gueurot|panoptikum/i },
  { fach: 'Sprache', pattern: /spanisch|deutsch/i },
  { fach: 'Chemie', pattern: /chemie/i },
  { fach: 'Mathematik', pattern: /mathe/i },
  { fach: 'Geschichte', pattern: /geschichte/i },
];

// Mögliche Knoten-Titel je Fach (Reihenfolge = Priorität).
const FACH_TITLES = {
  Physik: ['Physik', 'Kernphysik', 'Optik'],
  Astronomie: ['Astronomie'],
  Mathematik: ['Mathematik'],
  Chemie: ['Chemie'],
  Biologie: ['Biologie', 'Leben & Evolution'],
  Informatik: ['Informatik'],
  Geschichte: ['Geschichte', 'Gesellschaft & Politik'],
  Klima: ['Klima & Erde', 'Klima'],
  Gesellschaft: ['Gesellschaft & Politik', 'Gesellschaft'],
  Wirtschaft: ['Wirtschaft', 'Gesellschaft & Politik'],
  Philosophie: ['Philosophie & Ethik', 'Philosophie', 'Ethik'],
  Sprache: ['Sprache & Literatur'],
  Medizin: ['Medizin & Gesundheit'],
  Ernährung: ['Ernährung & Kochen'],
  Sport: ['Sport & Fitness'],
  Kinder: ['Kinder & Vorschule'],
  Basteln: ['Basteln & DIY'],
  Holz: ['Holzverarbeitung'],
  Metall: ['Metallbearbeitung'],
};

// Neue Unterthemen, falls ein Fach im Wissensbaum noch fehlt.
const NEW_TOPICS = {
  Biologie: { parentTitel: 'Wissenschaft', titel: 'Leben & Evolution' },
  Klima: { parentTitel: 'Wissenschaft', titel: 'Klima & Erde' },
  Gesellschaft: { parentTitel: 'Wissenschaft', titel: 'Gesellschaft & Politik' },
  Philosophie: { parentTitel: 'Wissenschaft', titel: 'Philosophie & Ethik' },
  Mathematik: { parentTitel: 'Wissenschaft', titel: 'Mathematik' },
  Geschichte: { parentTitel: 'Wissenschaft', titel: 'Geschichte' },
  Sprache: { parentTitel: 'Wissenschaft', titel: 'Sprache & Literatur' },
  Medizin: { parentTitel: 'Wissenschaft', titel: 'Medizin & Gesundheit' },
  Ernährung: { parentTitel: 'Wissenschaft', titel: 'Ernährung & Kochen' },
  Sport: { parentTitel: 'Wissenschaft', titel: 'Sport & Fitness' },
  Kinder: { parentTitel: 'Wissenschaft', titel: 'Kinder & Vorschule' },
  Wirtschaft: { parentTitel: 'Gesellschaft & Politik', titel: 'Wirtschaft' },
  Basteln: { parentTitel: 'Handwerk', titel: 'Basteln & DIY' },
  Holz: { parentTitel: 'Handwerk', titel: 'Holzverarbeitung' },
  Metall: { parentTitel: 'Handwerk', titel: 'Metallbearbeitung' },
};

// Empfohlenes Mindestalter in Jahren je Fach/Themenknoten.
const MINDESTALTER_NACH_FACH = {
  Kinder: 3,
  'Kinder & Vorschule': 3,
  Basteln: 8,
  'Basteln & DIY': 8,
  Holz: 10,
  Holzverarbeitung: 10,
  Metall: 10,
  Metallbearbeitung: 10,
  Ernährung: 12,
  'Ernährung & Kochen': 12,
  Geschichte: 12,
  Sport: 14,
  'Sport & Fitness': 14,
  Medizin: 14,
  'Medizin & Gesundheit': 14,
  Wirtschaft: 14,
  Gesellschaft: 14,
  'Gesellschaft & Politik': 14,
  Philosophie: 14,
  'Philosophie & Ethik': 14,
};
const DEFAULT_MINDESTALTER = 10;

function empfohlenesMindestalterFor(fach) {
  if (!fach) return DEFAULT_MINDESTALTER;
  return MINDESTALTER_NACH_FACH[fach] ?? DEFAULT_MINDESTALTER;
}

function fachForChannel(channelName) {
  const value = String(channelName || '');
  if (!value) return null;
  const match = KANAL_FACHA.find((entry) => entry.pattern.test(value));
  return match ? match.fach : null;
}

/**
 * Regelbasierter Fallback, wenn die KI nicht erreichbar ist.
 * Liefert nur bei einem klaren Treffer eine Konfidenz über der Schwelle.
 */
function ruleAssignment(video, nodes, options = {}) {
  const combined = `${video.titel || ''} ${video.beschreibung || ''}`.toLowerCase();
  const channelFach = fachForChannel(options.channelName || video.kanal);
  const fach = channelFach || fachForVideo(video);

  let node = null;
  for (const title of FACH_TITLES[fach] || (fach ? [fach] : [])) {
    node = nodes.find((entry) => normalizeTitle(entry.titel) === normalizeTitle(title));
    if (node) break;
  }

  if (!node && fach) {
    node = nodes.find((entry) => normalizeTitle(entry.titel).includes(normalizeTitle(fach)));
  }

  const nodeTitle = node ? normalizeTitle(node.titel) : null;
  const directHit = nodeTitle
    ? nodeTitle.split(' ').filter((part) => part.length > 3).some((part) => combined.includes(part))
    : false;

  let newTopic = null;
  if (!node && fach && NEW_TOPICS[fach]) {
    const spec = NEW_TOPICS[fach];
    const parent = nodes.find(
      (entry) => normalizeTitle(entry.titel) === normalizeTitle(spec.parentTitel),
    );
    if (parent) {
      newTopic = { parentId: Number(parent.id), titel: spec.titel };
    }
  }

  return {
    treeId: node ? Number(node.id) : null,
    confidence: node ? (directHit ? 0.8 : 0.72) : newTopic ? 0.7 : 0,
    fach,
    begruendung: node
      ? `Regelbasiert: Fach ${fach || 'unbekannt'} passt zu "${node.titel}".`
      : newTopic
        ? `Regelbasiert: neues Unterthema "${newTopic.titel}" für ${fach}.`
        : 'Regelbasiert kein eindeutiger Knoten gefunden.',
    newTopic,
  };
}

async function upsertChannelVideo(channelId, channelName, video) {
  await db.query(
    `INSERT INTO youtube_channel_videos
       (video_id, titel, beschreibung, kanal, dauer, thumbnail_url, url,
        veroeffentlicht, aufrufe, kanal_id)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE
       titel = VALUES(titel),
       beschreibung = VALUES(beschreibung),
       kanal = VALUES(kanal),
       dauer = VALUES(dauer),
       thumbnail_url = VALUES(thumbnail_url),
       url = VALUES(url),
       veroeffentlicht = VALUES(veroeffentlicht),
       aufrufe = VALUES(aufrufe)`,
    [
      video.videoId,
      String(video.titel || 'Ohne Titel').slice(0, 500),
      video.beschreibung || null,
      String(channelName || video.kanal || 'YouTube').slice(0, 100),
      video.dauer || null,
      video.thumbnail_url || null,
      video.url,
      video.veroeffentlicht ? `${video.veroeffentlicht} 00:00:00` : null,
      video.aufrufe ?? null,
      channelId,
    ],
  );
}

async function upsertTreeVideo(video, treeId, channelName, mindestalter = null) {
  await db.query(
    `INSERT INTO youtube_videos
       (tree_id, video_id, titel, beschreibung, kanal, dauer, aufrufe,
        veroeffentlicht, thumbnail_url, url, sprache, empfohlenes_mindestalter)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'de', ?)
     ON DUPLICATE KEY UPDATE
       tree_id = VALUES(tree_id),
       titel = VALUES(titel),
       beschreibung = VALUES(beschreibung),
       kanal = VALUES(kanal),
       dauer = VALUES(dauer),
       aufrufe = VALUES(aufrufe),
       veroeffentlicht = VALUES(veroeffentlicht),
       thumbnail_url = VALUES(thumbnail_url),
       url = VALUES(url),
       empfohlenes_mindestalter = VALUES(empfohlenes_mindestalter)`,
    [
      treeId,
      video.video_id,
      String(video.titel || 'Ohne Titel').slice(0, 500),
      video.beschreibung || null,
      String(channelName || video.kanal || 'YouTube').slice(0, 100),
      video.dauer || null,
      video.aufrufe ?? null,
      dateOnly(video.veroeffentlicht),
      video.thumbnail_url || `https://i.ytimg.com/vi/${video.video_id}/hqdefault.jpg`,
      video.url || `https://www.youtube.com/watch?v=${video.video_id}`,
      mindestalter,
    ],
  );
}

async function ensureNode(parentId, titel, nodes, cache) {
  const key = `${parentId}:${normalizeTitle(titel)}`;
  if (cache.has(key)) return cache.get(key);

  const existing = await db.one(
    'SELECT id FROM joshua_tree WHERE parent_id = ? AND titel = ? LIMIT 1',
    [parentId, titel],
  );
  if (existing) {
    cache.set(key, existing.id);
    return existing.id;
  }

  const parent = nodes.find((node) => Number(node.id) === Number(parentId));
  const detailgrad = parent ? Number(parent.detailgrad || 0) + 1 : 1;
  // joshua_tree nutzt ganzzahlige IDs ohne AUTO_INCREMENT.
  const next = await db.one('SELECT COALESCE(MAX(id), 0) + 1 AS id FROM joshua_tree');
  const id = Number(next.id);
  await db.query(
    `INSERT INTO joshua_tree
       (id, parent_id, detailgrad, status, titel, beschreibung)
     VALUES (?, ?, ?, 'angelegt', ?, ?)`,
    [id, parentId, detailgrad, titel.slice(0, 255), 'Automatisch aus einem YouTube-Import angelegt.'],
  );
  cache.set(key, id);
  nodes.push({ id, parentId: Number(parentId), parentTitel: parent?.titel || null, detailgrad, titel });
  log(`Neuer Wissensknoten #${id} "${titel}" unter #${parentId}.`);
  return id;
}

async function applyAssignment(video, assignment, nodes, nodeCache, channelName) {
  const confidence = Number(assignment?.confidence || 0);
  const treeId = assignment?.treeId ? Number(assignment.treeId) : null;
  const fach = assignment?.fach || null;
  const reason = assignment?.begruendung || null;

  let finalTreeId = null;
  let status = 'review';

  if (assignment && confidence >= CONFIDENCE_THRESHOLD) {
    if (treeId && nodes.some((node) => Number(node.id) === treeId)) {
      finalTreeId = treeId;
      status = 'assigned';
    } else if (assignment.newTopic?.parentId && assignment.newTopic?.titel) {
      finalTreeId = await ensureNode(
        assignment.newTopic.parentId,
        assignment.newTopic.titel,
        nodes,
        nodeCache,
      );
      status = 'assigned';
    }
  }

  const finalNode = finalTreeId
    ? nodes.find((node) => Number(node.id) === Number(finalTreeId))
    : null;
  const mindestalter = empfohlenesMindestalterFor(fach || finalNode?.titel || null);

  await db.query(
    `UPDATE youtube_channel_videos
     SET analyse_status = ?, assigned_tree_id = ?, vorgeschlagener_tree_id = ?,
         zugeordnetes_fach = ?, konfidenz = ?, analyse_notiz = ?,
         ahtext = ?, assigned_at = ?, empfohlenes_mindestalter = ?
     WHERE id = ?`,
    [
      status,
      finalTreeId,
      treeId,
      fach,
      confidence.toFixed(2),
      reason,
      (video.beschreibung || video.titel || '').slice(0, 500),
      status === 'assigned' ? new Date() : null,
      mindestalter,
      video.id,
    ],
  );

  if (status === 'assigned') {
    await upsertTreeVideo(video, finalTreeId, channelName, mindestalter);
  } else {
    // Nicht mehr zugeordnete Videos aus dem Wissensbaum-Videobestand entfernen.
    await db.query(
      'DELETE FROM youtube_videos WHERE video_id = ? AND kanal = ?',
      [video.video_id, String(channelName || video.kanal || 'YouTube').slice(0, 100)],
    );
  }

  return { status, treeId: finalTreeId, mindestalter };
}

async function analyzeChannel(channelId, channelName, onProgress) {
  const videos = await db.query(
    `SELECT * FROM youtube_channel_videos
     WHERE kanal_id = ? AND assigned_tree_id IS NULL
       AND analyse_status IN ('pending', 'review', 'skipped')
     ORDER BY veroeffentlicht DESC`,
    [channelId],
  );

  if (!videos.length) return { assigned: 0, review: 0 };

  const nodes = await loadTreeNodes();
  const nodeCache = new Map();
  const aiAvailable = ai.isConfigured();
  let assigned = 0;
  let review = 0;

  for (let start = 0; start < videos.length; start += AI_BATCH_SIZE) {
    const batch = videos.slice(start, start + AI_BATCH_SIZE);
    let results = null;

    if (aiAvailable) {
      results = await ai.classifyBatch(
        batch.map((video) => ({
          titel: video.titel,
          beschreibung: video.beschreibung,
          dauer: video.dauer,
        })),
        nodes,
        { channelName },
      );
    }

    for (let index = 0; index < batch.length; index++) {
      const video = batch[index];
      let assignment = results?.get(index + 1) || null;

      if (!assignment) {
        assignment = ruleAssignment(video, nodes, { channelName });
      }

      const outcome = await applyAssignment(video, assignment, nodes, nodeCache, channelName);
      if (outcome.status === 'assigned') assigned++;
      else review++;
    }

    const done = Math.min(videos.length, start + batch.length);
    const progress = 40 + Math.round((done / videos.length) * 50);
    await setChannel(
      channelId,
      progress,
      `Analyse: ${done}/${videos.length} Videos (${assigned} zugeordnet, ${review} zur Prüfung)`,
    );
    if (onProgress) {
      await onProgress(progress, `Analyse: ${done}/${videos.length} Videos`);
    }
  }

  return { assigned, review };
}

/**
 * Führt den kompletten Kanal-Import aus.
 * @param {number} channelId
 * @param {{limit?: number, onProgress?: Function}} options
 */
async function runImport(channelId, { limit = DEFAULT_LIMIT, onProgress } = {}) {
  const channel = await db.one('SELECT * FROM youtube_channels WHERE id = ?', [channelId]);
  if (!channel) throw new Error(`Kanal #${channelId} nicht gefunden.`);

  try {
    await db.query(
      "UPDATE youtube_channels SET status = 'importing', fortschritt = 3, nachricht = 'Kanaldaten werden geladen', fehler = NULL, finished_at = NULL WHERE id = ?",
      [channelId],
    );
    if (onProgress) await onProgress(3, 'Kanaldaten werden geladen');

    const meta = await youtube.resolveChannel(channel.kanal_id || channel.kanal_url);
    const kanalId = meta.kanalId || channel.kanal_id;
    if (!kanalId) throw new Error('Konnte die YouTube-Channel-ID nicht ermitteln.');

    const kanalName = meta.kanalName || channel.kanal_name || 'YouTube-Kanal';
    await db.query(
      `UPDATE youtube_channels
       SET kanal_id = ?, kanal_name = ?, kanal_beschreibung = ?, kanal_banner = ?,
           status = 'importing', fortschritt = 10,
           nachricht = 'Videos werden geladen'
       WHERE id = ?`,
      [kanalId, kanalName, meta.kanalBeschreibung || null, meta.kanalBanner || null, channelId],
    );
    if (onProgress) await onProgress(10, 'Videos werden geladen');

    log(`Lade bis zu ${limit} Videos für ${kanalName} (${kanalId}).`);
    const videos = await youtube.fetchChannelVideos(kanalId, limit);

    await setChannel(channelId, 35, `${videos.length} Videos gefunden`);
    if (onProgress) await onProgress(35, `${videos.length} Videos gefunden`);

    for (const video of videos) {
      await upsertChannelVideo(channelId, kanalName, video);
    }

    await db.query(
      `UPDATE youtube_channels
       SET video_count = (SELECT COUNT(*) FROM youtube_channel_videos WHERE kanal_id = ?),
           status = 'analysing', fortschritt = 40,
           nachricht = 'Videos werden analysiert'
       WHERE id = ?`,
      [channelId, channelId],
    );
    if (onProgress) await onProgress(40, 'Videos werden analysiert');

    // Bereits früher übersprungene Videos erneut versuchen.
    await db.query(
      `UPDATE youtube_channel_videos
       SET analyse_status = 'pending'
       WHERE kanal_id = ? AND assigned_tree_id IS NULL
         AND analyse_status IN ('skipped', 'review')`,
      [channelId],
    );

    const result = await analyzeChannel(channelId, kanalName, onProgress);

    await db.query(
      `UPDATE youtube_channels
       SET status = 'done', fortschritt = 100,
           nachricht = CONCAT('Fertig: ', video_count, ' Videos, ',
                              (SELECT COUNT(*) FROM youtube_channel_videos
                               WHERE kanal_id = ? AND analyse_status = 'assigned'),
                              ' zugeordnet'),
           video_count = (SELECT COUNT(*) FROM youtube_channel_videos WHERE kanal_id = ?),
           finished_at = NOW()
       WHERE id = ?`,
      [channelId, channelId, channelId],
    );

    const totals = await db.one(
      `SELECT COUNT(*) AS total,
              SUM(analyse_status = 'assigned') AS assigned,
              SUM(analyse_status = 'review') AS review
       FROM youtube_channel_videos WHERE kanal_id = ?`,
      [channelId],
    );
    log(
      `Fertig: ${videos.length} Videos, ${Number(totals.assigned) || 0} zugeordnet, ` +
        `${Number(totals.review) || 0} zur Prüfung.`,
    );
    if (onProgress) await onProgress(100, 'Import abgeschlossen');
    return result;
  } catch (error) {
    await db.query(
      `UPDATE youtube_channels
       SET status = 'failed', nachricht = 'Import fehlgeschlagen', fehler = ?
       WHERE id = ?`,
      [String(error?.message || error).slice(0, 2000), channelId],
    );
    throw error;
  }
}

module.exports = {
  runImport,
  analyzeChannel,
  applyAssignment,
  ruleAssignment,
  fachFor,
  fachForVideo,
  fachForChannel,
  empfohlenesMindestalterFor,
  loadTreeNodes,
  CONFIDENCE_THRESHOLD,
  DEFAULT_LIMIT,
};

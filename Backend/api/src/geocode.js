'use strict';

/**
 * Adress-Geokodierung über OpenStreetMap/Nominatim.
 *
 * Die API spricht den Dienst serverseitig an (kein CORS-Problem in der App),
 * respektiert die Nutzungsbedingungen (User-Agent, max. 1 Anfrage/Sekunde)
 * und cached Ergebnisse für 24 Stunden im Speicher.
 */

const DEFAULT_BASE_URL = 'https://nominatim.openstreetmap.org';
const CACHE_TTL_MS = 24 * 60 * 60 * 1000;
const CACHE_MAX = 200;

const cache = new Map();
let queue = Promise.resolve();
let lastRequestAt = 0;

function minIntervalMs() {
  return Number(process.env.GEOCODE_MIN_INTERVAL_MS || 1000);
}

function userAgent() {
  return process.env.GEOCODE_USER_AGENT || 'Bildungsprogramm/1.0 (lokale Bildungsplattform)';
}

/** Wandelt Nominatim-Treffer in das API-Format um. */
function normalizeResults(rows, limit = 5) {
  if (!Array.isArray(rows)) return [];
  return rows
    .map((row) => ({
      displayName: String(row.display_name || row.name || '').trim(),
      latitude: Number(row.lat),
      longitude: Number(row.lon),
      category: row.category ? String(row.category) : null,
      type: row.type ? String(row.type) : null,
    }))
    .filter(
      (entry) =>
        entry.displayName.length > 0 &&
        Number.isFinite(entry.latitude) &&
        Number.isFinite(entry.longitude),
    )
    .slice(0, limit);
}

/** Reiht Anfragen ein, damit der Dienst nicht überlastet wird. */
function throttled(task) {
  const run = queue.then(async () => {
    const wait = Math.max(0, minIntervalMs() - (Date.now() - lastRequestAt));
    if (wait > 0) await new Promise((resolve) => setTimeout(resolve, wait));
    lastRequestAt = Date.now();
    return task();
  });
  queue = run.catch(() => {});
  return run;
}

async function requestNominatim(query, limit) {
  const base = (process.env.GEOCODE_BASE_URL || DEFAULT_BASE_URL).replace(/\/+$/, '');
  const url = new URL(`${base}/search`);
  url.searchParams.set('q', query);
  url.searchParams.set('format', 'jsonv2');
  url.searchParams.set('addressdetails', '1');
  url.searchParams.set('limit', String(limit));
  url.searchParams.set('accept-language', 'de');

  const timeoutMs = Number(process.env.GEOCODE_TIMEOUT_MS || 8000);
  const response = await fetch(url, {
    headers: {
      'User-Agent': userAgent(),
      Accept: 'application/json',
    },
    signal: AbortSignal.timeout(timeoutMs),
  });
  if (!response.ok) {
    throw new Error(`Geocoding-Dienst antwortete mit HTTP ${response.status}.`);
  }
  const data = await response.json();
  return normalizeResults(data, limit);
}

/** Sucht Adressen und liefert die besten Treffer. */
async function searchAddress(query, { limit = 5 } = {}) {
  const text = String(query || '').trim();
  if (!text) return [];
  const key = `${limit}|${text.toLowerCase()}`;
  const cached = cache.get(key);
  if (cached && Date.now() - cached.at < CACHE_TTL_MS) {
    return cached.results;
  }

  const results = await throttled(() => requestNominatim(text, limit));

  if (cache.size >= CACHE_MAX) {
    const oldestKey = cache.keys().next().value;
    if (oldestKey !== undefined) cache.delete(oldestKey);
  }
  cache.set(key, { at: Date.now(), results });
  return results;
}

/** Liefert den besten Treffer oder null (für automatische Zuordnung). */
async function geocodeBest(query) {
  const results = await searchAddress(query, { limit: 1 });
  return results[0] || null;
}

/** Leert den Cache (für Tests). */
function clearCache() {
  cache.clear();
}

module.exports = {
  searchAddress,
  geocodeBest,
  normalizeResults,
  clearCache,
};

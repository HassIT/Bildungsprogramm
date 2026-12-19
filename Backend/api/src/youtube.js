'use strict';

/**
 * YouTube ohne API-Key: Kanal auflösen und die neuesten Videos über die
 * öffentliche Innertube-Schnittstelle (Paginierung) laden. Zusätzlich werden
 * Beschreibung, Dauer und Veröffentlichungsdatum über den Player-Endpunkt
 * ergänzt, weil die Kanal-Übersicht diese Angaben nicht vollständig liefert.
 */

const axios = require('axios');

const YT = 'https://www.youtube.com';
const UA =
  'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 ' +
  '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';
const FALLBACK_CLIENT_VERSION = '2.20261210.10.00';

function headers() {
  return {
    'User-Agent': UA,
    'Accept-Language': 'de-DE,de;q=0.9,en;q=0.6',
    // Vermeidet die EU-Consent-Seite ohne angemeldeten Nutzer.
    Cookie: 'CONSENT=YES+cb.20240101-00-p0.de+FX+000',
  };
}

function normalizeInput(input) {
  const value = String(input || '').trim();
  if (/^UC[a-zA-Z0-9_-]{22}$/.test(value)) {
    return { kind: 'id', kanalId: value, url: `${YT}/channel/${value}` };
  }
  const channelMatch = value.match(/youtube\.com\/channel\/([^/?#]+)/);
  if (channelMatch) {
    return { kind: 'id', kanalId: channelMatch[1], url: `${YT}/channel/${channelMatch[1]}` };
  }
  const handleMatch = value.match(/youtube\.com\/@([^/?#]+)/) || value.match(/^@([^/?#\s]+)$/);
  if (handleMatch) {
    return { kind: 'handle', handle: handleMatch[1], url: `${YT}/@${handleMatch[1]}` };
  }
  const customMatch = value.match(/youtube\.com\/(c|user)\/([^/?#]+)/);
  if (customMatch) {
    return { kind: customMatch[1], handle: customMatch[2], url: `${YT}/${customMatch[1]}/${customMatch[2]}` };
  }
  if (value.startsWith('http')) return { kind: 'url', url: value };
  return { kind: 'handle', handle: value, url: `${YT}/@${value}` };
}

async function fetchText(url) {
  const response = await axios.get(url, {
    timeout: 20000,
    headers: headers(),
    responseType: 'text',
    maxRedirects: 5,
    validateStatus: (status) => status >= 200 && status < 400,
  });
  return String(response.data || '');
}

/** Liest ein JSON-Objekt nach einem Marker aus HTML (klammerbasiert). */
function extractJsonAfter(html, marker) {
  const markerIndex = html.indexOf(marker);
  if (markerIndex < 0) return null;
  const start = html.indexOf('{', markerIndex + marker.length);
  if (start < 0) return null;

  let depth = 0;
  let inString = false;
  let escaped = false;

  for (let i = start; i < html.length; i++) {
    const char = html[i];
    if (inString) {
      if (escaped) escaped = false;
      else if (char === '\\') escaped = true;
      else if (char === '"') inString = false;
      continue;
    }
    if (char === '"') inString = true;
    else if (char === '{') depth++;
    else if (char === '}') {
      depth--;
      if (depth === 0) {
        try {
          return JSON.parse(html.slice(start, i + 1));
        } catch (_) {
          return null;
        }
      }
    }
  }
  return null;
}

function extractInitialData(html) {
  return extractJsonAfter(html, 'var ytInitialData = ');
}

function walk(value, visit) {
  if (!value || typeof value !== 'object') return;
  visit(value);
  for (const key of Object.keys(value)) walk(value[key], visit);
}

function firstByKey(value, key) {
  let found = null;
  walk(value, (node) => {
    if (!found && node[key]) found = node[key];
  });
  return found;
}

function channelMetaFromData(data, html) {
  const renderer = firstByKey(data, 'channelMetadataRenderer') || {};
  let name = renderer.title || null;
  let description = renderer.description || null;
  let banner = null;

  const thumbnails = renderer.avatar?.thumbnails;
  if (Array.isArray(thumbnails) && thumbnails.length) {
    banner = thumbnails[thumbnails.length - 1]?.url || null;
  }

  if (!name && html) {
    const ogTitle = html.match(/property="og:title"\s+content="([^"]+)"/);
    if (ogTitle) name = ogTitle[1].replace(/\s+-\s+YouTube$/, '').trim();
  }
  if (!description && html) {
    const ogDescription = html.match(/property="og:description"\s+content="([^"]+)"/);
    if (ogDescription) description = decodeEntities(ogDescription[1]);
  }

  return {
    kanalId: renderer.externalId || null,
    kanalName: name,
    kanalBeschreibung: description,
    kanalBanner: banner,
  };
}

function decodeEntities(value) {
  return String(value || '')
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&nbsp;/g, ' ');
}

function innerTubeInfo(html) {
  const keyMatch = html.match(/"INNERTUBE_API_KEY":"([^"]+)"/);
  const versionMatch = html.match(/"INNERTUBE_CLIENT_VERSION":"([^"]+)"/);
  return {
    apiKey: keyMatch ? keyMatch[1] : null,
    clientVersion: versionMatch ? versionMatch[1] : FALLBACK_CLIENT_VERSION,
  };
}

function innertubeContext(clientVersion) {
  return {
    client: {
      clientName: 'WEB',
      clientVersion,
      hl: 'de',
      gl: 'DE',
    },
  };
}

/** Löst eine Kanal-URL bzw. einen Handle in eine Channel-ID + Metadaten auf. */
async function resolveChannel(input) {
  const normalized = normalizeInput(input);
  if (normalized.kind === 'id') {
    let meta = { kanalId: normalized.kanalId, kanalName: null, kanalBeschreibung: null, kanalBanner: null };
    try {
      const html = await fetchText(normalized.url);
      const fromData = channelMetaFromData(extractInitialData(html), html);
      meta = { ...meta, ...fromData, kanalId: fromData.kanalId || normalized.kanalId };
    } catch (_) {
      // ID reicht auch ohne Metadaten.
    }
    return meta;
  }

  const html = await fetchText(normalized.url);
  const data = extractInitialData(html);
  const meta = channelMetaFromData(data, html);

  let kanalId = meta.kanalId;
  if (!kanalId) {
    const external = html.match(/"externalId":"(UC[a-zA-Z0-9_-]{22})"/);
    const canonical = html.match(/"canonicalChannelId":"(UC[a-zA-Z0-9_-]{22})"/);
    kanalId = external?.[1] || canonical?.[1] || null;
  }
  if (!kanalId) {
    throw new Error('Konnte die YouTube-Channel-ID nicht ermitteln.');
  }

  return { ...meta, kanalId };
}

const { DIALOG_LANGUAGE_CODES, normalizeLanguageCode } = require('./languages');

const APP_LANGUAGE_CODES = DIALOG_LANGUAGE_CODES;

function normalizeAppLanguage(value) {
  return normalizeLanguageCode(value);
}

function parseCount(text) {
  const digits = String(text || '').replace(/[^\d]/g, '');
  return digits ? Number(digits) : null;
}

/** Wandelt relative deutsche/englische Zeitangaben in ein Datum um. */
function parseRelativeDate(text, now = new Date()) {
  if (!text) return null;
  const value = String(text).toLowerCase().trim();
  const match = value.match(/(\d+)\s*(sek|second|minute|min|stunde|std|hour|tag|tg|day|woche|week|monat|month|jahr|year)/);
  if (!match) return null;

  const amount = Number(match[1]);
  const unit = match[2];
  const date = new Date(now.getTime());

  if (unit.startsWith('sek') || unit === 'second') date.setSeconds(date.getSeconds() - amount);
  else if (unit.startsWith('minute') || unit === 'min') date.setMinutes(date.getMinutes() - amount);
  else if (unit.startsWith('stunde') || unit === 'std' || unit === 'hour') date.setHours(date.getHours() - amount);
  else if (unit.startsWith('tag') || unit === 'tg' || unit === 'day') date.setDate(date.getDate() - amount);
  else if (unit.startsWith('woche') || unit === 'week') date.setDate(date.getDate() - amount * 7);
  else if (unit.startsWith('monat') || unit === 'month') date.setDate(date.getDate() - amount * 30);
  else if (unit.startsWith('jahr') || unit === 'year') date.setDate(date.getDate() - amount * 365);
  else return null;

  return date;
}

function formatDurationFromSeconds(value) {
  const total = Number(value);
  if (!Number.isFinite(total) || total <= 0) return null;
  const seconds = Math.round(total);
  const hours = Math.floor(seconds / 3600);
  const minutes = Math.floor((seconds % 3600) / 60);
  const rest = seconds % 60;
  if (hours > 0) {
    return `${hours}:${String(minutes).padStart(2, '0')}:${String(rest).padStart(2, '0')}`;
  }
  return `${minutes}:${String(rest).padStart(2, '0')}`;
}

function bestThumbnail(sources) {
  if (!Array.isArray(sources) || !sources.length) return null;
  const sorted = [...sources].sort((a, b) => (b.width || 0) - (a.width || 0));
  return sorted[0]?.url || null;
}

function parseLockup(lockup) {
  if (!lockup?.contentId) return null;
  if (lockup.contentType && !String(lockup.contentType).includes('VIDEO')) return null;

  const videoId = lockup.contentId;
  if (!/^[a-zA-Z0-9_-]{11}$/.test(videoId)) return null;

  const metadata = lockup.metadata?.lockupMetadataViewModel || {};
  const title = metadata.title?.content || null;
  const rows = metadata.metadata?.contentMetadataViewModel?.metadataRows || [];
  const parts = rows.flatMap((row) => row.metadataParts || []);

  let views = null;
  let publishedText = null;
  for (const part of parts) {
    const label = part.accessibilityLabel || part.text?.content || '';
    if (/aufrufe|views/i.test(label)) views = parseCount(part.text?.content || label);
    else if (/^vor\s|ago$/i.test(String(part.text?.content || label).trim())) {
      publishedText = part.text?.content || label;
    }
  }

  let duration = null;
  walk(lockup.contentImage || {}, (node) => {
    const badge = node.thumbnailBadgeViewModel;
    if (!duration && badge?.text && /^\d+(:\d+)+$/.test(String(badge.text))) {
      duration = String(badge.text);
    }
  });

  const imageSources =
    lockup.contentImage?.thumbnailViewModel?.image?.sources ||
    lockup.contentImage?.thumbnailViewModel?.thumbnail?.sources ||
    [];

  return {
    videoId,
    titel: title,
    beschreibung: null,
    dauer: duration,
    thumbnail_url: bestThumbnail(imageSources) || `https://i.ytimg.com/vi/${videoId}/hqdefault.jpg`,
    aufrufe: views,
    publishedText,
    url: `https://www.youtube.com/watch?v=${videoId}`,
  };
}

function parseVideoRenderer(renderer) {
  if (!renderer?.videoId) return null;
  const title =
    renderer.title?.runs?.map((run) => run.text).join('') ||
    renderer.title?.simpleText ||
    renderer.headline?.simpleText ||
    null;
  if (!title) return null;

  return {
    videoId: renderer.videoId,
    titel: title,
    beschreibung: renderer.descriptionSnippet?.runs?.map((run) => run.text).join('') || null,
    dauer: renderer.lengthText?.simpleText || null,
    thumbnail_url:
      bestThumbnail(renderer.thumbnail?.thumbnails) ||
      `https://i.ytimg.com/vi/${renderer.videoId}/hqdefault.jpg`,
    aufrufe: parseCount(renderer.viewCountText?.simpleText),
    publishedText: renderer.publishedTimeText?.simpleText || null,
    url: `https://www.youtube.com/watch?v=${renderer.videoId}`,
  };
}

/** Sammelt alle Video-Einträge aus einer Innertube-Antwort (in Reihenfolge). */
function collectVideos(data) {
  const videos = [];
  walk(data, (node) => {
    if (node.videoRenderer) {
      const parsed = parseVideoRenderer(node.videoRenderer);
      if (parsed) videos.push(parsed);
    } else if (node.gridVideoRenderer) {
      const parsed = parseVideoRenderer(node.gridVideoRenderer);
      if (parsed) videos.push(parsed);
    } else if (node.lockupViewModel) {
      const parsed = parseLockup(node.lockupViewModel);
      if (parsed) videos.push(parsed);
    }
  });
  return videos;
}

function findContinuationToken(data) {
  // Bevorzugt die Fortsetzung der Videoliste (richGridRenderer), nicht die
  // "Mehr anzeigen"-Tokens aus Beschreibung oder Kopfbereich.
  let gridToken = null;
  walk(data, (node) => {
    const contents = node.richGridRenderer?.contents;
    if (!Array.isArray(contents)) return;
    for (const item of contents) {
      const token = item?.continuationItemRenderer?.continuationEndpoint?.continuationCommand?.token;
      if (token) gridToken = token;
    }
  });
  if (gridToken) return gridToken;

  let token = null;
  walk(data, (node) => {
    const value = node.continuationCommand?.token;
    if (value) token = value;
  });
  return token;
}

async function browseContinuation(token, clientVersion) {
  if (!token) return null;
  try {
    const response = await axios.post(
      `${YT}/youtubei/v1/browse?prettyPrint=false`,
      { context: innertubeContext(clientVersion), continuation: token },
      {
        timeout: 20000,
        headers: { ...headers(), 'Content-Type': 'application/json' },
      },
    );
    return response.data;
  } catch (error) {
    console.error(`[youtube] Fortsetzung fehlgeschlagen: ${error?.message || error}`);
    return null;
  }
}

async function fetchVideoDetails(videoId, clientVersion, apiKey) {
  try {
    // Der WEB-Player liefert ohne Login inzwischen häufig "UNPLAYABLE";
    // der ANDROID-Client liefert Metadaten und Untertitelspuren zuverlässig.
    const query = '?prettyPrint=false';
    const response = await axios.post(
      `${YT}/youtubei/v1/player${query}`,
      {
        context: {
          client: {
            clientName: 'ANDROID',
            clientVersion: '20.10.38',
            hl: 'de',
            gl: 'DE',
          },
        },
        videoId,
        playbackContext: { contentPlaybackContext: { html5Preference: 'HTML5_PREF_WANTS' } },
      },
      {
        timeout: 15000,
        headers: { ...headers(), 'Content-Type': 'application/json' },
      },
    );
    const details = response.data?.videoDetails || {};
    const microformat = response.data?.microformat?.playerMicroformatRenderer || {};
    const captionList = response.data?.captions?.playerCaptionsTracklistRenderer || {};
    const captionTracks = Array.isArray(captionList.captionTracks) ? captionList.captionTracks : [];
    const translationLanguages = Array.isArray(captionList.translationLanguages)
      ? captionList.translationLanguages
      : [];

    const sourceLanguage =
      normalizeAppLanguage(
        details.defaultAudioLanguage ||
          microformat.defaultAudioLanguage ||
          microformat.defaultLanguage ||
          captionTracks.find((track) => track?.isDefault)?.languageCode ||
          captionTracks[0]?.languageCode,
      ) || null;

    // Alle unterstützten Sprachen sammeln, in die das Video übersetzt werden
    // kann (Original-/Audiosprache, Untertitelspuren und YouTube-Übersetzungen).
    const languageSet = new Set();
    const addLanguage = (value) => {
      const code = normalizeAppLanguage(value);
      if (code) languageSet.add(code);
    };
    addLanguage(sourceLanguage);
    for (const track of captionTracks) addLanguage(track?.languageCode);
    for (const entry of translationLanguages) addLanguage(entry?.languageCode);
    // Sobald eine übersetzbare Untertitelspur existiert, bietet YouTube die
    // automatische Übersetzung in alle unterstützten App-Sprachen an.
    if (captionTracks.some((track) => track?.isTranslatable)) {
      for (const code of APP_LANGUAGE_CODES) addLanguage(code);
    }

    return {
      beschreibung: details.shortDescription || null,
      dauer: formatDurationFromSeconds(details.lengthSeconds) || null,
      aufrufe: details.viewCount ? Number(details.viewCount) : null,
      veroeffentlicht: microformat.publishDate || microformat.uploadDate || null,
      sprache: sourceLanguage,
      sprachen: [...languageSet],
    };
  } catch (_) {
    return null;
  }
}

async function mapLimit(items, limit, work) {
  const results = new Array(items.length);
  let index = 0;
  const workers = Array.from({ length: Math.min(limit, items.length) }, async () => {
    while (index < items.length) {
      const current = index++;
      results[current] = await work(items[current], current);
    }
  });
  await Promise.all(workers);
  return results;
}

function normalizeDetailsDate(value) {
  if (!value) return null;
  const text = String(value).trim();
  const match = text.match(/^(\d{4})-(\d{2})-(\d{2})/);
  if (match) return `${match[1]}-${match[2]}-${match[3]}`;
  const parsed = new Date(text);
  if (Number.isNaN(parsed.getTime())) return null;
  return parsed.toISOString().slice(0, 10);
}

/**
 * Lädt die neuesten Videos eines Kanals (max. `limit`) inkl. Details.
 * @returns {Promise<Array<object>>}
 */
async function fetchChannelVideos(kanalId, limit = 100, { fetchDetails = true } = {}) {
  const html = await fetchText(`${YT}/channel/${kanalId}/videos?hl=de&gl=DE`);
  const data = extractInitialData(html);
  if (!data) throw new Error('YouTube-Kanalseite konnte nicht gelesen werden.');

  const { apiKey, clientVersion } = innerTubeInfo(html);
  const seen = new Set();
  const videos = [];

  const add = (list) => {
    for (const video of list) {
      if (seen.has(video.videoId)) continue;
      seen.add(video.videoId);
      videos.push(video);
      if (videos.length >= limit) return;
    }
  };

  add(collectVideos(data));
  let token = findContinuationToken(data);
  let pages = 0;

  while (videos.length < limit && token && pages < 25) {
    const page = await browseContinuation(token, clientVersion);
    pages++;
    if (!page) break;
    const before = videos.length;
    add(collectVideos(page));
    token = findContinuationToken(page);
    if (videos.length === before) break;
  }

  const selected = videos.slice(0, limit);

  if (fetchDetails && selected.length) {
    const details = await mapLimit(selected, 4, (video) =>
      fetchVideoDetails(video.videoId, clientVersion, apiKey),
    );
    selected.forEach((video, index) => {
      const extra = details[index];
      if (!extra) return;
      video.beschreibung = extra.beschreibung || video.beschreibung;
      video.dauer = extra.dauer || video.dauer;
      video.aufrufe = extra.aufrufe ?? video.aufrufe;
      if (extra.sprache) video.sprache = extra.sprache;
      if (extra.sprachen?.length) {
        video.sprachen = [...new Set([...(video.sprachen || []), ...extra.sprachen])];
      }
      video.veroeffentlicht =
        normalizeDetailsDate(extra.veroeffentlicht) ||
        normalizeDetailsDate(parseRelativeDate(video.publishedText));
    });
  }

  // Relative Zeitangaben als Fallback, falls der Player nichts lieferte.
  for (const video of selected) {
    if (!video.veroeffentlicht) {
      video.veroeffentlicht = normalizeDetailsDate(parseRelativeDate(video.publishedText));
    }
    delete video.publishedText;
  }

  return selected;
}

module.exports = {
  normalizeInput,
  resolveChannel,
  fetchChannelVideos,
  extractInitialData,
  extractJsonAfter,
  collectVideos,
  parseRelativeDate,
  formatDurationFromSeconds,
  normalizeDetailsDate,
  parseLockup,
};

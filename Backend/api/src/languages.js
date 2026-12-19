'use strict';

/**
 * Zentrale Liste der Dialogsprachen (App-/UI-Sprachen).
 *
 * Diese Liste muss mit den ARB-Dateien in `Projekt/lib/l10n/app_*.arb`
 * übereinstimmen. Der Test `test/youtube.test.js` prüft automatisch, dass
 * jede Dialogsprache auch in der mehrsprachigen YouTube-Schnellzuordnung
 * (`FACHA_BEGRIFFE` in `youtube_import.js`) hinterlegt ist.
 */
const DIALOG_LANGUAGE_CODES = ['de', 'en', 'es', 'pl', 'fr'];

function normalizeLanguageCode(value, supported = DIALOG_LANGUAGE_CODES) {
  const code = String(value || '').trim().toLowerCase().replaceAll('_', '-');
  if (!code) return '';
  const base = code.split('-')[0];
  return supported.includes(base) ? base : '';
}

function mergeLanguageList(sourceLanguage, values, supported = DIALOG_LANGUAGE_CODES) {
  const result = [];
  const add = (value) => {
    const code = normalizeLanguageCode(value, supported);
    if (code && !result.includes(code)) result.push(code);
  };
  add(sourceLanguage);
  if (Array.isArray(values)) {
    for (const value of values) add(value);
  } else {
    for (const part of String(values || '').split(',')) add(part);
  }
  if (result.length === 0) result.push('de');
  return result;
}

module.exports = {
  DIALOG_LANGUAGE_CODES,
  normalizeLanguageCode,
  mergeLanguageList,
};

'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

const {
  DIALOG_LANGUAGE_CODES,
  normalizeLanguageCode,
  mergeLanguageList,
} = require('../src/languages');

test('Dialogsprachen enthalten die fünf unterstützten Sprachen', () => {
  assert.deepEqual(DIALOG_LANGUAGE_CODES, ['de', 'en', 'es', 'pl', 'fr']);
});

test('normalizeLanguageCode normalisiert Regions- und Ländercodes', () => {
  assert.equal(normalizeLanguageCode('DE'), 'de');
  assert.equal(normalizeLanguageCode('de-DE'), 'de');
  assert.equal(normalizeLanguageCode('en_US'), 'en');
  assert.equal(normalizeLanguageCode('es-419'), 'es');
  assert.equal(normalizeLanguageCode(' pl '), 'pl');
});

test('normalizeLanguageCode lehnt unbekannte oder leere Werte ab', () => {
  assert.equal(normalizeLanguageCode(''), '');
  assert.equal(normalizeLanguageCode(null), '');
  assert.equal(normalizeLanguageCode('pt-BR'), '');
  assert.equal(normalizeLanguageCode('xx'), '');
});

test('mergeLanguageList kombiniert Quelle und Übersetzungssprachen ohne Duplikate', () => {
  assert.deepEqual(
    mergeLanguageList('en', ['en', 'de', 'fr', 'es', 'pl']),
    ['en', 'de', 'fr', 'es', 'pl'],
  );
  assert.deepEqual(
    mergeLanguageList('DE', 'de, en, de-DE, xx'),
    ['de', 'en'],
  );
});

test('mergeLanguageList fällt auf Deutsch zurück', () => {
  assert.deepEqual(mergeLanguageList('', []), ['de']);
  assert.deepEqual(mergeLanguageList('xx', 'yy,zz'), ['de']);
});

test('mergeLanguageList berücksichtigt neue Dialogsprachen über supported', () => {
  assert.equal(normalizeLanguageCode('it', ['de', 'it']), 'it');
  assert.deepEqual(mergeLanguageList('it', ['it', 'de'], ['de', 'it']), ['it', 'de']);
});

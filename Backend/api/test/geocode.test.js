'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { normalizeResults } = require('../src/geocode');

test('normalizeResults wandelt Nominatim-Treffer um', () => {
  const results = normalizeResults([
    {
      display_name: 'Alexanderplatz, Berlin, Deutschland',
      lat: '52.5219814',
      lon: '13.4136358',
      category: 'place',
      type: 'square',
    },
  ], 5);

  assert.equal(results.length, 1);
  assert.equal(results[0].displayName, 'Alexanderplatz, Berlin, Deutschland');
  assert.equal(results[0].latitude, 52.5219814);
  assert.equal(results[0].longitude, 13.4136358);
  assert.equal(results[0].category, 'place');
  assert.equal(results[0].type, 'square');
});

test('normalizeResults verwirft ungültige Einträge und begrenzt die Trefferzahl', () => {
  const rows = [
    { display_name: '', lat: '1', lon: '2' },
    { display_name: 'Ohne Koordinaten', lat: 'abc', lon: '2' },
    { display_name: 'Eins', lat: '1', lon: '2' },
    { display_name: 'Zwei', lat: '3', lon: '4' },
  ];

  const results = normalizeResults(rows, 1);
  assert.equal(results.length, 1);
  assert.equal(results[0].displayName, 'Eins');
});

test('normalizeResults liefert leere Liste für ungültige Eingaben', () => {
  assert.deepEqual(normalizeResults(null), []);
  assert.deepEqual(normalizeResults({}), []);
});

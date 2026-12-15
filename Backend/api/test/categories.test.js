'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { normalizeCategoryName } = require('../src/category_registry');

test('normalizeCategoryName trimmt und vereinheitlicht Leerzeichen', () => {
  assert.equal(normalizeCategoryName('  Musik   und Tanz '), 'Musik und Tanz');
  assert.equal(normalizeCategoryName(null), '');
});

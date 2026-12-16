'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

const { generateBarcodeCode, qrPng } = require('../src/barcode');

test('Barcode-Code hat Format BDP-XXXX-XXXX und ist eindeutig', () => {
  const codes = new Set();
  for (let i = 0; i < 50; i += 1) {
    const code = generateBarcodeCode();
    assert.match(code, /^BDP-[0-9A-F]{4}-[0-9A-F]{4}$/);
    codes.add(code);
  }
  assert.ok(codes.size > 45);
});

test('QR-Code wird als PNG erzeugt', async () => {
  const png = await qrPng('BDP-1234-ABCD');
  assert.ok(Buffer.isBuffer(png));
  assert.deepEqual([...png.subarray(0, 8)], [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
});

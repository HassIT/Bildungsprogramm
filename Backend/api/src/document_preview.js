'use strict';

const { execFile } = require('node:child_process');
const fs = require('node:fs/promises');
const os = require('node:os');
const path = require('node:path');
const { promisify } = require('node:util');

const config = require('./config');

const execFileAsync = promisify(execFile);

const MAX_PAGES = 30;
const TEXT_MAX_BYTES = 512 * 1024;
const CONVERT_TIMEOUT_MS = 120 * 1000;

const TEXT_EXTENSIONS = new Set(['.txt', '.md', '.csv', '.log']);
const IMAGE_EXTENSIONS = new Set(['.jpg', '.jpeg', '.png', '.webp', '.gif']);

function previewDir(eventId, documentId) {
  return path.join(config.mediaDir, 'events', eventId, 'previews', documentId);
}

function publicPath(absPath) {
  return path.relative(config.mediaDir, absPath).split(path.sep).join('/');
}

function naturalSort(a, b) {
  return a.localeCompare(b, undefined, { numeric: true, sensitivity: 'base' });
}

/** Erzeugt (einmalig) eine Vorschau eines Termin-Dokuments. */
async function ensureDocumentPreview(eventId, document) {
  const dir = previewDir(eventId, document.id);
  const metaPath = path.join(dir, 'preview.json');

  try {
    const cached = JSON.parse(await fs.readFile(metaPath, 'utf8'));
    if (cached && cached.kind) return cached;
  } catch (_) {
    // Noch keine Vorschau vorhanden.
  }

  const source = path.join(config.mediaDir, document.filePath);
  const ext = path.extname(document.fileName || document.filePath || '').toLowerCase();

  if (IMAGE_EXTENSIONS.has(ext)) {
    const meta = { kind: 'image', pages: [document.filePath], text: null };
    await fs.mkdir(dir, { recursive: true });
    await fs.writeFile(metaPath, JSON.stringify(meta));
    return meta;
  }

  if (TEXT_EXTENSIONS.has(ext)) {
    const stat = await fs.stat(source).catch(() => null);
    if (!stat || stat.size > TEXT_MAX_BYTES) {
      return { kind: 'unsupported', pages: [], text: null };
    }
    const text = await fs.readFile(source, 'utf8');
    await fs.mkdir(dir, { recursive: true });
    const meta = { kind: 'text', pages: [], text };
    await fs.writeFile(metaPath, JSON.stringify(meta));
    return meta;
  }

  await fs.mkdir(dir, { recursive: true });
  const tmp = await fs.mkdtemp(path.join(os.tmpdir(), 'bdp-doc-'));

  try {
    let pdfSource = source;
    if (ext !== '.pdf') {
      await execFileAsync(
        'soffice',
        [
          '--headless',
          '--norestore',
          '--nolockcheck',
          `-env:UserInstallation=file://${path.join(tmp, 'profile')}`,
          '--convert-to',
          'pdf',
          '--outdir',
          tmp,
          source,
        ],
        { timeout: CONVERT_TIMEOUT_MS, env: { ...process.env, HOME: tmp } },
      );
      const converted = path.join(tmp, `${path.basename(source, path.extname(source))}.pdf`);
      await fs.access(converted);
      pdfSource = converted;
    }

    const prefix = path.join(dir, 'page');
    await execFileAsync(
      'pdftoppm',
      ['-png', '-r', '110', '-f', '1', '-l', String(MAX_PAGES), pdfSource, prefix],
      { timeout: CONVERT_TIMEOUT_MS },
    );

    const pages = (await fs.readdir(dir))
      .filter((file) => file.startsWith('page') && file.endsWith('.png'))
      .sort(naturalSort)
      .map((file) => publicPath(path.join(dir, file)));

    if (pages.length === 0) {
      return {
        kind: 'unsupported',
        pages: [],
        text: 'Für dieses Dokument konnte keine Vorschau erzeugt werden.',
      };
    }

    const meta = { kind: 'pages', pages, text: null };
    await fs.writeFile(metaPath, JSON.stringify(meta));
    return meta;
  } catch (error) {
    console.warn('Dokument-Vorschau fehlgeschlagen:', document.filePath, error.message);
    return {
      kind: 'unsupported',
      pages: [],
      text: 'Für dieses Dokument konnte keine Vorschau erzeugt werden. '
        + 'Bitte das Dokument herunterladen.',
    };
  } finally {
    await fs.rm(tmp, { recursive: true, force: true }).catch(() => {});
  }
}

/** Entfernt die Vorschau eines Dokuments. */
async function removeDocumentPreview(eventId, documentId) {
  await fs.rm(previewDir(eventId, documentId), { recursive: true, force: true }).catch(() => {});
}

module.exports = { ensureDocumentPreview, removeDocumentPreview, MAX_PAGES };

'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');

// --- Minimaler In-Memory-Ersatz für die Datenbank -------------------------
const state = {
  users: [
    { id: 1, email: 'erfasser@example.com', role: 'teilnehmer', auth_token: 't-owner', token_expires_at: '2999-01-01' },
    { id: 2, email: 'vertreter@example.com', role: 'teilnehmer', auth_token: 't-deputy', token_expires_at: '2999-01-01' },
    { id: 3, email: 'admin@example.com', role: 'admin', auth_token: 't-admin', token_expires_at: '2999-01-01' },
    { id: 4, email: 'fremd@example.com', role: 'teilnehmer', auth_token: 't-other', token_expires_at: '2999-01-01' },
  ],
  deputies: [
    { id: 1, user_id: 1, deputy_user_id: 2, event_id: null, deputies_enabled: 1 },
  ],
  channels: [
    { id: 10, kanal_id: 'UC10', kanal_name: 'Kanal Zehn', kanal_url: 'https://www.youtube.com/@zehn', sprache: 'de', created_by: 1, status: 'done', fortschritt: 100, video_count: 2, created_at: '2026-12-19 10:00:00' },
  ],
  channelVideos: [
    { id: 100, kanal_id: 10, video_id: 'vid100', titel: 'Video 100', url: 'u100', sprache: 'de', sprachen: 'de,en' },
    { id: 101, kanal_id: 10, video_id: 'vid101', titel: 'Video 101', url: 'u101', sprache: 'de', sprachen: 'de' },
  ],
  treeVideos: [
    { id: 1, video_id: 'vid100', kanal: 'Kanal Zehn', sprache: 'de', sprachen: 'de,en' },
    { id: 2, video_id: 'vid101', kanal: 'Kanal Zehn', sprache: 'de', sprachen: 'de' },
    { id: 3, video_id: 'other', kanal: 'Anderer Kanal', sprache: 'de', sprachen: 'de' },
  ],
  scheduler: [
    { id: 1, typ: 'youtube-import', ergebnis_id: 10, status: 'running' },
  ],
};

const fakeDb = {
  async one(sql, params = []) {
    const text = String(sql).replace(/\s+/g, ' ').trim();
    if (text.includes('FROM users') && text.includes('auth_token = ?')) {
      return state.users.find((u) => u.auth_token === params[0]) || null;
    }
    if (text.includes('FROM user_deputies d') && text.includes('JOIN users u')) {
      const [ownerId, deputyId] = params;
      const link = state.deputies.find((d) =>
        d.user_id === Number(ownerId) &&
        d.deputy_user_id === Number(deputyId) &&
        d.deputies_enabled === 1 &&
        (d.event_id === null || (params[2] !== undefined && d.event_id === Number(params[2]))));
      return link || null;
    }
    if (text.startsWith('SELECT * FROM youtube_channels WHERE id = ?')) {
      return state.channels.find((c) => c.id === Number(params[0])) || null;
    }
    if (text.includes('FROM youtube_channel_videos v') && text.includes('WHERE v.id = ? AND v.kanal_id = ?')) {
      const video = state.channelVideos.find((v) =>
        v.id === Number(params[0]) && v.kanal_id === Number(params[1]));
      return video
        ? { ...video, assigned_tree_titel: null, proposed_tree_titel: null }
        : null;
    }
    return null;
  },
  async query(sql, params = []) {
    const text = String(sql).replace(/\s+/g, ' ').trim();
    if (text.startsWith('DELETE FROM scheduler WHERE typ =')) {
      const before = state.scheduler.length;
      state.scheduler = state.scheduler.filter((job) =>
        !(job.typ === 'youtube-import' && job.ergebnis_id === Number(params[0])));
      return { affectedRows: before - state.scheduler.length };
    }
    if (text.startsWith('DELETE FROM youtube_videos WHERE video_id IN')) {
      const ids = new Set(
        state.channelVideos
          .filter((v) => v.kanal_id === Number(params[0]))
          .map((v) => v.video_id),
      );
      const before = state.treeVideos.length;
      state.treeVideos = state.treeVideos.filter((v) => !ids.has(v.video_id));
      return { affectedRows: before - state.treeVideos.length };
    }
    if (text.startsWith('DELETE FROM youtube_channels WHERE id = ?')) {
      const id = Number(params[0]);
      const before = state.channels.length;
      state.channels = state.channels.filter((c) => c.id !== id);
      state.channelVideos = state.channelVideos.filter((v) => v.kanal_id !== id);
      return { affectedRows: before - state.channels.length };
    }
    if (text.startsWith('UPDATE youtube_channels SET sprache = ? WHERE id = ?')) {
      const channel = state.channels.find((c) => c.id === Number(params[1]));
      if (channel) channel.sprache = params[0];
      return { affectedRows: channel ? 1 : 0 };
    }
    if (text.startsWith('UPDATE youtube_channel_videos SET sprache = ?, sprachen = ? WHERE id = ?')) {
      const video = state.channelVideos.find((v) => v.id === Number(params[2]));
      if (video) {
        video.sprache = params[0];
        video.sprachen = params[1];
      }
      return { affectedRows: video ? 1 : 0 };
    }
    if (text.startsWith('UPDATE youtube_videos SET sprache = ?, sprachen = ? WHERE video_id = ?')) {
      const video = state.treeVideos.find((v) => v.video_id === params[2]);
      if (video) {
        video.sprache = params[0];
        video.sprachen = params[1];
      }
      return { affectedRows: video ? 1 : 0 };
    }
    if (text.startsWith('UPDATE youtube_videos SET sprache = ?, sprachen = ? WHERE id = ?')) {
      const video = state.treeVideos.find((v) => v.id === Number(params[2]));
      if (video) {
        video.sprache = params[0];
        video.sprachen = params[1];
      }
      return { affectedRows: video ? 1 : 0 };
    }
    if (text.startsWith('SELECT * FROM youtube_channels ORDER BY')) {
      return [...state.channels];
    }
    if (text.includes('FROM youtube_videos v') && text.includes('JOIN youtube_channel_videos cv')) {
      const ids = new Set(
        state.channelVideos
          .filter((v) => v.kanal_id === Number(params[0]))
          .map((v) => v.video_id),
      );
      return state.treeVideos
        .filter((v) => ids.has(v.video_id))
        .map((v) => ({ id: v.id, tree_id: 10, sprache: v.sprache, sprachen: v.sprachen }));
    }
    if (text.startsWith('SELECT id, sprache, sprachen FROM youtube_channel_videos WHERE kanal_id = ?')) {
      return state.channelVideos
        .filter((v) => v.kanal_id === Number(params[0]))
        .map((v) => ({ id: v.id, sprache: v.sprache, sprachen: v.sprachen }));
    }
    if (text.startsWith('INSERT INTO joshua_tree_sprachen')) {
      state.treeLanguages = state.treeLanguages || [];
      const key = `${params[0]}:${params[1]}`;
      if (!state.treeLanguages.includes(key)) state.treeLanguages.push(key);
      return { affectedRows: 1 };
    }
    if (text.includes('FROM youtube_channel_videos v') && text.includes('WHERE v.kanal_id = ?')) {
      return state.channelVideos
        .filter((v) => v.kanal_id === Number(params[0]))
        .map((v) => ({ ...v, assigned_tree_titel: null, proposed_tree_titel: null }));
    }
    if (text.startsWith('SELECT * FROM youtube_channel_videos WHERE kanal_id = ?')) {
      return state.channelVideos.filter((v) => v.kanal_id === Number(params[0]));
    }
    return [];
  },
};

const dbPath = path.resolve(__dirname, '../src/db.js');
require.cache[dbPath] = { id: dbPath, filename: dbPath, loaded: true, exports: fakeDb };

const express = require('express');
const router = require('../src/routes/youtube_channels');

function resetState() {
  state.channels = [
    { id: 10, kanal_id: 'UC10', kanal_name: 'Kanal Zehn', kanal_url: 'https://www.youtube.com/@zehn', sprache: 'de', created_by: 1, status: 'done', fortschritt: 100, video_count: 2, created_at: '2026-12-19 10:00:00' },
  ];
  state.channelVideos = [
    { id: 100, kanal_id: 10, video_id: 'vid100', titel: 'Video 100', url: 'u100', sprache: 'de', sprachen: 'de,en' },
    { id: 101, kanal_id: 10, video_id: 'vid101', titel: 'Video 101', url: 'u101', sprache: 'de', sprachen: 'de' },
  ];
  state.treeVideos = [
    { id: 1, video_id: 'vid100', kanal: 'Kanal Zehn', sprache: 'de', sprachen: 'de,en' },
    { id: 2, video_id: 'vid101', kanal: 'Kanal Zehn', sprache: 'de', sprachen: 'de' },
    { id: 3, video_id: 'other', kanal: 'Anderer Kanal', sprache: 'de', sprachen: 'de' },
  ];
  state.scheduler = [
    { id: 1, typ: 'youtube-import', ergebnis_id: 10, status: 'running' },
  ];
  state.treeLanguages = [];
}

let server;
let baseUrl;

test.before(async () => {
  const app = express();
  app.use(express.json());
  app.use('/api/youtube-channels', router);
  app.use((err, _req, res, _next) => {
    res.status(err.status || 500).json({
      error: { code: err.code || 'internal_error', message: err.message },
    });
  });
  await new Promise((resolve) => {
    server = app.listen(0, '127.0.0.1', resolve);
  });
  baseUrl = `http://127.0.0.1:${server.address().port}`;
});

test.after(() => new Promise((resolve) => server.close(resolve)));

test.beforeEach(() => resetState());

async function request(method, urlPath, token) {
  const headers = { Accept: 'application/json' };
  if (token) headers.Authorization = `Bearer ${token}`;
  const response = await fetch(`${baseUrl}${urlPath}`, { method, headers });
  const body = await response.json();
  return { status: response.status, body };
}

test('GET-Liste markiert Löschberechtigung für Erfasser, Vertreter und Admin', async () => {
  for (const token of ['t-owner', 't-deputy', 't-admin']) {
    const { status, body } = await request('GET', '/api/youtube-channels', token);
    assert.equal(status, 200);
    assert.equal(body.data[0].canDelete, true, token);
    assert.equal(body.data[0].canEdit, true, token);
    assert.equal(body.data[0].createdBy, 1);
  }
  const other = await request('GET', '/api/youtube-channels', 't-other');
  assert.equal(other.body.data[0].canDelete, false);
  const anonymous = await request('GET', '/api/youtube-channels');
  assert.equal(anonymous.body.data[0].canDelete, false);
});

test('Erfasser darf Kanal-Import löschen und räumt abhängige Daten auf', async () => {
  const { status, body } = await request('DELETE', '/api/youtube-channels/10', 't-owner');
  assert.equal(status, 200);
  assert.deepEqual(body.data, { id: 10, deleted: true });
  assert.equal(state.channels.length, 0);
  assert.equal(state.channelVideos.length, 0);
  assert.deepEqual(state.treeVideos.map((v) => v.video_id), ['other']);
  assert.equal(state.scheduler.length, 0);
});

test('Stellvertreter und Administrator dürfen Kanal-Import löschen', async () => {
  let result = await request('DELETE', '/api/youtube-channels/10', 't-deputy');
  assert.equal(result.status, 200);
  assert.equal(state.channels.length, 0);

  resetState();
  result = await request('DELETE', '/api/youtube-channels/10', 't-admin');
  assert.equal(result.status, 200);
  assert.equal(state.channels.length, 0);
});

test('Fremde Benutzer erhalten 403, unangemeldete 401', async () => {
  let result = await request('DELETE', '/api/youtube-channels/10', 't-other');
  assert.equal(result.status, 403);
  assert.equal(state.channels.length, 1);
  assert.equal(state.channelVideos.length, 2);

  result = await request('DELETE', '/api/youtube-channels/10');
  assert.equal(result.status, 401);
  assert.equal(state.channels.length, 1);
});

test('Unbekannter Kanal liefert 404', async () => {
  const { status } = await request('DELETE', '/api/youtube-channels/999', 't-admin');
  assert.equal(status, 404);
});

async function patchLanguage(id, sprache, token, extra = {}) {
  const headers = { Accept: 'application/json', 'Content-Type': 'application/json' };
  if (token) headers.Authorization = `Bearer ${token}`;
  const response = await fetch(`${baseUrl}/api/youtube-channels/${id}`, {
    method: 'PATCH',
    headers,
    body: JSON.stringify({ sprache, ...extra }),
  });
  return { status: response.status, body: await response.json() };
}

test('Erfasser kann Import-Sprache ändern – inklusive Videos und Wissensbaum', async () => {
  const { status, body } = await patchLanguage(10, 'en', 't-owner');
  assert.equal(status, 200);
  assert.equal(body.data.sprache, 'en');
  assert.equal(state.channels[0].sprache, 'en');
  assert.deepEqual(state.channelVideos.map((v) => [v.sprache, v.sprachen]), [
    ['en', 'en'],
    ['en', 'en'],
  ]);
  assert.deepEqual(state.treeVideos.map((v) => [v.video_id, v.sprache, v.sprachen]), [
    ['vid100', 'en', 'en'],
    ['vid101', 'en', 'en'],
    ['other', 'de', 'de'],
  ]);
  assert.ok((state.treeLanguages || []).includes('10:en'));
});

test('updateVideos:false ändert nur den Kanal und lässt Videos unverändert', async () => {
  const { status, body } = await patchLanguage(10, 'fr', 't-owner', { updateVideos: false });
  assert.equal(status, 200);
  assert.equal(body.data.sprache, 'fr');
  assert.equal(state.channels[0].sprache, 'fr');
  assert.deepEqual(state.channelVideos.map((v) => [v.sprache, v.sprachen]), [
    ['de', 'de,en'],
    ['de', 'de'],
  ]);
  assert.deepEqual(state.treeVideos.map((v) => [v.video_id, v.sprache, v.sprachen]), [
    ['vid100', 'de', 'de,en'],
    ['vid101', 'de', 'de'],
    ['other', 'de', 'de'],
  ]);
});

test('Einzelnes Video kann per PATCH eine neue Import-Sprache erhalten', async () => {
  const headers = {
    Accept: 'application/json',
    'Content-Type': 'application/json',
    Authorization: 'Bearer t-owner',
  };
  const response = await fetch(`${baseUrl}/api/youtube-channels/10/videos/100`, {
    method: 'PATCH',
    headers,
    body: JSON.stringify({ sprache: 'en' }),
  });
  const body = await response.json();
  assert.equal(response.status, 200);
  assert.equal(body.data.id, 100);
  assert.equal(body.data.sprache, 'en');
  assert.equal(body.data.sprachen.includes('en'), true);
  assert.equal(state.channelVideos[0].sprache, 'en');
  assert.equal(state.channelVideos[0].sprachen, 'en');
  assert.equal(state.channelVideos[1].sprache, 'de');
  assert.equal(state.treeVideos[0].sprache, 'en');
  assert.equal(state.treeVideos[1].sprache, 'de');

  const forbidden = await fetch(`${baseUrl}/api/youtube-channels/10/videos/100`, {
    method: 'PATCH',
    headers: { ...headers, Authorization: 'Bearer t-other' },
    body: JSON.stringify({ sprache: 'fr' }),
  });
  assert.equal(forbidden.status, 403);

  const missing = await fetch(`${baseUrl}/api/youtube-channels/10/videos/999`, {
    method: 'PATCH',
    headers,
    body: JSON.stringify({ sprache: 'fr' }),
  });
  assert.equal(missing.status, 404);
});

test('Stellvertreter und Admin dürfen Import-Sprache ändern, Fremde nicht', async () => {
  assert.equal((await patchLanguage(10, 'fr', 't-deputy')).status, 200);
  assert.equal(state.channels[0].sprache, 'fr');
  resetState();
  assert.equal((await patchLanguage(10, 'es', 't-admin')).status, 200);
  assert.equal(state.channels[0].sprache, 'es');
  resetState();
  assert.equal((await patchLanguage(10, 'en', 't-other')).status, 403);
  assert.equal(state.channels[0].sprache, 'de');
  assert.equal((await patchLanguage(10, 'en')).status, 401);
  assert.equal((await patchLanguage(10, 'xx', 't-owner')).status, 400);
  assert.equal((await patchLanguage(999, 'en', 't-admin')).status, 404);
});

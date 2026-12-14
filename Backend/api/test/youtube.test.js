'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

const ai = require('../src/ai');
const youtube = require('../src/youtube');
const { fachForVideo, ruleAssignment } = require('../src/youtube_import');

test('extractJson liest JSON aus Markdown-Blöcken', () => {
  const value = ai.extractJson('```json\n[{"nr":1,"treeId":62}]\n```');
  assert.deepEqual(value, [{ nr: 1, treeId: 62 }]);
});

test('parseAssignments validiert Knoten-IDs und Konfidenz', () => {
  const raw = [
    { nr: 1, treeId: 62, konfidenz: 0.92, fach: 'Physik' },
    { nr: 2, treeId: 9999, konfidenz: 2, fach: 'X' },
    { nr: 3, treeId: null, konfidenz: 0.8, neuesThema: { elternId: 60, titel: 'Schwarze Löcher' } },
  ];
  const result = ai.parseAssignments(raw, new Set([60, 62]));

  assert.equal(result.get(1).treeId, 62);
  assert.equal(result.get(2).treeId, null);
  assert.equal(result.get(2).confidence, 1);
  assert.equal(result.get(3).newTopic.titel, 'Schwarze Löcher');
});

test('parseRelativeDate versteht deutsche Kurzformen', () => {
  const now = new Date('2026-12-14T12:00:00Z');
  assert.equal(youtube.parseRelativeDate('vor 8 Std.', now).toISOString(), '2026-12-14T04:00:00.000Z');
  assert.equal(youtube.parseRelativeDate('vor 2 Tagen', now).toISOString(), '2026-12-12T12:00:00.000Z');
  assert.equal(youtube.parseRelativeDate('ohne Angabe', now), null);
});

test('formatDurationFromSeconds erzeugt kurze und lange Formate', () => {
  assert.equal(youtube.formatDurationFromSeconds(634), '10:34');
  assert.equal(youtube.formatDurationFromSeconds(3866), '1:04:26');
  assert.equal(youtube.formatDurationFromSeconds(null), null);
});

test('extractJsonAfter liest ytInitialData aus HTML', () => {
  const html = 'var ytInitialData = {"a":{"b":"}"}};</script>';
  assert.deepEqual(youtube.extractJsonAfter(html, 'var ytInitialData = '), { a: { b: '}' } });
});

test('collectVideos liest Lockup- und Video-Renderer', () => {
  const data = {
    contents: [
      {
        richItemRenderer: {
          content: {
            lockupViewModel: {
              contentId: 'abcdefghijk',
              contentType: 'LOCKUP_CONTENT_TYPE_VIDEO',
              metadata: {
                lockupMetadataViewModel: {
                  title: { content: 'Testvideo' },
                  metadata: {
                    contentMetadataViewModel: {
                      metadataRows: [
                        {
                          metadataParts: [
                            { text: { content: '1.234' }, accessibilityLabel: '1.234 Aufrufe' },
                            { text: { content: 'vor 2 Tagen' }, accessibilityLabel: 'vor 2 Tagen' },
                          ],
                        },
                      ],
                    },
                  },
                },
              },
              contentImage: {
                thumbnailViewModel: {
                  image: { sources: [{ url: 'https://example.org/t.jpg', width: 360 }] },
                  overlays: [
                    { thumbnailBottomOverlayViewModel: { badges: [{ thumbnailBadgeViewModel: { text: '12:34' } }] } },
                  ],
                },
              },
            },
          },
        },
      },
      {
        videoRenderer: {
          videoId: 'lmnopqrstuv',
          title: { runs: [{ text: 'Zweites Video' }] },
          lengthText: { simpleText: '3:21' },
          viewCountText: { simpleText: '99 Aufrufe' },
          publishedTimeText: { simpleText: 'vor 1 Woche' },
        },
      },
    ],
  };

  const videos = youtube.collectVideos(data);
  assert.equal(videos.length, 2);
  assert.equal(videos[0].titel, 'Testvideo');
  assert.equal(videos[0].dauer, '12:34');
  assert.equal(videos[0].aufrufe, 1234);
  assert.equal(videos[1].videoId, 'lmnopqrstuv');
});

test('Fach-Erkennung bevorzugt den Titel', () => {
  assert.equal(
    fachForVideo({
      titel: 'Die Quantenphysik des Universums',
      beschreibung: 'Eine Reise durch Galaxien, Sterne und den Kosmos.',
    }),
    'Physik',
  );
});

test('Regel-Zuordnung nutzt die Knoten des Hauptbaums', () => {
  const nodes = [
    { id: 1, parentId: null, titel: 'Wissenschaft', detailgrad: 0 },
    { id: 10, parentId: 1, titel: 'Physik', detailgrad: 1 },
    { id: 39, parentId: 10, titel: 'Astronomie', detailgrad: 2 },
  ];
  const assignment = ruleAssignment(
    { titel: 'Die Quantenphysik des Universums', beschreibung: 'Teilchen und Relativität' },
    nodes,
  );
  assert.equal(assignment.treeId, 10);
  assert.ok(assignment.confidence >= 0.7);
});

test('Regel-Zuordnung legt fehlende Fächer unter Wissenschaft an', () => {
  const nodes = [
    { id: 1, parentId: null, titel: 'Wissenschaft', detailgrad: 0 },
    { id: 10, parentId: 1, titel: 'Physik', detailgrad: 1 },
  ];
  const assignment = ruleAssignment(
    { titel: 'Klimawandel und Erderwärmung', beschreibung: 'CO2 und Atmosphäre' },
    nodes,
  );
  assert.equal(assignment.treeId, null);
  assert.deepEqual(assignment.newTopic, { parentId: 1, titel: 'Klima & Erde' });
  assert.ok(assignment.confidence >= 0.7);
});

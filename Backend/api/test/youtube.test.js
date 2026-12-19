'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const ai = require('../src/ai');
const youtube = require('../src/youtube');
const {
  fachFor,
  fachForVideo,
  ruleAssignment,
  empfohlenesMindestalterFor,
  normalizeText,
  FACHA_BEGRIFFE,
  DIALOG_LANGUAGE_CODES,
} = require('../src/youtube_import');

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

test('Keyword-Matching nutzt Wortgrenzen (kein Chemie-Treffer durch "nutrition")', () => {
  assert.equal(
    fachFor('20 Min Workout, gute nutrition und transformation'),
    'Sport',
  );
  assert.notEqual(fachFor('gute nutrition und transformation'), 'Chemie');
  assert.equal(
    fachForVideo({
      titel: '10 Min Kettlebell Workout | Sculpt & Shred',
      beschreibung: 'Gesunde Ernährung und nutrition für dein Training.',
    }),
    'Sport',
  );
});

test('Regel-Zuordnung berücksichtigt neue joshua_tree-Knoten', () => {
  const nodes = [
    { id: 1, parentId: null, titel: 'Wissenschaft', detailgrad: 0 },
    { id: 3, parentId: null, titel: 'Handwerk', detailgrad: 0 },
    { id: 74, parentId: 1, titel: 'Sport & Fitness', detailgrad: 1 },
    { id: 80, parentId: 3, titel: 'Basteln & DIY', detailgrad: 1 },
  ];
  const sport = ruleAssignment(
    { titel: '15 Min Calisthenics Workout zu Hause', beschreibung: 'Ohne Geräte.' },
    nodes,
  );
  assert.equal(sport.treeId, 74);
  assert.equal(sport.fach, 'Sport');
  assert.ok(sport.confidence >= 0.7);

  const basteln = ruleAssignment(
    { titel: 'DIY Kerzen gießen und marmorieren', beschreibung: 'Einfache Anleitung.' },
    nodes,
  );
  assert.equal(basteln.treeId, 80);
  assert.equal(basteln.fach, 'Basteln');
});

test('Themenkanal steuert die Schnellauswertung', () => {
  const nodes = [
    { id: 1, parentId: null, titel: 'Wissenschaft', detailgrad: 0 },
    { id: 74, parentId: 1, titel: 'Sport & Fitness', detailgrad: 1 },
  ];
  const assignment = ruleAssignment(
    { titel: '20 Min Full Body Workout', beschreibung: 'Training zu Hause.' },
    nodes,
    { channelName: 'CaliFit Studio' },
  );
  assert.equal(assignment.treeId, 74);
  assert.equal(assignment.fach, 'Sport');
});

test('empfohlenes Mindestalter wird je Fach abgeleitet', () => {
  assert.equal(empfohlenesMindestalterFor('Kinder & Vorschule'), 3);
  assert.equal(empfohlenesMindestalterFor('Basteln & DIY'), 8);
  assert.equal(empfohlenesMindestalterFor('Ernährung & Kochen'), 12);
  assert.equal(empfohlenesMindestalterFor('Sport & Fitness'), 14);
  assert.equal(empfohlenesMindestalterFor('Medizin & Gesundheit'), 14);
  assert.equal(empfohlenesMindestalterFor('Physik'), 10);
});


test('Schnellzuordnung erkennt englische, spanische, polnische und französische Titel', () => {
  assert.equal(
    fachForVideo({
      titel: 'Quantum Physics: Relativity and Gravitational Waves Explained',
      beschreibung: 'Particles, spacetime and the Higgs field.',
    }),
    'Physik',
  );
  assert.equal(
    fachForVideo({
      titel: 'La fotosíntesis y la evolución de las células',
      beschreibung: 'Genética y proteínas en el ecosistema.',
    }),
    'Biologie',
  );
  assert.equal(
    fachForVideo({
      titel: 'Trening siłowy i rozciąganie – całe ciało',
      beschreibung: 'Rozciąganie i kondycja.',
    }),
    'Sport',
  );
  assert.equal(
    fachForVideo({
      titel: 'Recette facile : gâteau au chocolat',
      beschreibung: 'Ingrédients, cuisson et pâtisserie.',
    }),
    'Ernährung',
  );
});

test('Jede Dialogsprache ist in der YouTube-Schnellzuordnung hinterlegt', () => {
  // Neue Dialogsprache = neue ARB-Datei in Projekt/lib/l10n/app_<code>.arb.
  // Dieser Test schlägt fehl, bis die Sprache in DIALOG_LANGUAGE_CODES und
  // FACHA_BEGRIFFE (Keywords je Fach) ergänzt wurde.
  const arbDir = path.resolve(__dirname, '../../../Projekt/lib/l10n');
  const arbLanguages = fs
    .readdirSync(arbDir)
    .map((file) => file.match(/^app_([a-z]{2,3})\.arb$/)?.[1])
    .filter(Boolean)
    .sort();

  assert.deepEqual(
    [...DIALOG_LANGUAGE_CODES].sort(),
    arbLanguages,
    'DIALOG_LANGUAGE_CODES muss mit den ARB-Dialogsprachen übereinstimmen.',
  );

  for (const entry of FACHA_BEGRIFFE) {
    for (const code of arbLanguages) {
      assert.ok(
        Array.isArray(entry.keywords?.[code]) && entry.keywords[code].length > 0,
        `Fach "${entry.fach}" hat keine Keywords für Dialogsprache "${code}".`,
      );
    }
  }
});


test('normalizeText entfernt Diakritika und Sonderbuchstaben', () => {
  assert.equal(normalizeText('Física Matemáticas'), 'fisica matematicas');
  assert.equal(normalizeText('Français — Économie'), 'francais — economie');
  assert.equal(normalizeText('Zażółć gęślą jaźń'), 'zazolc gesla jazn');
  assert.equal(normalizeText('Straße & Öl'), 'strasse & ol');
  assert.equal(normalizeText(null), '');
});

test('Schnellzuordnung erkennt weitere Themen in allen Sprachen', () => {
  const cases = [
    ['Historia de la Segunda Guerra Mundial', 'Geschichte'],
    ['Matematyka: całki i pochodne', 'Mathematik'],
    ['Philosophie : la conscience et la métaphysique', 'Philosophie'],
    ['Medycyna: objawy i diagnoza choroby', 'Medizin'],
    ['Astronomie : trou noir et galaxie', 'Astronomie'],
    ['Bricolage : bougies et savon', 'Basteln'],
    ['Menuiserie : outil et bois', 'Holz'],
    ['Métal : soudure et acier', 'Metall'],
    ['Informatyka: baza danych i algorytm', 'Informatik'],
    ['Économie : inflation et marché', 'Wirtschaft'],
    ['Klimat: zmiana klimatu i ocean', 'Klima'],
    ['Chemistry: periodic table and acid', 'Chemie'],
  ];
  for (const [titel, expected] of cases) {
    assert.equal(fachForVideo({ titel, beschreibung: '' }), expected, titel);
  }
});

test('Themenkanäle werden auch in anderen Sprachen erkannt', () => {
  assert.equal(fachForChannel('Cocina Fácil'), 'Ernährung');
  assert.equal(fachForChannel('Math Antics'), 'Mathematik');
  assert.equal(fachForChannel('Histoire Générale'), 'Geschichte');
  assert.equal(fachForChannel('Kanał Sportowy'), 'Sport');
  assert.equal(fachForChannel('Unbekannter Kanal'), null);
});

test('Regel-Zuordnung ignoriert Akzente und Groß-/Kleinschreibung', () => {
  const nodes = [
    { id: 1, parentId: null, titel: 'Wissenschaft', detailgrad: 0 },
    { id: 10, parentId: 1, titel: 'Physik', detailgrad: 1 },
  ];
  const assignment = ruleAssignment(
    { titel: 'ÉNERGIE ET RELATIVITÉ : PHYSIQUE QUANTIQUE', beschreibung: '' },
    nodes,
  );
  assert.equal(assignment.treeId, 10);
  assert.equal(assignment.fach, 'Physik');
});

test('Regel-Zuordnung liefert ohne Treffer keine Zuordnung', () => {
  const assignment = ruleAssignment(
    { titel: 'Ein völlig unbestimmtes Video ohne Thema', beschreibung: '' },
    [{ id: 1, parentId: null, titel: 'Wissenschaft', detailgrad: 0 }],
  );
  assert.equal(assignment.treeId, null);
  assert.equal(assignment.fach, null);
  assert.equal(assignment.confidence, 0);
  assert.equal(assignment.newTopic, null);
});

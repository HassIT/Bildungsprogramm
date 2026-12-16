'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

const {
  weightFor,
  levelForScore,
  computeKnowledge,
  buildQuestions,
  verifyToken,
  evaluateAnswer,
} = require('../src/challenge');

const nodes = [
  { id: 1, titel: 'Newtonsche Gesetze', beschreibung: 'Einführung in die drei Grundgesetze der Bewegung.', schwierigkeit: 'basis' },
  { id: 2, titel: 'Kovalente Bindungen', beschreibung: 'Erklärvideo zur Elektronenpaarbindung an einfachen Molekülen.', schwierigkeit: 'basis' },
  { id: 3, titel: 'Periodensystem', beschreibung: 'Aufbau der Atome und chemische Bindungsarten.', schwierigkeit: 'fortgeschritten' },
  { id: 4, titel: 'Quantenmechanik', beschreibung: 'Mathematische Beschreibung von Zuständen und Wahrscheinlichkeiten.', schwierigkeit: 'experte' },
  { id: 5, titel: 'Optik', beschreibung: 'Licht, Linsen, Spiegel und optische Phänomene.', schwierigkeit: null },
];

const byId = new Map(nodes.map((node) => [node.id, node]));

test('Schwierigkeitsgewichte und Level-Schwellen', () => {
  assert.equal(weightFor('basis'), 1);
  assert.equal(weightFor('fortgeschritten'), 2);
  assert.equal(weightFor('experte'), 3);
  assert.equal(weightFor(null), 1);
  assert.equal(levelForScore(0).level, 'neu');
  assert.equal(levelForScore(1).level, 'basis');
  assert.equal(levelForScore(6).level, 'fortgeschritten');
  assert.equal(levelForScore(15).level, 'experte');
});

test('Wissenstand wird nach Schwierigkeit, Aufrufen und kapiert gewichtet', () => {
  const knowledge = computeKnowledge([
    { treeId: 1, viewCount: 1, understood: 1, schwierigkeit: 'basis' }, // 1*1 + 1 = 2
    { treeId: 3, viewCount: 2, understood: 0, schwierigkeit: 'fortgeschritten' }, // 2*2 = 4
    { treeId: 4, viewCount: 9, understood: 1, schwierigkeit: 'experte' }, // 3*3 + 3 = 12
    { treeId: 5, viewCount: 1, understood: 0, schwierigkeit: null }, // 1
  ]);

  assert.equal(knowledge.score, 19);
  assert.equal(knowledge.level, 'experte');
  assert.equal(knowledge.visitedCount, 4);
  assert.equal(knowledge.understoodCount, 2);
  assert.deepEqual(knowledge.difficultyCounts, {
    basis: 1,
    fortgeschritten: 1,
    experte: 1,
    unbekannt: 1,
  });
});

test('Fragen werden aus besuchten Knoten erzeugt und serverseitig geprüft', () => {
  const accessed = [
    { ...nodes[0], treeId: 1, viewCount: 2, understood: 0 },
    { ...nodes[1], treeId: 2, viewCount: 1, understood: 1 },
  ];
  const knowledge = computeKnowledge(accessed);
  const questions = buildQuestions({
    accessed,
    allNodes: nodes,
    knowledge,
    count: 2,
    random: () => 0.42,
  });

  assert.equal(questions.length, 2);
  for (const question of questions) {
    assert.equal(question.options.length, 4);
    assert.equal(new Set(question.options.map((o) => o.text)).size, 4);
    const payload = verifyToken(question.id);
    assert.ok(payload);
    assert.ok(payload.nid === 1 || payload.nid === 2);

    const correctOption = question.options.find((o) => o.id === payload.c);
    const node = byId.get(payload.nid);
    const expectedText = payload.q === 'description-to-title'
      ? node.titel
      : node.beschreibung;
    assert.equal(correctOption.text, expectedText);

    const result = evaluateAnswer({
      token: question.id,
      optionId: payload.c,
      nodesById: byId,
    });
    assert.equal(result.correct, true);
    assert.equal(result.nodeId, node.id);
    assert.equal(result.correctOptionId, payload.c);
    assert.match(result.explanation, new RegExp(node.titel.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')));

    const wrongOption = question.options.find((o) => o.id !== payload.c);
    const wrongResult = evaluateAnswer({
      token: question.id,
      optionId: wrongOption.id,
      nodesById: byId,
    });
    assert.equal(wrongResult.correct, false);
  }
});

test('Fragen richten sich bevorzugt nach dem Wissenstand', () => {
  const accessed = [
    { ...nodes[3], treeId: 4, viewCount: 1, understood: 0 }, // experte
    { ...nodes[0], treeId: 1, viewCount: 1, understood: 0 }, // basis
  ];
  const basisKnowledge = { level: 'basis' };
  const basisQuestions = buildQuestions({
    accessed,
    allNodes: nodes,
    knowledge: basisKnowledge,
    count: 1,
    random: () => 0.1,
  });
  assert.equal(verifyToken(basisQuestions[0].id).nid, 1);

  const expertQuestions = buildQuestions({
    accessed,
    allNodes: nodes,
    knowledge: { level: 'experte' },
    count: 1,
    random: () => 0.1,
  });
  assert.equal(verifyToken(expertQuestions[0].id).nid, 4);
});

test('Ohne besuchte Knoten gibt es keine Fragen', () => {
  assert.deepEqual(
    buildQuestions({ accessed: [], allNodes: nodes, knowledge: { level: 'neu' } }),
    [],
  );
});

test('Quiz-Token läuft nach 24 Stunden ab', () => {
  const now = Date.UTC(2026, 11, 16, 12, 0, 0);
  const accessed = [{ ...nodes[0], treeId: 1, viewCount: 1, understood: 0 }];
  const question = buildQuestions({
    accessed,
    allNodes: nodes,
    knowledge: { level: 'basis' },
    count: 1,
    now: () => now,
  })[0];
  const payload = verifyToken(question.id);
  assert.equal(payload.exp, now + 24 * 60 * 60 * 1000);
  assert.equal(typeof payload.exp, 'number');
});

test('Manipulierte oder fremde Quiz-Token werden abgelehnt', () => {
  const accessed = [{ ...nodes[0], treeId: 1, viewCount: 1, understood: 0 }];
  const question = buildQuestions({
    accessed,
    allNodes: nodes,
    knowledge: { level: 'basis' },
    count: 1,
    random: () => 0.3,
  })[0];
  const [body, signature] = question.id.split('.');
  const forged = `${body}.${signature.slice(0, -2)}xx`;
  assert.equal(verifyToken(forged), null);
  assert.equal(verifyToken('nur-müll'), null);
  assert.equal(
    evaluateAnswer({ token: forged, optionId: 'A', nodesById: byId }).error,
    'invalid_token',
  );
});

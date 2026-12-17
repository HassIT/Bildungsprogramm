#!/usr/bin/env node
'use strict';

/**
 * Wertet alle bereits importierten YouTube-Kanal-Videos mit der regelbasierten
 * Schnellauswertung neu aus (inkl. empfohlenem Mindestalter).
 *
 * Verwendung (aus Backend/):
 *   DB_HOST=127.0.0.1 node scripts/reanalyze-youtube.js
 *   DB_HOST=127.0.0.1 node scripts/reanalyze-youtube.js --dry-run
 */

const path = require('path');
const db = require(path.join(__dirname, '..', 'api', 'src', 'db'));
const {
  loadTreeNodes,
  ruleAssignment,
  applyAssignment,
} = require(path.join(__dirname, '..', 'api', 'src', 'youtube_import'));

const DRY_RUN = process.argv.includes('--dry-run');

async function main() {
  const nodes = await loadTreeNodes();
  const nodeCache = new Map();
  const videos = await db.query(
    `SELECT v.*, c.kanal_name AS kanal_name
     FROM youtube_channel_videos v
     LEFT JOIN youtube_channels c ON c.id = v.kanal_id
     ORDER BY v.id`,
  );

  const perTopic = new Map();
  const perAge = new Map();
  let assigned = 0;
  let review = 0;
  let changed = 0;

  for (const video of videos) {
    const assignment = ruleAssignment(video, nodes, {
      channelName: video.kanal_name || video.kanal,
    });

    if (DRY_RUN) {
      const outcome = assignment.confidence >= 0.7
        ? { status: 'assigned', treeId: assignment.treeId }
        : { status: 'review', treeId: null };
      if (outcome.status === 'assigned') assigned++;
      else review++;
      continue;
    }

    const outcome = await applyAssignment(video, assignment, nodes, nodeCache, video.kanal_name || video.kanal);
    if (outcome.status === 'assigned') assigned++;
    else review++;
    if (outcome.treeId !== video.assigned_tree_id || outcome.status !== video.analyse_status) {
      changed++;
    }

    const topic = assignment.fach || '(keins)';
    perTopic.set(topic, (perTopic.get(topic) || 0) + 1);
    perAge.set(outcome.mindestalter, (perAge.get(outcome.mindestalter) || 0) + 1);
  }

  console.log(`Videos gesamt: ${videos.length}`);
  if (DRY_RUN) {
    console.log(`(Dry-Run) würde zugeordnet: ${assigned}, zur Prüfung: ${review}`);
  } else {
    console.log(`Neu zugeordnet: ${assigned}, zur Prüfung: ${review}, geändert: ${changed}`);
    console.log('Themen:', Object.fromEntries([...perTopic.entries()].sort((a, b) => b[1] - a[1])));
    console.log('Mindestalter:', Object.fromEntries([...perAge.entries()].sort((a, b) => a[0] - b[0])));
  }
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await db.close();
  });

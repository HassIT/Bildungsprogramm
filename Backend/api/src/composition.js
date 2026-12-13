'use strict';

/**
 * Baut aus Prompt und Referenzmaterial eine HyperFrames-Komposition.
 *
 * Die Komposition ist eine reine HTML-Seite mit GSAP-Timeline. HyperFrames
 * rendert sie deterministisch Bild für Bild zu einem MP4.
 */

const WIDTH = 1920;
const HEIGHT = 1080;

function escapeHtml(value) {
  return String(value || '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function chunkText(text, maxChars = 230) {
  const paragraphs = String(text || '')
    .split(/\n{2,}/)
    .map((part) => part.replace(/\s+/g, ' ').trim())
    .filter(Boolean);

  const chunks = [];
  for (const paragraph of paragraphs) {
    const sentences = paragraph.match(/[^.!?]+[.!?]+|[^.!?]+$/g) || [paragraph];
    let current = '';
    for (const sentence of sentences) {
      const next = current ? `${current} ${sentence.trim()}` : sentence.trim();
      if (next.length > maxChars && current) {
        chunks.push(current);
        current = sentence.trim();
      } else {
        current = next;
      }
    }
    if (current) chunks.push(current);
  }
  return chunks.length ? chunks : [String(text || '').trim()];
}

function clamp(value, min, max) {
  return Math.min(Math.max(value, min), max);
}

/**
 * @param {object} input
 * @param {string} input.prompt
 * @param {string} input.titel
 * @param {Array<{typ:string, pfad:string, name:string, mime?:string}>} input.images
 * @param {{pfad:string, dauer:number, hatTon:boolean}|null} input.video
 * @param {number} input.maxSeconds
 * @param {number|null} input.targetSeconds  Gewünschte Gesamtlänge (optional)
 */
function buildComposition({
  prompt,
  titel,
  images = [],
  video = null,
  maxSeconds = 120,
  targetSeconds = null,
}) {
  const chunks = chunkText(prompt);
  const hasReferences = images.length > 0 || Boolean(video);
  const scenes = [];

  scenes.push({
    kind: 'title',
    label: 'Erklärvideo',
    title: titel || 'Erklärvideo',
    text: '',
    image: images[0]?.assetName || null,
    duration: 4.6,
  });

  const maxContentScenes = 10;
  let contentIndex = 0;
  const usableImages = images.slice(0, maxContentScenes);
  const imageQueue = usableImages.slice(1);

  for (const chunk of chunks.slice(0, maxContentScenes)) {
    const duration = clamp(2.6 + chunk.length / 42, 4.2, 9);
    scenes.push({
      kind: 'text',
      label: `Kapitel ${String(contentIndex + 1).padStart(2, '0')}`,
      title: '',
      text: chunk,
      image: null,
      duration,
    });
    contentIndex += 1;

    if (imageQueue.length) {
      const image = imageQueue.shift();
      scenes.push({
        kind: 'image',
        label: 'Referenz',
        title: '',
        text: '',
        image: image.assetName,
        caption: image.name || '',
        duration: 4.2,
      });
    }
  }

  // Übrige Bilder als eigene Szenen zeigen.
  for (const image of imageQueue) {
    scenes.push({
      kind: 'image',
      label: 'Referenz',
      title: '',
      text: '',
      image: image.assetName,
      caption: image.name || '',
      duration: 4,
    });
  }

  if (video) {
    const limit = targetSeconds ? Math.min(30, targetSeconds / 3) : Math.min(30, maxSeconds / 3);
    const duration = clamp(video.dauer || 8, 3, Math.max(3, limit));
    scenes.push({
      kind: 'video',
      label: 'Referenzvideo',
      title: '',
      text: '',
      image: null,
      video: video.assetName,
      hasAudio: Boolean(video.hatTon),
      duration,
    });
  }

  scenes.push({
    kind: 'outro',
    label: 'Fertig',
    title: titel || 'Erklärvideo',
    text: 'Erstellt mit HyperFrames · aus deinem Prompt',
    image: null,
    duration: 4,
  });

  // Gewünschte Gesamtlänge setzen: Szenen gleichmäßig strecken bzw. kürzen.
  let total = scenes.reduce((sum, scene) => sum + scene.duration, 0);
  const minDuration = 1.4;
  if (targetSeconds && targetSeconds > 0 && Math.abs(total - targetSeconds) > 0.05) {
    const factor = targetSeconds / total;
    for (const scene of scenes) {
      scene.duration = Math.max(minDuration, scene.duration * factor);
    }
    total = scenes.reduce((sum, scene) => sum + scene.duration, 0);

    // Restdifferenz (z. B. durch Mindestdauer) der letzten Szene zuschlagen.
    const diff = targetSeconds - total;
    if (Math.abs(diff) > 0.05 && scenes.length) {
      const last = scenes[scenes.length - 1];
      last.duration = Math.max(minDuration, last.duration + diff);
      total = scenes.reduce((sum, scene) => sum + scene.duration, 0);
    }
  } else if (total > maxSeconds) {
    // Ohne Wunschlänge nur die harte Obergrenze einhalten.
    const factor = maxSeconds / total;
    for (const scene of scenes) {
      scene.duration = Math.max(minDuration, scene.duration * factor);
    }
    total = scenes.reduce((sum, scene) => sum + scene.duration, 0);
  }

  let cursor = 0;
  const timeline = [];
  const htmlScenes = [];
  let textSceneNumber = 0;

  for (let i = 0; i < scenes.length; i += 1) {
    const scene = scenes[i];
    const start = cursor;
    const end = start + scene.duration;
    cursor = end;

    const id = `scene-${i}`;
    const common = `class="clip scene scene-${scene.kind}" id="${id}" data-start="${start.toFixed(2)}" data-duration="${scene.duration.toFixed(2)}" data-track-index="0"`;

    if (scene.kind === 'title') {
      htmlScenes.push(`
      <section ${common}>
        ${scene.image ? `<img class="bg" src="assets/${escapeHtml(scene.image)}" alt="">` : ''}
        <div class="shade"></div>
        <div class="inner title-inner">
          <div class="brand">Grenzen des Wissens · Erklärvideo</div>
          <h1>${escapeHtml(scene.title)}</h1>
          <div class="rule"></div>
          <p class="sub">${hasReferences ? 'Aus Prompt und Referenzmaterial automatisch erstellt' : 'Aus deinem Prompt automatisch erstellt'}</p>
        </div>
      </section>`);
    } else if (scene.kind === 'text') {
      textSceneNumber += 1;
      htmlScenes.push(`
      <section ${common}>
        <div class="orb orb-a"></div>
        <div class="orb orb-b"></div>
        <div class="inner text-inner">
          <div class="label">${escapeHtml(scene.label)}</div>
          <p class="prose">${escapeHtml(scene.text)}</p>
          <div class="page-no">${String(textSceneNumber).padStart(2, '0')}</div>
        </div>
      </section>`);
    } else if (scene.kind === 'image') {
      htmlScenes.push(`
      <section ${common}>
        <img class="bg kenburns" src="assets/${escapeHtml(scene.image)}" alt="">
        <div class="shade"></div>
        <div class="inner image-inner">
          <div class="label">${escapeHtml(scene.label)}</div>
          ${scene.caption ? `<div class="caption">${escapeHtml(scene.caption)}</div>` : ''}
        </div>
      </section>`);
    } else if (scene.kind === 'video') {
      // Das <video> selbst ist der getimte Clip; das Overlay liegt darüber.
      htmlScenes.push(`
      <video class="clip video-bg" id="${id}-video" src="assets/${escapeHtml(scene.video)}"
             data-start="${start.toFixed(2)}" data-duration="${scene.duration.toFixed(2)}"
             data-track-index="0" ${scene.hasAudio ? 'data-has-audio="true"' : 'muted'} playsinline></video>
      <section class="clip scene scene-video" id="${id}" data-start="${start.toFixed(2)}"
               data-duration="${scene.duration.toFixed(2)}" data-track-index="1">
        <div class="shade"></div>
        <div class="inner image-inner">
          <div class="label">${escapeHtml(scene.label)}</div>
        </div>
      </section>`);
    } else {
      htmlScenes.push(`
      <section ${common}>
        <div class="orb orb-a"></div>
        <div class="inner outro-inner">
          <div class="brand">Danke fürs Zuschauen</div>
          <h2>${escapeHtml(scene.title)}</h2>
          <p class="sub">${escapeHtml(scene.text)}</p>
        </div>
      </section>`);
    }

    timeline.push({
      id,
      kind: scene.kind,
      start,
      duration: scene.duration,
    });
  }

  const totalDuration = cursor;

  const timelineScript = timeline.map((scene) => {
    const lines = [];
    const fadeIn = scene.start + 0.12;
    const fadeOut = Math.max(scene.start + 0.5, scene.start + scene.duration - 0.35);
    lines.push(`  tl.fromTo('#${scene.id} .inner', { opacity: 0, y: 26 }, { opacity: 1, y: 0, duration: 0.55, ease: 'power3.out' }, ${fadeIn.toFixed(2)});`);
    lines.push(`  tl.to('#${scene.id} .inner', { opacity: 0, duration: 0.32, ease: 'power2.in' }, ${fadeOut.toFixed(2)});`);
    if (scene.kind === 'image') {
      lines.push(`  tl.fromTo('#${scene.id} .kenburns', { scale: 1.03 }, { scale: 1.12, duration: ${scene.duration.toFixed(2)}, ease: 'none' }, ${scene.start.toFixed(2)});`);
    }
    return lines.join('\n');
  }).join('\n');

  const html = `<!doctype html>
<html lang="de">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=${WIDTH}, height=${HEIGHT}">
  <script src="assets/gsap.min.js"></script>
  <style>
    :root {
      --ground: #070b16;
      --ink: #f8fafc;
      --muted: #94a3b8;
      --accent: #5eead4;
      --accent-2: #38bdf8;
    }
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body {
      width: ${WIDTH}px; height: ${HEIGHT}px; overflow: hidden;
      background: var(--ground); color: var(--ink);
      font-family: 'DejaVu Sans', 'Segoe UI', sans-serif;
    }
    #root { position: relative; width: 100%; height: 100%; }
    .scene { position: absolute; inset: 0; overflow: hidden; background: var(--ground); }
    .bg { position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; opacity: .55; }
    .shade {
      position: absolute; inset: 0;
      background:
        linear-gradient(90deg, rgba(7,11,22,.94) 0%, rgba(7,11,22,.62) 55%, rgba(7,11,22,.35) 100%),
        linear-gradient(0deg, rgba(7,11,22,.85) 0%, rgba(7,11,22,0) 55%);
    }
    .inner {
      position: absolute; inset: 0;
      display: flex; flex-direction: column; justify-content: center;
      padding: 0 170px; z-index: 3;
    }
    .brand {
      font-size: 27px; letter-spacing: .22em; text-transform: uppercase;
      color: var(--accent); font-weight: 700; margin-bottom: 34px;
    }
    .label {
      font-size: 25px; letter-spacing: .2em; text-transform: uppercase;
      color: var(--accent); font-weight: 700; margin-bottom: 32px;
    }
    h1 { font-size: 92px; line-height: 1.06; font-weight: 800; letter-spacing: -.02em; max-width: 1450px; }
    h2 { font-size: 72px; line-height: 1.12; font-weight: 800; letter-spacing: -.02em; max-width: 1400px; }
    .rule { width: 160px; height: 6px; border-radius: 99px; margin: 38px 0 26px;
      background: linear-gradient(90deg, var(--accent), var(--accent-2)); }
    .sub { font-size: 30px; color: var(--muted); max-width: 1100px; line-height: 1.5; }
    .prose {
      font-size: 50px; line-height: 1.42; font-weight: 500; letter-spacing: -.01em;
      max-width: 1520px; color: #eef2ff;
    }
    .page-no {
      position: absolute; right: 120px; bottom: 86px;
      font-size: 26px; letter-spacing: .18em; color: rgba(226,232,240,.45);
    }
    .image-inner { justify-content: flex-end; padding-bottom: 120px; }
    .caption {
      display: inline-block; align-self: flex-start; margin-top: 18px;
      font-size: 27px; color: #cbd5e1; background: rgba(15,23,42,.72);
      border: 1px solid rgba(94,234,212,.35); border-radius: 999px;
      padding: 14px 26px; max-width: 1100px; white-space: nowrap;
      overflow: hidden; text-overflow: ellipsis;
    }
    .outro-inner { align-items: flex-start; }
    .video-bg {
      position: absolute; inset: 0; width: 100%; height: 100%;
      object-fit: cover; z-index: 0;
    }
    .scene-video { background: #000; }
    .orb { position: absolute; width: 900px; height: 900px; border-radius: 50%; filter: blur(120px); opacity: .22; }
    .orb-a { background: #14b8a6; left: -260px; top: -300px; }
    .orb-b { background: #2563eb; right: -320px; bottom: -360px; }
    #progress {
      position: absolute; left: 0; bottom: 0; height: 7px; width: 100%;
      background: linear-gradient(90deg, var(--accent), var(--accent-2));
      transform-origin: left center; z-index: 10;
    }
  </style>
</head>
<body>
  <div id="root" data-composition-id="main" data-start="0"
       data-duration="${totalDuration.toFixed(2)}" data-width="${WIDTH}" data-height="${HEIGHT}">
    ${htmlScenes.join('\n')}
    <div id="progress"></div>
  </div>
  <script>
    const tl = gsap.timeline({ paused: true });
${timelineScript}
    tl.fromTo('#progress', { scaleX: 0 }, { scaleX: 1, duration: ${totalDuration.toFixed(2)}, ease: 'none' }, 0);
    window.__timelines['main'] = tl;
    tl.seek(0);
  </script>
</body>
</html>
`;

  return { html, totalDuration, scenes };
}

module.exports = { buildComposition, chunkText, escapeHtml, WIDTH, HEIGHT };

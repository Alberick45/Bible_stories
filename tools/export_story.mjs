// Exports the narration/quest data from the web version into Godot's story.json
// Run from repo root: node tools/export_story.mjs
import { scenes } from '../legacy/src/scenes/SceneData.js';
import { CHARACTER_CONFIG, makeCacheKey } from '../legacy/src/scenes/data/shared.js';
import { writeFileSync, readFileSync } from 'node:fs';
import { CHAPTERS as EXTRA, MORIAH, ORDER as FULL_ORDER, INTERLUDES as EXTRA_INTERLUDES, EXTRA_VOICES } from './extra_chapters.mjs';
import './exodus_chapters.mjs';   // Exodus 1-40: registers its chapters, order, interludes and voices into the shared tables above

const strip = (h) => h
  .replace(/<span id="[^"]*">(\d+)<\/span>/g, '$1')
  .replace(/<[^>]+>/g, '')
  .replace(/🎯\s*GOAL\s*/, '')
  .replace(/\bGOD\b/g, 'God').replace(/\bLORD\b/g, 'Lord')
  .trim();

const chapters = {};
const order = [];
for (const s of scenes) {
  if (!chapters[s.chapterId]) { chapters[s.chapterId] = []; order.push(s.chapterId); }
  if (s.type === 'narrative') {
    // KJV prints GOD / LORD in capitals. Shown or spoken that way it reads as "G-O-D": normalise to normal words.
    // Voice file names are keyed on the GOD-fixed original (LORD lines keep their existing recordings).
    const src = s.text.replace(/\bGOD\b/g, 'God');
    chapters[s.chapterId].push({ type: 'narrative', text: src.replace(/\bLORD\b/g, 'Lord'), src, character: s.character || 'Narrator' });
  } else {
    chapters[s.chapterId].push({
      type: 'interactive', action: s.action || '', target: s.target || '',
      count: s.targetCount || 1, instruction: strip(s.instruction || ''),
    });
  }
}
// Extra chapters (Hagar ... Joseph) and the expanded Moriah come from tools/extra_chapters.mjs.
const toBeat = (b) => b.type === 'narrative'
  ? { type: 'narrative', text: b.text.replace(/\bLORD\b/g, 'Lord'), src: b.text.replace(/\bGOD\b/g, 'God'), character: b.character }
  : { type: 'interactive', action: b.action || '', target: b.target || '', count: b.count || 1, instruction: b.instruction.replace(/\bLORD\b/g, 'Lord') };
chapters.moriah = MORIAH.map(toBeat);
for (const [id, beats] of Object.entries(EXTRA)) chapters[id] = beats.map(toBeat);
order.length = 0; order.push(...FULL_ORDER);
const extraCfg = { ...EXTRA_VOICES };
// KJV scripture panel text lives in legacy/src/main.js (SCRIPTURE_TEXTS); extract it without importing the DOM code.
const mainSrc = readFileSync('legacy/src/main.js', 'utf8');
const start = mainSrc.indexOf('const SCRIPTURE_TEXTS = {');
const end = mainSrc.indexOf('\n};', start);
const raw = new Function('return ' + mainSrc.slice(start + 'const SCRIPTURE_TEXTS = '.length, end + 2))();
const decode = (t) => t.replace(/\bGOD\b/g, 'God').replace(/\bLORD\b/g, 'Lord').replace(/&mdash;/g, '—').replace(/&ndash;/g, '–').replace(/&amp;/g, '&').replace(/<[^>]+>/g, '').trim();
const scripture = {};
for (const [id, s] of Object.entries(raw)) {
  const verses = [...s.content.matchAll(/<span class="verse-num">([^<]*)<\/span>([\s\S]*?)<\/p>/g)]
    .map((m) => ({ v: decode(m[1]), t: decode(m[2]) }));
  scripture[id] = { label: decode(s.label), title: decode(s.title).replace(/\(KJV\)/, '').trim() + ' (KJV)', verses };
}
// Interludes: title cards + short narrated bridges shown between chapters.
const interludes = {
  creation: { title: 'In the Beginning', ref: 'Genesis 1', lines: ['Before the first dawn, before time was counted, there was God, and the deep.'] },
  eden: { title: 'The Garden', ref: 'Genesis 2–3', lines: ['From the dust of the ground, and the breath of life, the first man opened his eyes in a garden planted by God.'] },
  cainabel: { title: 'East of Eden', ref: 'Genesis 4', lines: ['Driven from the garden, Adam and Eve worked the ground. Two sons were born to them, and with them, the first offerings.'] },
  noah: { title: 'The Days of Noah', ref: 'Genesis 6–9', lines: ['Generations passed, and Enoch walked with God. But the wickedness of man grew great upon the earth.'] },
  babel: { title: 'The Plain of Shinar', ref: 'Genesis 11', lines: ['After the flood the sons of Noah spread across the earth, and all the earth was of one language.'] },
  abram: { title: 'A Call from Ur', ref: 'Genesis 12, 15', lines: ['From Shem came Terah, and from Terah, Abram, who was told to leave his country for a land that God would show him.'] },
  moriah: { title: 'The Test', ref: 'Genesis 22', lines: ['Years passed. The promised son, Isaac, was born to Sarah in her old age, and he grew.'] },
  bethel: { title: 'A Stone for a Pillow', ref: 'Genesis 28', lines: ['Jacob, son of Isaac, fled toward Haran, and the sun set upon him in a certain place.'] },
};

// Voice file names must match tools/generate_voices.mjs: <cacheKey>.wav
for (const id of order) {
  for (const b of chapters[id]) {
    if (b.type !== 'narrative') continue;
    const key = (b.character || 'Narrator').toLowerCase();
    const cfg = CHARACTER_CONFIG[key] || extraCfg[key] || CHARACTER_CONFIG.narrator;
    b.voice = cfg.voice; b.speed = cfg.speed; b.file = makeCacheKey(b.src, cfg.voice) + '.wav'; delete b.src;
  }
}
for (const id of Object.keys(interludes)) {
  const cfg = CHARACTER_CONFIG.narrator;
  interludes[id].voice = cfg.voice; interludes[id].speed = cfg.speed;
  interludes[id].files = interludes[id].lines.map((l) => makeCacheKey(l, cfg.voice) + '.wav');
}
// Scripture panel for the extra chapters: the narrated verses themselves.
for (const id of Object.keys(EXTRA)) {
  const ref = EXTRA_INTERLUDES[id]?.ref || id;
  scripture[id] = { label: ref, title: ref + ' (KJV)', verses: chapters[id].filter((b) => b.type === 'narrative').map((b, i) => ({ v: String(i + 1), t: b.text })) };
}
Object.assign(interludes, EXTRA_INTERLUDES);
for (const id of Object.keys(EXTRA_INTERLUDES)) {
  const cfg = CHARACTER_CONFIG.narrator;
  interludes[id].voice = cfg.voice; interludes[id].speed = cfg.speed;
  interludes[id].files = interludes[id].lines.map((l) => makeCacheKey(l, cfg.voice) + '.wav');
}
writeFileSync('godot/data/story.json', JSON.stringify({ order, chapters, scripture, interludes }, null, 1));
console.log(order.map((c) => `${c}: ${chapters[c].length}`).join('\n'));

// Exports the narration/quest data from the web version into Godot's story.json
// Run from repo root: node tools/export_story.mjs
import { makeCacheKey } from './voice_key.mjs';
import { writeFileSync, readFileSync } from 'node:fs';
import { CHAPTERS as EXTRA, MORIAH, ORDER as FULL_ORDER, INTERLUDES as EXTRA_INTERLUDES, EXTRA_VOICES } from './extra_chapters.mjs';
import { readdirSync } from 'node:fs';
import { chapters as BOOKS } from './books/lib.mjs';
import './exodus_chapters.mjs';   // Exodus 1-40: registers its chapters, order, interludes and voices into the shared tables above

// Genesis as first written for the web version (the game's original): its scenes, voices and scripture panels.
const { scenes, characters: CHARACTER_CONFIG, scripture: raw } = JSON.parse(readFileSync('tools/data/genesis.json', 'utf8'));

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
// Abraham walks up the mountain himself before the altar is built.
chapters.moriah.splice(chapters.moriah.findIndex((b) => b.text?.includes('built an altar there')), 0,
  { type: 'interactive', action: 'approach', target: 'mountain', count: 1, instruction: 'Climb Mount Moriah with Isaac to the place God told you of.' });
for (const [id, beats] of Object.entries(EXTRA)) chapters[id] = beats.map(toBeat);
order.length = 0; order.push(...FULL_ORDER);
const extraCfg = { ...EXTRA_VOICES };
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
// The books after Exodus (tools/books/NN_name.mjs, loaded in file-name order) add chapters, their titles, looks and trivia.
for (const f of readdirSync('tools/books').filter((n) => /^\d.*\.mjs$/.test(n)).sort()) await import(`./books/${f}`);
const titles = {}; const looks = {};
const trivia = JSON.parse(readFileSync('godot/data/trivia.json', 'utf8'));
const voices = { ...CHARACTER_CONFIG, ...extraCfg,
  joshua: { voice: 'am_michael', speed: 0.92 }, gideon: { voice: 'am_liam', speed: 0.92 }, samson: { voice: 'am_fenrir', speed: 0.93 },
  saul: { voice: 'am_fenrir', speed: 0.9 }, solomon: { voice: 'am_eric', speed: 0.9 }, goliath: { voice: 'am_fenrir', speed: 0.82 },
  jonathan: { voice: 'am_liam', speed: 0.94 },
  eliphaz: { voice: 'am_eric', speed: 0.86 }, bildad: { voice: 'am_liam', speed: 0.88 }, zophar: { voice: 'am_fenrir', speed: 0.94 }, elihu: { voice: 'am_liam', speed: 0.96 },
  ezra: { voice: 'am_michael', speed: 0.93 }, nehemiah: { voice: 'am_eric', speed: 0.95 },
  david: { voice: 'am_eric', speed: 0.93 }, samuel: { voice: 'am_michael', speed: 0.9 }, elijah: { voice: 'am_fenrir', speed: 0.9 },
  elisha: { voice: 'am_liam', speed: 0.91 }, ruth: { voice: 'af_sky', speed: 0.94 }, naomi: { voice: 'af_nicole', speed: 0.92 },
  hannah: { voice: 'af_sarah', speed: 0.92 }, esther: { voice: 'af_sky', speed: 0.93 }, deborah: { voice: 'af_sarah', speed: 0.94 },
  woman: { voice: 'af_nicole', speed: 0.94 }, king: { voice: 'am_fenrir', speed: 0.9 }, job: { voice: 'am_michael', speed: 0.88 },
  isaiah: { voice: 'am_michael', speed: 0.91 }, jeremiah: { voice: 'am_liam', speed: 0.9 }, ezekiel: { voice: 'am_eric', speed: 0.88 },
  daniel: { voice: 'am_liam', speed: 0.93 }, shadrach: { voice: 'am_eric', speed: 0.95 }, preacher: { voice: 'am_michael', speed: 0.87 },
  hosea: { voice: 'am_liam', speed: 0.9 }, joel: { voice: 'am_eric', speed: 0.93 }, amos: { voice: 'am_fenrir', speed: 0.92 }, obadiah: { voice: 'am_michael', speed: 0.9 },
  jonah: { voice: 'am_liam', speed: 0.95 }, micah: { voice: 'am_eric', speed: 0.9 }, habakkuk: { voice: 'am_michael', speed: 0.92 }, haggai: { voice: 'am_fenrir', speed: 0.92 },
  zechariah: { voice: 'am_liam', speed: 0.9 }, malachi: { voice: 'am_michael', speed: 0.86 },
  jesus: { voice: 'am_michael', speed: 0.84 }, angel: { voice: 'am_echo', speed: 0.9 }, mary: { voice: 'af_bella', speed: 0.93 }, martha: { voice: 'af_bella', speed: 0.95 },
  peter: { voice: 'am_fenrir', speed: 0.93 }, john: { voice: 'am_liam', speed: 0.9 }, thomas: { voice: 'am_eric', speed: 0.92 }, paul: { voice: 'am_eric', speed: 0.94 }, stephen: { voice: 'am_liam', speed: 0.93 }, philip: { voice: 'am_liam', speed: 0.95 }, ananias: { voice: 'am_michael', speed: 0.9 }, james: { voice: 'am_eric', speed: 0.9 }, woman: { voice: 'af_bella', speed: 0.96 }, 'wise man': { voice: 'am_fenrir', speed: 0.9 } };
for (const c of BOOKS) {
  order.push(c.id);
  chapters[c.id] = c.beats.map((b) => {
    if (b.type !== 'narrative') return b;
    const cfg = voices[b.character.toLowerCase()] || CHARACTER_CONFIG.narrator;
    const text = b.text.replace(/\bLORD'S\b/g, "Lord's").replace(/\bGOD\b/g, 'God').replace(/\bLORD\b/g, 'Lord');
    return { ...b, text, voice: cfg.voice, speed: cfg.speed, file: makeCacheKey(text, cfg.voice) + '.ogg' };   // later books are compressed: there is a lot of narration
  });
  const narr = chapters[c.id].filter((b) => b.type === 'narrative');
  titles[c.id] = `${c.title} — ${c.ref}`;
  looks[c.id] = c.look;
  scripture[c.id] = { label: c.ref, title: c.ref + ' (KJV)', verses: narr.map((b) => ({ v: b.ref, t: b.text })) };
  const cfg = CHARACTER_CONFIG.narrator;
  interludes[c.id] = { title: c.title, ref: c.ref, lines: [c.intro], voice: cfg.voice, speed: cfg.speed, files: [makeCacheKey(c.intro, cfg.voice) + '.ogg'] };
  trivia[c.id] = c.trivia;
  writeFileSync(`godot/scripts/chapters/${c.id}.gd`, `extends RefCounted
## ${c.title} (${c.ref}). Generated by tools/export_story.mjs from tools/books/: edit the scene there.

const Stage := preload("res://scripts/stage.gd")
const SCENE := ${JSON.stringify(c.scene)}

var stage := Stage.new()

func build(ch: Node) -> void:
	stage.build(ch, SCENE)

func on_beat(ch: Node, i: int, b: Dictionary) -> void:
	stage.on_beat(ch, i, b)

func on_marker(ch: Node, idx: int) -> void:
	stage.on_marker(ch, idx)

func map_pins(_ch: Node) -> Array:
	return stage.map_pins()
`);
}
writeFileSync('godot/data/trivia.json', JSON.stringify(trivia, null, 1));
writeFileSync('godot/data/story.json', JSON.stringify({ order, chapters, scripture, interludes, titles, looks }, null, 1));
const release = JSON.parse(readFileSync('godot/data/release.json', 'utf8'));
release.released = order.slice();
writeFileSync('godot/data/release.json', JSON.stringify(release, null, 2) + '\n');
console.log(order.map((c) => `${c}: ${chapters[c].length}`).join('\n'));

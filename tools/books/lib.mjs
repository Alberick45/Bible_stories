// Helpers for the books after Exodus. Every narration line is pulled from the KJV by reference (tools/data/kjv.json,
// made by tools/extract_kjv.py from KJV-Bible.pdf), so no scripture is ever typed by hand.
import { readFileSync } from 'node:fs';

const KJV = JSON.parse(readFileSync(new URL('../data/kjv.json', import.meta.url), 'utf8'));

export const chapters = [];          // in story order

// Approximate years from creation (the traditional reckoning the game's calendar uses). Chapters in a book step on a little.
const YEARS = { Leviticus: 2514, Numbers: 2514, Deuteronomy: 2553, Joshua: 2553, Judges: 2600, Ruth: 2830, '1 Samuel': 2860, '2 Samuel': 2950,
  '1 Kings': 2990, '2 Kings': 3110, '1 Chronicles': 2970, '2 Chronicles': 3090, Ezra: 3468, Nehemiah: 3560, Esther: 3525, Job: 2200,
  Psalms: 2960, Proverbs: 3000, Ecclesiastes: 3020, 'Song of Solomon': 2995, Isaiah: 3260, Jeremiah: 3400, Lamentations: 3416, Ezekiel: 3410, Daniel: 3400,
  Hosea: 3250, Joel: 3170, Amos: 3220, Obadiah: 3420, Jonah: 3200, Micah: 3270, Nahum: 3350, Habakkuk: 3390, Zephaniah: 3370, Haggai: 3484, Zechariah: 3486, Malachi: 3590,
  Matthew: 4000, Mark: 4030, Luke: 4000, John: 4030,
  Acts: 4033, Romans: 4061, '1 Corinthians': 4060, '2 Corinthians': 4061, Galatians: 4056, Ephesians: 4066, Philippians: 4066, Colossians: 4066,
  '1 Thessalonians': 4055, '2 Thessalonians': 4056, '1 Timothy': 4069, '2 Timothy': 4070, Titus: 4069, Philemon: 4068, Hebrews: 4068, James: 4064,
  '1 Peter': 4068, '2 Peter': 4070, '1 John': 4094, '2 John': 4094, Jude: 4070, Revelation: 4099 };

// "22:28-30,32" -> the verses joined, with "..." where some are skipped.
export function T(book, ref) {
  const [c, spec] = ref.split(':');
  let out = ''; let prev = null;
  for (const part of spec.split(',')) {
    const [a, b = a] = part.split('-').map(Number);
    const text = [];
    for (let v = a; v <= b; v++) {
      const t = KJV[book]?.[c]?.[v];
      if (!t) throw new Error(`missing ${book} ${c}:${v}`);
      // A psalm's printed heading ("A Psalm of David", a Hebrew letter) is not part of the verse to be read aloud.
      text.push(book === 'Psalms' ? t.replace(/^\([^)]*\)\s*/, '').replace(/^[A-Z]{3,}\.\s+(?=[A-Z])/, '') : t);
    }
    // The printers' notes after some letters ("Written to the Romans from Corinthus...") are not part of the verse.
    for (let i = 0; i < text.length; i++) text[i] = text[i].replace(/\s*\(Written [^)]*\)\s*$/, '');
    // Softened for children: John 21:7 explains that Peter was stripped for work.
    for (let i = 0; i < text.length; i++) text[i] = text[i].replace(' (for he was naked,)', '');
    out += (prev !== null && a !== prev + 1 ? ' ... ' : out ? ' ' : '') + text.join(' ');
    prev = b;
  }
  return out;
}

// A scene must only name verses, people and places that exist, and give every task a goal.
function check(id, s, beats) {
  const places = Object.keys(s.places || {}), people = [...Object.keys(s.cast || {}), ...Object.keys(s.beasts || {})];
  const bad = (m) => { throw new Error(`${id}: ${m}`); };
  const known = (k, also = []) => places.includes(k) || people.includes(k) || k === 'peak' || also.includes(k);
  const tasks = beats.filter((b) => b.type === 'interactive').length;
  if ((s.goals || []).length !== tasks) bad(`${tasks} tasks but ${(s.goals || []).length} goals`);
  const actions = [];
  for (const [ref, list] of Object.entries(s.cues || {})) {
    if (!beats.some((b) => b.ref === ref)) bad(`cue for verse ${ref}, which is not a beat`);
    actions.push(...list);
  }
  for (const g of s.goals || []) {
    actions.push(...(g.do || []), ...(g.each || []));
    for (const k of [g.to, ...(g.visit || []), g.get?.[0], g.ring?.[0]]) if (k && !known(k)) bad(`goal names unknown ${k}`);
    if (g.who && !people.includes(g.who)) bad(`goal names unknown person ${g.who}`);
    if (g.act && (!['sling', 'bow', 'strike', 'push', 'wrestle', 'roll', 'haul', 'raise', 'smite', 'build', 'hammer', 'draw', 'lower', 'basket', 'dip'].includes(g.act[0]) || !(people.includes(g.act[1]) || places.includes(g.act[1]) || g.act[1] in (s.beasts || {})))) bad(`bad action goal ${g.act}`);
  }
  for (const action of actions) {
    const [verb, a, b] = action;
    const key = verb === 'throw' ? b : verb === 'fly' || verb === 'put' ? b : a;
    if (['say', 'walk', 'follow', 'do', 'lie', 'rise', 'show', 'hide', 'fall', 'angel', 'fire', 'firefall', 'pillar', 'chariot', 'throw', 'fly', 'put'].includes(verb)
      && !known(key, ['player', 'all', 'angel'])) bad(`${verb} names unknown ${key}`);
    if (verb === 'walk' && !known(b)) bad(`walk goes to unknown ${b}`);
    if (['cast', 'haul'].includes(verb) && !places.includes(a)) bad(`${verb} at unknown place ${a}`);
    if (verb === 'cast') for (const k of [...b, ...(action[3] || [])]) if (!people.includes(k)) bad(`cast names unknown ${k}`);
    if (['lower', 'raise'].includes(verb) && !(people.includes(a) && places.includes(b))) bad(`${verb} names unknown ${a} or ${b}`);
    if (verb === 'bow') { if (!known(a)) bad(`bow toward unknown ${a}`); for (const k of b || []) if (k !== 'player' && !people.includes(k)) bad(`bow spares unknown ${k}`); }
    if (['go', 'toss'].includes(verb) && !places.includes(a)) bad(`${verb} to unknown place ${a}`);
    if (verb === 'weather' && !['clear', 'cloudy', 'rain', 'storm'].includes(a)) bad(`unknown weather ${a}`);
  }
}

// Adds a chapter. `beats` is a list of ['22:28', 'Speaker'] / ['22:1-4'] narration refs and { goal: 'text' } tasks.
// look: { theme, player, shirt, hour, trees, fauna, relief }. `trivia`: [question, right, wrong, wrong, wrong, ref].
export function chapter(id, o) {   // o.scene: the set, in the form scripts/stage.gd reads
  const beats = o.beats.map((b) => b.goal
    ? { type: 'interactive', action: '', target: 'marker', count: 1, instruction: b.goal }
    : { type: 'narrative', ref: b[0], text: T(b[2] || o.book, b[0]), character: b[1] || 'Narrator' });
  check(id, o.scene, beats);
  chapters.push({ id, title: o.title, book: o.book, ref: o.ref, intro: o.intro, look: { date: [o.year || YEARS[o.book], o.month || 1, 10], ...(o.look || {}) }, beats, trivia: o.trivia, scene: o.scene });
}

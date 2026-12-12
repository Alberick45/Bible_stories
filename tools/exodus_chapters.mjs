// Exodus for the Godot port: nine chapters (Exodus 1-40) as story beats, built from the real KJV text in tools/data/kjv_exodus.json
// (extracted from KJV-Bible.pdf by tools/extract_kjv_exodus.mjs, so every line is verbatim scripture; "..." marks skipped verses).
// Merged into story.json by export_story.mjs. See EXODUS.md for the chapter plan, goals and scene notes.
import { readFileSync } from 'node:fs';
import { CHAPTERS, ORDER, INTERLUDES, TITLES, EXTRA_VOICES } from './extra_chapters.mjs';

const KJV = JSON.parse(readFileSync(new URL('./data/kjv_exodus.json', import.meta.url), 'utf8'));

// "3:1-2,4" -> verses 1,2 and 4 of Exodus 3, joined, with "..." where verses were skipped.
function T(ref) {
  const [c, spec] = ref.split(':');
  const parts = spec.split(',').map((s) => s.split('-').map(Number));
  let out = ''; let prevEnd = null;
  for (const [a, b = a] of parts) {
    const text = [];
    for (let v = a; v <= b; v++) {
      if (!KJV[c]?.[v]) throw new Error(`missing Exodus ${c}:${v}`);
      text.push(KJV[c][v]);
    }
    out += (prevEnd !== null && a !== prevEnd + 1 ? ' ... ' : out ? ' ' : '') + text.join(' ');
    prevEnd = b;
  }
  return out;
}
const N = (ref, character = 'Narrator') => ({ type: 'narrative', text: T(ref), character });
const G = (instruction, target = 'marker', count = 1, action = '') => ({ type: 'interactive', action, target, count, instruction });

Object.assign(EXTRA_VOICES, {
  moses: { voice: 'am_michael', speed: 0.9 },
  aaron: { voice: 'am_liam', speed: 0.92 },
  miriam: { voice: 'af_sky', speed: 0.95 },
  people: { voice: 'am_fenrir', speed: 0.92 },
});

export const EXODUS = {
  bondage: [
    N('1:6-8'), N('1:9-10', 'Pharaoh'), N('1:11-14'), N('1:15-16'), N('1:17,20-21'), N('1:22', 'Pharaoh'),
    N('2:1-2'), N('2:3-4'),
    G('Hide the ark of bulrushes among the flags by the river\'s brink, and keep watch over the child.', 'ark'),
    N('2:5-6'), N('2:7-9'), N('2:10'),
    N('2:11-12'), N('2:13-15'),
    G('Flee from Pharaoh across the wilderness to the land of Midian, and rest by the well.', 'well'),
    N('2:16-17'), N('2:18-21'), N('2:22'), N('2:23-25'),
  ],
  bush: [
    N('3:1-2'),
    G('Lead the flock to the backside of the desert and climb Horeb, the mountain of God, to the bush that burns.', 'bush'),
    N('3:3-5'), N('3:6', 'God'), N('3:7-8', 'God'), N('3:10-12', 'God'), N('3:13-14', 'Moses'), N('3:15', 'God'),
    N('4:1-5', 'Moses'), N('4:6-7', 'God'), N('4:10-12', 'Moses'), N('4:13-16', 'God'),
    N('4:18-20'), N('4:27-28'),
    G('Go to meet Aaron in the mount of God, and kiss him.', 'aaron'),
    N('4:29-31'),
  ],
  plagues: [
    N('5:1-2', 'Pharaoh'), N('5:6-9', 'Pharaoh'),
    G('Gather stubble in the fields of Egypt for the bricks that Pharaoh demands (0/3).', 'stubble', 3),
    N('5:10-14'), N('5:15-18'), N('5:22-23', 'Moses'),
    N('7:10-13'), N('7:14-17', 'God'),
    G('Stand by the river and witness the waters turned to blood.', 'river'),
    N('7:20-21'), N('8:1-4', 'God'), N('8:5-7'), N('8:16-19'), N('8:20-24'),
    N('9:1-6', 'God'), N('9:8-11'),
    G('Stretch out your rod over the land and call down the hail, the locusts, and the darkness (0/3).', 'plague', 3),
    N('9:22-26'), N('10:12-15'), N('10:21-23'), N('10:27-29', 'Pharaoh'),
  ],
  passover: [
    N('11:1,4-6', 'God'), N('12:1-3', 'God'), N('12:5-7', 'God'),
    G('Take the lamb and strike the blood on the doorposts of the houses of Israel (0/3).', 'doorpost', 3),
    N('12:11-13', 'God'), N('12:21-23', 'Moses'),
    N('12:29-30'), N('12:31-33', 'Pharaoh'), N('12:37-39'), N('12:40-41'), N('13:21-22'),
    G('Follow the pillar of cloud by day and of fire by night, out of Egypt.', 'pillar'),
  ],
  redsea: [
    N('14:5-9'), N('14:10-12', 'People'), N('14:13-14', 'Moses'), N('14:15-16', 'God'), N('14:19-20'),
    G('Stretch out your rod over the sea.', 'sea'),
    N('14:21-22'),
    G('Cross the sea upon dry ground between the walls of water.', 'cross'),
    N('14:23-25'), N('14:26-28'), N('14:29-31'), N('15:1-2', 'Moses'), N('15:20-21', 'Miriam'),
  ],
  wilderness: [
    N('15:22-25'), N('16:1-3', 'People'), N('16:4', 'God'), N('16:13-15'),
    G('Gather the manna that lies on the ground each morning (0/4).', 'manna', 4),
    N('16:16-18'), N('16:35'), N('17:1-3', 'People'), N('17:5-6', 'God'),
    G('Strike the rock in Horeb with your rod, that the people may drink.', 'rock'),
    N('17:8-11'),
    G('Climb the hill above Rephidim and hold up the rod of God until the going down of the sun.', 'hill'),
    N('17:12-13'), N('17:14-15'),
  ],
  sinai: [
    N('19:1-2'), N('19:3-6', 'God'), N('19:7-8'), N('19:10-13', 'God'), N('19:16-19'),
    G('Go up to the top of Mount Sinai, where the Lord calls you.', 'summit'),
    N('19:20'), N('20:1-3', 'God'), N('20:4-6', 'God'), N('20:7', 'God'), N('20:8-11', 'God'), N('20:12-17', 'God'),
    N('20:18-19'), N('24:3-4'), N('24:7-8'),
    G('Receive the tables of stone, written with the finger of God.', 'tablets'),
    N('24:12', 'God'), N('24:15-18'),
  ],
  calf: [
    N('32:1', 'People'), N('32:2-4', 'Aaron'), N('32:5-6'), N('32:7-8', 'God'), N('32:9-10', 'God'),
    N('32:15-16'), N('32:17-19'),
    G('Cast down the golden calf and grind it to powder (0/1).', 'calf'),
    N('32:20'), N('32:30-32', 'Moses'), N('33:11'), N('33:18-23', 'God'),
    N('34:1-4', 'God'),
    G('Hew two tables of stone like the first and climb Mount Sinai early in the morning.', 'tablets'),
    N('34:5-7'), N('34:28-30'),
  ],
  tabernacle: [
    N('25:1-2,8-9', 'God'), N('25:10-11,22', 'God'), N('25:23-24,31', 'God'), N('31:1-6', 'God'),
    N('35:20-22'),
    G('Bring the offerings, gold and silver, linen and wood, for the sanctuary (0/3).', 'offering', 3),
    N('36:1-2,4-7'),
    G('Assemble the furnishings of the tabernacle: the ark, the table, the lampstand and the altar (0/4).', 'furnishing', 4),
    N('39:42-43'), N('40:1-2,16'), N('40:34-35'), N('40:36-38'),
  ],
};

Object.assign(CHAPTERS, EXODUS);
ORDER.push('bondage', 'bush', 'plagues', 'passover', 'redsea', 'wilderness', 'sinai', 'calf', 'tabernacle');

Object.assign(INTERLUDES, {
  bondage: { title: 'Bondage in Egypt', ref: 'Exodus 1-2', lines: ['Four hundred years passed. The family of Jacob became a nation, and a king arose who did not know Joseph.'] },
  bush: { title: 'The Burning Bush', ref: 'Exodus 3-4', lines: ['Forty years in the wilderness of Midian, and a prince of Egypt had become a shepherd, until a bush began to burn and was not consumed.'] },
  plagues: { title: 'Let My People Go', ref: 'Exodus 5-10', lines: ['Moses and Aaron went in before Pharaoh, and Egypt was about to learn the name of the Lord.'] },
  passover: { title: 'The Night of Passover', ref: 'Exodus 11-13', lines: ['One plague remained, and it would come at midnight.'] },
  redsea: { title: 'The Sea', ref: 'Exodus 14-15', lines: ['Israel was free, and Pharaoh\'s heart was hardened once more. Ahead lay the sea, behind them, the chariots.'] },
  wilderness: { title: 'Bread from Heaven', ref: 'Exodus 15-17', lines: ['Three days in the desert, and the song of the sea was already fading into hunger and thirst.'] },
  sinai: { title: 'The Mountain of God', ref: 'Exodus 19-20, 24', lines: ['In the third month, Israel came to the wilderness of Sinai, and camped before the mountain.'] },
  calf: { title: 'The Golden Calf', ref: 'Exodus 32-34', lines: ['Forty days passed, and Moses did not come down from the mountain.'] },
  tabernacle: { title: 'The Tabernacle', ref: 'Exodus 25-40', lines: ['God would not only give the law: he would dwell among his people, in a tent that they built with their own hands.'] },
});

Object.assign(TITLES, {
  bondage: 'Bondage & the Basket — Exodus 1–2',
  bush: 'The Burning Bush — Exodus 3–4',
  plagues: 'The Plagues of Egypt — Exodus 5–10',
  passover: 'Passover & the Exodus — Exodus 11–13',
  redsea: 'The Red Sea — Exodus 14–15',
  wilderness: 'Manna & the Rock — Exodus 15–17',
  sinai: 'Mount Sinai — Exodus 19–20, 24',
  calf: 'The Golden Calf — Exodus 32–34',
  tabernacle: 'The Tabernacle — Exodus 25–40',
});

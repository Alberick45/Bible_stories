// Ezekiel: the visions a child can picture. The angry and grown-up chapters are passed over.
import { chapter } from './lib.mjs';

chapter('wheels', {
  title: 'Wheels and Wings', book: 'Ezekiel', ref: 'Ezekiel 1–3',
  intro: 'Far from home, among the captives by the river Chebar, Ezekiel saw the heavens open.',
  look: { theme: 'peniel', player: 'elder', shirt: 'e8e2d0', hour: 17 },
  beats: [
    ['1:1', 'Ezekiel'],
    { goal: 'Go down to the river Chebar.' },
    ['1:4', 'Ezekiel'], ['1:5', 'Ezekiel'], ['1:6', 'Ezekiel'], ['1:10', 'Ezekiel'], ['1:16', 'Ezekiel'], ['1:28', 'Ezekiel'],
    { goal: 'Stand upon your feet and come nearer.' },
    ['2:1', 'God'], ['3:1', 'God'], ['3:3', 'Ezekiel'],
    { goal: 'Go and sit among the captives.' },
    ['3:10-11', 'God'], ['3:15', 'Ezekiel'], ['3:17', 'God'],
  ],
  scene: {
    places: { camp: ['camp', -24, 30, { tents: 7, r: 10, label: 'Telabib' }], river: ['well', 10, -6, { label: 'River Chebar' }], glory: ['spot', 16, -34] },
    cast: { c1: ['camp', 'eve', '6a5a6a', { name: 'Captive', off: [3, -3] }], c2: ['camp', 'judah', '5a6a5a', { name: 'Captive', off: [-4, -2] }] },
    crowds: [['camp', 40, 14, 7]],
    start: ['camp', 10, -12],
    goals: [{ to: 'river', off: [0, 5] }, { to: 'glory', off: [0, 12], do: [['chime']] }, { to: 'camp', off: [0, 0] }],
    cues: { '1:4': [['weather', 'storm'], ['pillar', 'glory', true], ['thunder']], '1:5': [['angel', 'glory', 6]], '1:16': [['chariot', 'glory']], '1:28': [['weather', 'cloudy'], ['do', 'player', 'pray']], '3:1': [['put', 'scroll', 'player', 1], ['say', 'player', 'A roll to eat?']], '3:3': [['say', 'player', 'As sweet as honey'], ['weather', 'clear']], '3:15': [['say', 'c1', '...']] },
  },
  trivia: [
    ['By which river was Ezekiel?', 'Chebar', 'Jordan', 'Nile', 'Kishon', 'Ezekiel 1:1'],
    ['How many living creatures did he see?', 'Four', 'Two', 'Seven', 'Twelve', 'Ezekiel 1:5'],
    ['What did Ezekiel eat that was sweet as honey?', 'A roll (a scroll)', 'A fig cake', 'Manna', 'A honeycomb', 'Ezekiel 3:3'],
    ['What did God make Ezekiel?', 'A watchman', 'A king', 'A soldier', 'A builder', 'Ezekiel 3:17'],
  ],
});

chapter('goodshepherd', {
  title: 'I Will Seek My Sheep', book: 'Ezekiel', ref: 'Ezekiel 33–36',
  intro: 'The shepherds of Israel had looked after only themselves. So God said he would look after the sheep himself.',
  look: { theme: 'bethel', player: 'youth', shirt: '8a6a3a', hour: 9 },
  beats: [
    ['33:11', 'God'], ['34:11', 'God'], ['34:12', 'God'],
    { goal: 'Search for the scattered sheep (0/5).' },
    ['34:15', 'God'], ['34:16', 'God'],
    { goal: 'Lead the flock to the good pasture.' },
    ['34:23', 'God'], ['34:26', 'God'], ['36:24', 'God'], ['36:25', 'God'], ['36:26', 'God'],
    { goal: 'Wash at the clean water.' },
    ['36:35', 'God'],
  ],
  scene: {
    places: { fold: ['tent', 0, 30, { label: 'The fold' }], a: ['rock', -38, 8], b: ['rock', 38, 4], c: ['tree', -24, -32], d: ['tree', 28, -30], e: ['cave', 0, -46], pasture: ['field', -6, -8, { n: 18, label: 'Good pasture' }], water: ['well', 24, 18, { label: 'Clean water' }] },
    beasts: { s1: ['sheep', 'a', { off: [0, 5] }], s2: ['sheep', 'b', { off: [0, 5] }], s3: ['sheep', 'c', { off: [0, 5] }], s4: ['sheep', 'd', { off: [0, 5] }], s5: ['sheep', 'e', { off: [0, 6], size: 0.6 }] },
    start: ['fold', 0, -6],
    goals: [{ visit: ['a', 'b', 'c', 'd', 'e'], off: [0, 6], each: [['chime']], do: [['follow', 's1'], ['follow', 's2'], ['follow', 's3'], ['follow', 's4'], ['follow', 's5']] }, { to: 'pasture', off: [0, 4] }, { to: 'water', off: [0, 3], do: [['chime']] }],
    cues: { '34:12': [['weather', 'cloudy']], '34:16': [['say', 'player', 'There you are, little one']], '34:26': [['weather', 'rain']], '36:24': [['weather', 'clear']], '36:26': [['chime'], ['say', 'player', 'A new heart!']] },
  },
  trivia: [
    ['Who said he would search for the sheep himself?', 'God', 'The king', 'The priests', 'The captain', 'Ezekiel 34:11'],
    ['I will seek that which was...', 'lost', 'fattest', 'sold', 'counted', 'Ezekiel 34:16'],
    ['There shall be showers of...', 'blessing', 'stones', 'sand', 'leaves', 'Ezekiel 34:26'],
    ['I will take away the stony heart and give you an heart of...', 'flesh', 'gold', 'wood', 'iron', 'Ezekiel 36:26'],
  ],
});

chapter('drybones', {
  title: 'The Valley of Dry Bones', book: 'Ezekiel', ref: 'Ezekiel 37',
  intro: 'God set Ezekiel down in a valley full of old, dry bones, and asked him a question.',
  look: { theme: 'hagar', player: 'elder', shirt: 'e8e2d0', hour: 16 },
  beats: [
    ['37:1', 'Ezekiel'], ['37:2', 'Ezekiel'],
    { goal: 'Walk round about the valley (0/4).' },
    ['37:3', 'Ezekiel'], ['37:4', 'God'], ['37:5', 'God'], ['37:7', 'Ezekiel'], ['37:8', 'Ezekiel'], ['37:9', 'God'],
    { goal: 'Call to the four winds (0/4).' },
    { goal: 'Lift your hands and call the breath to come!' }, ['37:10', 'Ezekiel'], ['37:11', 'God'], ['37:14', 'God'], ['37:27', 'God'],
  ],
  scene: {
    places: { mid: ['spot', 0, -10, { label: 'The valley' }], n: ['rock', 0, -44], e: ['rock', 36, -10], s: ['rock', 0, 26], w: ['rock', -36, -10] },
    cast: { a: ['mid', 'judah', '6a5a4a', { off: [-5, -3], hidden: true }], b: ['mid', 'builder', '4a5a6a', { off: [0, -5], hidden: true }], c: ['mid', 'eve', '7a4a5a', { off: [5, -3], hidden: true }], d: ['mid', 'youth', '5a6a4a', { off: [-8, 1], hidden: true }], e: ['mid', 'nimrod', '6a4a3a', { off: [8, 1], hidden: true }], f: ['mid', 'eve', '3a6a6a', { off: [0, -9], hidden: true }] },
    start: ['mid', 0, 16],
    goals: [{ visit: ['n', 'e', 's', 'w'], off: [0, 5] }, { visit: ['n', 'e', 's', 'w'], off: [0, 5], each: [['chime']] }, { act: ['raise', 'mid'] }],
    cues: { '37:1': [['put', 'arrow', 'mid', 5], ['weather', 'cloudy']], '37:3': [['say', 'player', 'Lord, thou knowest']], '37:7': [['quake'], ['thunder']], '37:8': [['show', 'all'], ['lie', 'all']], '37:9': [['weather', 'storm']], '37:10': [['rise', 'all'], ['weather', 'clear'], ['chime'], ['do', 'all', 'jump']], '37:14': [['say', 'a', 'We are alive!']] },
  },
  trivia: [
    ['What filled the valley?', 'Dry bones', 'Flowers', 'Water', 'Soldiers', 'Ezekiel 37:1-2'],
    ['Can these bones live? Ezekiel answered...', 'O Lord God, thou knowest', 'Never', 'Yes, today', 'I do not care', 'Ezekiel 37:3'],
    ['What did he call to come and breathe on them?', 'The four winds', 'The rain', 'The sun', 'The sea', 'Ezekiel 37:9'],
    ['What did the bones become?', 'An exceeding great army, alive', 'Stones', 'Trees', 'Sand', 'Ezekiel 37:10'],
  ],
});

chapter('river', {
  title: 'The River of Life', book: 'Ezekiel', ref: 'Ezekiel 47–48',
  intro: 'In a last vision, a little stream ran out from the house of God, and grew deeper and deeper.',
  look: { theme: 'eden', player: 'elder', shirt: 'e8e2d0', hour: 8 },
  beats: [
    ['47:1', 'Ezekiel'],
    { goal: 'Go to the door of the house.' },
    ['47:3', 'Ezekiel'], ['47:4', 'Ezekiel'], ['47:5', 'Ezekiel'],
    { goal: 'Follow the river further and further.' },
    ['47:7', 'Ezekiel'], ['47:9', 'Angel'], ['47:12', 'Angel'],
    { goal: 'Pick fruit from the trees on the bank (0/6).' },
    ['48:35', 'Ezekiel'],
  ],
  scene: {
    places: { house: ['temple', 0, -38, { label: 'The house', gap: 28 }], door: ['spot', 0, -24], far: ['well', 28, 24, { label: 'Deep waters' }], t1: ['tree', 18, 8, { size: 1.2 }], t2: ['tree', 38, 8, { size: 1.3, label: 'Trees for food' }], t3: ['tree', 12, 34, { size: 1.1 }] },
    cast: { man: ['door', 'youth', 'f0ead8', { name: 'The man with the line', off: [3, 2] }] },
    beasts: { deer: ['deer', 't3'], dove: ['dove', 't1'] },
    start: ['door', -4, 20],
    goals: [{ to: 'door', off: [0, 2] }, { to: 'far', off: [0, 5], do: [['walk', 'man', 'far', 3, 4]] }, { get: ['t2', 6, 'fruit', 6] }],
    cues: { '47:1': [['weather', 'clear']], '47:3': [['say', 'man', 'A thousand cubits']], '47:5': [['say', 'player', 'Waters to swim in!']], '47:9': [['chime']], '48:35': [['angel', 'house', 9], ['chime']] },
  },
  trivia: [
    ['Where did the waters come from?', 'From under the house', 'From a cloud', 'From a rock in Egypt', 'From the sea', 'Ezekiel 47:1'],
    ['How deep were the waters at the first measure?', 'To the ankles', 'Over his head', 'To the knees', 'To the neck', 'Ezekiel 47:3'],
    ['What grew on both banks of the river?', 'Trees with fruit for food', 'Thorns', 'Only reeds', 'Nothing', 'Ezekiel 47:12'],
    ['What is the name of the city?', 'The Lord is there', 'The New Babylon', 'The City of David', 'The Gate of Heaven', 'Ezekiel 48:35'],
  ],
});

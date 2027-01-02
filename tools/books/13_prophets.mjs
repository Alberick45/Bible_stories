// Hosea to Malachi, the twelve smaller books of the prophets. Told for children: God's patient love, his call to be fair and
// kind, and his promise of a King. Hard passages about judgement and Hosea's marriage are left out.
import { chapter } from './lib.mjs';

const LOOK = { theme: 'rebekah', player: 'elder', shirt: '7a5a3a', hour: 10 };

chapter('hosea', {
  title: 'Cords of Love', book: 'Hosea', ref: 'Hosea 11 and 14',
  intro: 'God’s people kept wandering away. Through Hosea, God spoke like a father who taught his little child to walk.',
  look: { ...LOOK, player: 'youth', theme: 'eden' },
  beats: [
    ['11:1'], ['11:3', 'God'], ['11:4', 'God'],
    { goal: 'Walk with the little child to the garden.' },
    ['14:1'], ['14:2'], ['14:4', 'God'],
    { goal: 'Gather fruit in the garden (0/4).' },
    ['14:5-6', 'God'], ['14:7', 'God'], ['14:9'],
  ],
  scene: {
    places: { home: ['village', -28, 26, { n: 7, label: 'Israel' }], garden: ['vineyard', 26, -18, { label: 'The garden' }], tree: ['tree', 6, -34, { size: 1.6, label: 'A shady tree' }] },
    cast: { child: ['home', 'youth', '3a7a9a', { name: 'Little child', off: [10, -8], size: 0.6, follow: true }], dad: ['home', 'builder', '6a5a3a', { name: 'Father', off: [12, -9] }] },
    start: ['home', 12, -10],
    goals: [{ to: 'garden', off: [0, 6] }, { get: ['garden', 4, 'fruit', 6] }],
    cues: { '11:3': [['say', 'dad', 'One step, and another!'], ['do', 'child', 'wave']], '14:1': [['say', 'player', 'Come back to the Lord']], '14:2': [['do', 'player', 'pray']], '14:4': [['weather', 'rain'], ['chime']], '14:5-6': [['weather', 'clear'], ['chime']] },
  },
  trivia: [
    ['God taught his people to go, taking them by their...', 'arms', 'ears', 'coats', 'sandals', 'Hosea 11:3'],
    ['God drew his people with cords of...', 'love', 'gold', 'iron', 'wool', 'Hosea 11:4'],
    ['God said he would be to Israel as the...', 'dew', 'storm', 'desert', 'night', 'Hosea 14:5'],
    ['Who was called out of Egypt as God’s son?', 'Israel', 'Pharaoh', 'Moab', 'Babylon', 'Hosea 11:1'],
  ],
});

chapter('joel', {
  title: 'The Years the Locusts Ate', book: 'Joel', ref: 'Joel 1–2',
  intro: 'Locusts had eaten every field. Joel called everyone, young and old, to turn back to God.',
  look: { ...LOOK, theme: 'sodom', set: { water: false, trees: 24 } },
  beats: [
    ['1:1'], ['1:3'], ['1:4'],
    { goal: 'Sound the trumpet in Zion.' },
    ['2:12'], ['2:13', 'Joel'], ['2:21'], ['2:23'],
    { goal: 'Gather in the new harvest (0/6).' },
    ['2:25', 'God'], ['2:26', 'God'], ['2:28', 'God'],
  ],
  scene: {
    places: { town: ['village', -30, 24, { n: 8, label: 'Zion' }], field: ['field', 22, -12, { label: 'The fields' }], hill: ['spot', -4, -30, { label: 'The hill' }] },
    cast: { farmer: ['field', 'builder', '6a5a3a', { name: 'Farmer', off: [-4, 3] }] },
    crowds: [['town', 60, 12, 4]],
    start: ['town', 12, -8],
    goals: [{ get: ['hill', 1, 'horn', 3] }, { get: ['field', 6, 'grain', 8] }],
    cues: { '1:4': [['say', 'farmer', 'Nothing is left!'], ['weather', 'cloudy']], '2:13': [['do', 'all', 'pray']], '2:21': [['weather', 'clear'], ['say', 'player', 'Fear not!']], '2:23': [['weather', 'rain']], '2:25': [['weather', 'clear'], ['chime']], '2:28': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['What had eaten up the fields?', 'Locusts and worms', 'Sheep', 'Ravens', 'Foxes', 'Joel 1:4'],
    ['Joel said, rend your heart and not your...', 'garments', 'nets', 'tents', 'scrolls', 'Joel 2:13'],
    ['God promised to restore the years that the... hath eaten', 'locust', 'lion', 'fire', 'flood', 'Joel 2:25'],
    ['Who would see visions?', 'Your young men', 'Only kings', 'Only priests', 'No one', 'Joel 2:28'],
  ],
});

chapter('amos', {
  title: 'The Shepherd Who Spoke Up', book: 'Amos', ref: 'Amos 5 and 7',
  intro: 'Amos was a herdsman, not a prince. God sent him from his flock to tell the people to be fair.',
  look: { ...LOOK, hour: 9 },
  beats: [
    ['1:1'], ['7:14'], ['7:15', 'Amos'],
    { goal: 'Look after your flock one last time (0/3).' },
    ['7:7'], ['7:8'], ['5:14', 'Amos'], ['5:15', 'Amos'],
    { goal: 'Go up to Bethel and speak.' },
    ['5:24', 'God'], ['8:11', 'God'], ['9:13', 'God'], ['9:14', 'God'],
  ],
  scene: {
    places: { f1: ['field', -34, 26, { label: 'Tekoa' }], f2: ['spot', -44, -6], f3: ['spot', -10, 40], line: ['wall', 0, -6, { r: 6, houses: 0, col: 'a89060', gap: 18 }], bethel: ['town', 30, -34, { n: 9, label: 'Bethel', gap: 34 }] },
    cast: { priest: ['bethel', 'elder', '7a2a6a', { name: 'Amaziah', off: [-4, 14] }] },
    beasts: { s1: ['sheep', 'f1', { off: [3, 2] }], s2: ['sheep', 'f2'], s3: ['sheep', 'f3'] },
    crowds: [['bethel', 50, 10, 3]],
    start: ['f1', 6, 4],
    goals: [{ visit: ['f1', 'f2', 'f3'], off: [0, 3], each: [['chime']] }, { to: 'bethel', off: [-4, 16] }],
    cues: { '7:15': [['say', 'player', 'The Lord took me from the flock']], '7:7': [['thunder']], '5:14': [['say', 'player', 'Seek good, and not evil']], '5:24': [['weather', 'rain'], ['chime']], '9:13': [['weather', 'clear'], ['chime']] },
  },
  trivia: [
    ['What work did Amos do before he was sent?', 'He was a herdman', 'He was a king', 'He was a priest', 'He was a soldier', 'Amos 7:14'],
    ['What did the Lord hold in the vision?', 'A plumbline', 'A sword', 'A lamp', 'A net', 'Amos 7:8'],
    ['Seek good and not...', 'evil', 'food', 'rest', 'gold', 'Amos 5:14'],
    ['Let judgment run down as...', 'waters', 'sand', 'fire', 'leaves', 'Amos 5:24'],
  ],
});

chapter('obadiah', {
  title: 'Do Not Laugh at Your Brother', book: 'Obadiah', ref: 'Obadiah',
  intro: 'Edom lived high in the rocks and felt safe and proud. But Edom had not helped their own relatives in trouble.',
  look: { ...LOOK, theme: 'sodom', set: { water: false, trees: 18, relief: 1.4 } },
  beats: [
    ['1:1'], ['1:3'], ['1:4'],
    { goal: 'Climb to the city in the rocks.' },
    ['1:12'], ['1:15'],
    { goal: 'Share bread with the hungry travellers (0/4).' },
    ['1:17'], ['1:21'],
  ],
  scene: {
    places: { rocks: ['rock', 24, -30, { label: 'The clefts of the rock' }], edom: ['village', 34, -40, { n: 6, label: 'Edom', gap: 26 }], camp: ['camp', -26, 22, { label: 'Travellers' }], zion: ['temple', -20, -40, { label: 'Mount Zion', gap: 30 }] },
    cast: { proud: ['edom', 'cain', '8a2a1a', { name: 'Man of Edom', off: [-8, 8] }], tired: ['camp', 'elder', '6a6a5a', { name: 'Traveller', off: [3, 2] }] },
    start: ['camp', 8, -4],
    goals: [{ to: 'edom', off: [-8, 12] }, { get: ['camp', 4, 'bread', 6] }],
    cues: { '1:3': [['say', 'proud', 'Who shall bring me down?']], '1:4': [['thunder']], '1:12': [['say', 'player', 'Be a brother, not a mocker']], '1:17': [['chime'], ['say', 'tired', 'God will not forget us']], '1:21': [['chime']] },
  },
  trivia: [
    ['What deceived the people of Edom?', 'The pride of their heart', 'A false map', 'A clever fox', 'A dream', 'Obadiah 1:3'],
    ['Though Edom exalted itself as the...', 'eagle', 'lion', 'whale', 'ant', 'Obadiah 1:4'],
    ['As thou hast done, it shall be...', 'done unto thee', 'forgotten', 'praised', 'sold', 'Obadiah 1:15'],
    ['The kingdom shall be...', 'the Lord’s', 'Edom’s', 'the eagle’s', 'nobody’s', 'Obadiah 1:21'],
  ],
});

chapter('jonah_flee', {
  title: 'Jonah Runs Away', book: 'Jonah', ref: 'Jonah 1',
  intro: 'God told Jonah to go to Nineveh. Jonah bought a ticket to go the other way.',
  look: { ...LOOK, hour: 9 },
  beats: [
    ['1:1'], ['1:2', 'God'], ['1:3'],
    { goal: 'You are Jonah. Go down to the ship at Joppa.' },
    ['1:4'], ['1:5'], ['1:6', 'Shipmaster'], ['1:9', 'Jonah'],
    { goal: 'Throw the cargo overboard (0/4).' },
    ['1:12', 'Jonah'], ['1:15'], ['1:17'],
  ],
  scene: {
    places: { joppa: ['village', -24, 14, { n: 7, label: 'Joppa' }], dock: ['spot', 31, 0, { label: 'The harbour' }], ship: ['ship', 46, 0, { label: 'The ship to Tarshish' }], deck: ['ship', 46, 0.1, { hidden: true }], overboard: ['sea', 58, 4], fish: ['fish', 66, 14, { hidden: true }], belly: ['belly', 90, -60, { hidden: true }] },
    cast: { captain: ['ship', 'elder', '2a4a6a', { name: 'Shipmaster', off: [0, -4] }], sailor1: ['ship', 'cain', '8a5a2a', { name: 'Mariner', off: [-1.8, 2] }], sailor2: ['ship', 'builder', '4a6a4a', { name: 'Mariner', off: [1.8, 3] }] },
    start: ['joppa', 14, -6],
    goals: [{ to: 'dock', off: [0, 0], do: [['go', 'ship']] }, { get: ['ship', 4, 'jar', 2.4] }],
    cues: { '1:2': [['say', 'player', 'Not Nineveh!']], '1:4': [['weather', 'storm'], ['thunder'], ['quake']], '1:5': [['do', 'sailor1', 'pray'], ['do', 'sailor2', 'pray']], '1:6': [['say', 'captain', 'Wake up, sleeper!']], '1:9': [['say', 'player', 'I fear the Lord']], '1:12': [['say', 'player', 'Cast me into the sea']], '1:15': [['toss', 'overboard'], ['weather', 'clear']], '1:17': [['chime'], ['swallow', 'fish', 'belly']] },
  },
  trivia: [
    ['Where did God tell Jonah to go?', 'Nineveh', 'Tarshish', 'Joppa', 'Jerusalem', 'Jonah 1:2'],
    ['Where did Jonah try to flee?', 'Unto Tarshish', 'To Egypt', 'To Babylon', 'To Bethel', 'Jonah 1:3'],
    ['What did the Lord send into the sea?', 'A great wind', 'A rainbow', 'A dove', 'Ice', 'Jonah 1:4'],
    ['How long was Jonah in the fish?', 'Three days and three nights', 'One night', 'Forty days', 'Seven days', 'Jonah 1:17'],
  ],
});

chapter('jonah_fish', {
  title: 'Praying Inside the Fish', book: 'Jonah', ref: 'Jonah 2',
  intro: 'It was dark and strange inside the great fish. Jonah did the best thing he could do: he prayed.',
  look: { ...LOOK, hour: 21 },
  beats: [
    ['2:1'], ['2:2', 'Jonah'], ['2:5', 'Jonah'],
    { goal: 'Feel your way through the belly of the fish (0/3).' },
    ['2:7', 'Jonah'], ['2:9', 'Jonah'],
    { goal: 'Kneel and give thanks.' },
    ['2:10'],
  ],
  scene: {
    places: { belly: ['belly', -115, 40], b1: ['mark', -110, 43], b2: ['mark', -120, 38], b3: ['mark', -114, 34], shore: ['spot', -67, 40, { label: 'Dry land' }], coast: ['fish', -82, 40, { hidden: true }] },
    cast: {},
    start: ['belly', 0, 3],
    goals: [{ visit: ['b1', 'b2', 'b3'], off: [0, 0], each: [['chime']] }, { to: 'belly', off: [0, 0], do: [['do', 'player', 'pray']] }],
    cues: { '2:2': [['do', 'player', 'pray']], '2:5': [['quake']], '2:9': [['say', 'player', 'Salvation is of the Lord'], ['chime']], '2:10': [['quake'], ['spit', 'coast', 'shore'], ['chime']] },
  },
  trivia: [
    ['What did Jonah do inside the fish?', 'He prayed unto the Lord', 'He slept all the time', 'He sang to the sailors', 'He fished', 'Jonah 2:1'],
    ['What was wrapped about Jonah’s head?', 'The weeds', 'A turban', 'A net', 'A rope', 'Jonah 2:5'],
    ['Salvation is of...', 'the Lord', 'the sailors', 'the fish', 'the king', 'Jonah 2:9'],
    ['Where did the fish put Jonah?', 'Upon the dry land', 'Back on the ship', 'In Tarshish', 'On a rock in the sea', 'Jonah 2:10'],
  ],
});

chapter('jonah_nineveh', {
  title: 'Nineveh Says Sorry', book: 'Jonah', ref: 'Jonah 3',
  intro: 'God gave Jonah a second chance, and this time Jonah went.',
  look: { ...LOOK, theme: 'sodom', set: { water: false, trees: 22 } },
  beats: [
    ['3:1'], ['3:2', 'God'], ['3:3'],
    { goal: 'Walk into the great city of Nineveh.' },
    ['3:4', 'Jonah'], ['3:5'], ['3:6'],
    { goal: 'Go through the city and warn them (0/3).' },
    ['3:8'], ['3:9', 'King'], ['3:10'],
  ],
  scene: {
    places: { road: ['spot', -10, 40, { label: 'The road' }], nineveh: ['town', 0, -24, { n: 14, label: 'Nineveh', gap: 36 }], palace: ['hall', 34, -18, { label: "The king's house" }], n1: ['spot', -16, -10], n2: ['spot', 14, -6], n3: ['market', 2, -48] },
    cast: { king: ['palace', 'nimrod', '7a2a6a', { name: 'King of Nineveh', crown: true, off: [0, -3] }] },
    crowds: [['nineveh', 140, 16, 5]],
    start: ['road', 0, 4],
    goals: [{ to: 'nineveh', off: [0, 14] }, { visit: ['n1', 'n2', 'n3'], off: [0, 0], each: [['chime']] }],
    cues: { '3:4': [['say', 'player', 'Yet forty days!']], '3:5': [['bow', 'nineveh', ['player']]], '3:6': [['say', 'king', 'I will sit in ashes']], '3:9': [['say', 'king', 'Who can tell?']], '3:10': [['stand'], ['chime']] },
  },
  trivia: [
    ['How big was Nineveh?', 'Three days’ journey', 'One street', 'A small village', 'Forty days’ journey', 'Jonah 3:3'],
    ['What did Jonah cry?', 'Yet forty days', 'Run away today', 'Build a ship', 'Crown a king', 'Jonah 3:4'],
    ['What did the people of Nineveh do?', 'Believed God', 'Laughed', 'Chased Jonah', 'Nothing', 'Jonah 3:5'],
    ['When God saw that they turned, he...', 'did not destroy them', 'sent a flood', 'hid from them', 'sent locusts', 'Jonah 3:10'],
  ],
});

chapter('jonah_gourd', {
  title: 'Jonah and the Plant', book: 'Jonah', ref: 'Jonah 4',
  intro: 'Jonah was cross that God forgave Nineveh. So God taught him a gentle lesson with a plant.',
  look: { ...LOOK, theme: 'sodom', set: { water: false, trees: 14 }, hour: 12 },
  beats: [
    ['4:1'], ['4:2', 'Jonah'], ['4:5'],
    { goal: 'Build yourself a booth (0/5).' },
    ['4:6'], ['4:7'], ['4:8'],
    { goal: 'Look out over the city.' },
    ['4:10', 'God'], ['4:11', 'God'],
  ],
  scene: {
    places: { booth: ['tent', 6, 18, { label: 'The booth', col: '8a7a4a' }], plant: ['tree', 9, 16, { size: 1.1, label: 'The gourd', hidden: true }], wood: ['spot', 24, 26], view: ['spot', 0, -2, { label: 'Looking over the city' }], nineveh: ['town', 0, -46, { n: 12, label: 'Nineveh', gap: 36 }] },
    cast: {},
    start: ['booth', -4, 4],
    goals: [{ get: ['wood', 5, 'wood', 6] }, { to: 'view', off: [0, 0] }],
    cues: { '4:2': [['say', 'player', 'I knew you would forgive them']], '4:6': [['show', 'plant'], ['chime']], '4:7': [['hide', 'plant']], '4:8': [['say', 'player', 'It is so hot!']], '4:11': [['chime'], ['do', 'player', 'pray']] },
  },
  trivia: [
    ['Jonah knew that God is gracious and...', 'merciful', 'hasty', 'forgetful', 'far away', 'Jonah 4:2'],
    ['What did God prepare to shade Jonah?', 'A gourd', 'A cloud', 'A cave', 'A palace', 'Jonah 4:6'],
    ['What damaged the gourd?', 'A worm', 'A goat', 'A fire', 'An axe', 'Jonah 4:7'],
    ['Whom did God care about?', 'The great city Nineveh', 'Only Jonah', 'Only the plant', 'Only the sailors', 'Jonah 4:11'],
  ],
});

chapter('micah', {
  title: 'What Does the Lord Require?', book: 'Micah', ref: 'Micah 4–7',
  intro: 'Micah spoke of a day without war, of a ruler from little Bethlehem, and of what God really wants from us.',
  look: { ...LOOK, theme: 'eden' },
  beats: [
    ['4:2'], ['4:3'], ['4:4'],
    { goal: 'Sit under the vine and the fig tree.' },
    ['5:2', 'God'], ['5:4'],
    { goal: 'Go to Bethlehem.' },
    ['6:8', 'Micah'], ['7:7', 'Micah'], ['7:18', 'Micah'],
  ],
  scene: {
    places: { vine: ['vineyard', -26, -6, { label: 'Vine and fig tree' }], fig: ['tree', -22, -10, { size: 1.5 }], mount: ['temple', 0, -44, { label: 'The house of the Lord', gap: 30 }], bethlehem: ['village', 30, 22, { n: 6, label: 'Bethlehem' }] },
    cast: { friend: ['vine', 'youth', '3a6a8a', { name: 'Neighbour', off: [3, 3] }] },
    start: ['vine', 14, 14],
    goals: [{ to: 'vine', off: [0, 3] }, { to: 'bethlehem', off: [-8, -8] }],
    cues: { '4:3': [['chime']], '4:4': [['say', 'friend', 'Nobody is afraid']], '5:2': [['chime']], '6:8': [['say', 'player', 'Do justly, love mercy']], '7:7': [['do', 'player', 'pray']] },
  },
  trivia: [
    ['They shall beat their swords into...', 'plowshares', 'crowns', 'trumpets', 'gates', 'Micah 4:3'],
    ['Out of which town would the ruler come?', 'Bethlehem', 'Babylon', 'Nineveh', 'Jericho', 'Micah 5:2'],
    ['Do justly, love mercy, and walk... with thy God', 'humbly', 'quickly', 'proudly', 'alone', 'Micah 6:8'],
    ['Under what shall every man sit?', 'His vine and his fig tree', 'A palm and a well', 'A tent and a fire', 'A wall and a tower', 'Micah 4:4'],
  ],
});

chapter('nahum', {
  title: 'The Lord Is Good', book: 'Nahum', ref: 'Nahum 1',
  intro: 'Cruel armies frightened God’s people. Nahum reminded them who is really strong, and really good.',
  look: { ...LOOK, hour: 16 },
  beats: [
    ['1:1'], ['1:3'], ['1:5'],
    { goal: 'Take shelter in the strong city.' },
    ['1:7', 'Nahum'], ['1:13', 'God'],
    { goal: 'Run up the mountain road with good news.' },
    ['1:15', 'Nahum'],
  ],
  scene: {
    places: { home: ['village', -32, 24, { n: 6, label: 'Judah' }], city: ['town', 24, -20, { n: 9, label: 'The strong city', gap: 34 }], hill: ['spot', -26, -34, { label: 'The mountains' }] },
    cast: { mum: ['home', 'eve', '8a4a6a', { name: 'Mother', off: [10, -6], follow: true }] },
    crowds: [['city', 50, 10, 3]],
    start: ['home', 12, -8],
    goals: [{ to: 'city', off: [-4, 14] }, { to: 'hill', off: [0, 0] }],
    cues: { '1:3': [['weather', 'storm'], ['thunder']], '1:5': [['quake']], '1:7': [['weather', 'clear'], ['say', 'player', 'The Lord is good']], '1:15': [['say', 'player', 'Good tidings! Peace!'], ['chime']] },
  },
  trivia: [
    ['The Lord is slow to...', 'anger', 'help', 'hear', 'love', 'Nahum 1:3'],
    ['The Lord is good, a strong hold in the day of...', 'trouble', 'harvest', 'rest', 'feasting', 'Nahum 1:7'],
    ['God knows those that...', 'trust in him', 'run fastest', 'build walls', 'are rich', 'Nahum 1:7'],
    ['Whose feet bring good tidings?', 'The one who publishes peace', 'The soldier', 'The merchant', 'The hunter', 'Nahum 1:15'],
  ],
});

chapter('habakkuk', {
  title: 'Waiting on the Watchtower', book: 'Habakkuk', ref: 'Habakkuk 1–3',
  intro: 'Habakkuk asked God hard questions. Then he climbed up to watch and wait for the answer.',
  look: { ...LOOK, hour: 19 },
  beats: [
    ['1:2', 'Habakkuk'], ['2:1', 'Habakkuk'],
    { goal: 'Climb to your watch and wait.' },
    ['2:2', 'God'], ['2:3', 'God'],
    { goal: 'Write the vision plainly on tables (0/4).' },
    ['2:14'], ['2:20'], ['3:17', 'Habakkuk'], ['3:18', 'Habakkuk'], ['3:19', 'Habakkuk'],
  ],
  scene: {
    places: { town: ['village', -30, 28, { n: 7, label: 'Jerusalem' }], tower: ['wall', 16, -22, { r: 5, houses: 0, label: 'The watchtower', gap: 20 }], tables: ['spot', 30, 4] },
    cast: {},
    start: ['town', 12, -10],
    goals: [{ to: 'tower', off: [0, 9] }, { get: ['tables', 4, 'stone', 5] }],
    cues: { '1:2': [['do', 'player', 'pray']], '2:1': [['say', 'player', 'I will watch and see']], '2:2': [['chime']], '2:20': [['hour', 21]], '3:17': [['weather', 'cloudy']], '3:18': [['weather', 'clear'], ['say', 'player', 'Yet I will rejoice!'], ['do', 'player', 'jump']] },
  },
  trivia: [
    ['Where did Habakkuk stand to wait?', 'Upon his watch, on the tower', 'By the river', 'In a cave', 'In the market', 'Habakkuk 2:1'],
    ['Write the vision, and make it...', 'plain', 'secret', 'short', 'golden', 'Habakkuk 2:2'],
    ['The earth shall be filled with the knowledge of the glory of the Lord as the waters cover...', 'the sea', 'the hills', 'the city', 'the desert', 'Habakkuk 2:14'],
    ['Even with empty fields, Habakkuk said he would...', 'rejoice in the Lord', 'give up', 'move away', 'stay silent', 'Habakkuk 3:18'],
  ],
});

chapter('zephaniah', {
  title: 'He Will Rejoice Over You', book: 'Zephaniah', ref: 'Zephaniah 2–3',
  intro: 'In the days of good King Josiah, Zephaniah told the people to seek God. And God had a song for them.',
  look: { ...LOOK, theme: 'eden' },
  beats: [
    ['1:1'], ['2:3', 'Zephaniah'],
    { goal: 'Seek the Lord at his house.' },
    ['3:9', 'God'], ['3:14', 'Zephaniah'],
    { goal: 'Pick up the harps and horns for the song (0/4).' },
    ['3:16'], ['3:17', 'Zephaniah'], ['3:20', 'God'],
  ],
  scene: {
    places: { town: ['village', -28, 24, { n: 8, label: 'Jerusalem' }], temple: ['temple', 6, -34, { label: 'The house of the Lord', gap: 30 }], music: ['spot', 30, 8] },
    cast: { king: ['temple', 'youth', '7a2a6a', { name: 'King Josiah', crown: true, off: [-5, 12], size: 0.85 }] },
    crowds: [['temple', 70, 18, 8]],
    start: ['town', 12, -8],
    goals: [{ to: 'temple', off: [0, 12] }, { get: ['music', 4, 'horn', 5] }],
    cues: { '2:3': [['say', 'player', 'Seek the Lord, seek meekness']], '3:9': [['chime']], '3:14': [['do', 'all', 'jump'], ['say', 'player', 'Sing, O daughter of Zion!']], '3:17': [['chime'], ['do', 'king', 'pray']], '3:20': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['In whose days did Zephaniah speak?', 'Josiah', 'Pharaoh', 'Nebuchadnezzar', 'Saul', 'Zephaniah 1:1'],
    ['Seek righteousness, seek...', 'meekness', 'riches', 'fame', 'war', 'Zephaniah 2:3'],
    ['The Lord thy God in the midst of thee is...', 'mighty', 'far off', 'asleep', 'silent forever', 'Zephaniah 3:17'],
    ['How will God rejoice over his people?', 'With singing', 'With thunder', 'With silence only', 'With a feast of gold', 'Zephaniah 3:17'],
  ],
});

chapter('haggai', {
  title: 'Build My House', book: 'Haggai', ref: 'Haggai 1–2',
  intro: 'The people had come home and built fine houses, but God’s house still lay in ruins.',
  look: { ...LOOK },
  beats: [
    ['1:2'], ['1:4', 'God'], ['1:6', 'God'],
    { goal: 'Go up to the hills for wood (0/6).' },
    ['1:8', 'God'], ['1:12'], ['1:13', 'Haggai'],
    { goal: 'Carry stones to rebuild the house (0/6).' },
    { goal: 'Be strong and work: build up the wall of the house!' }, ['2:4', 'God'], ['2:8', 'God'], ['2:9', 'God'],
  ],
  scene: {
    places: { town: ['village', -30, 26, { n: 8, label: 'Jerusalem' }], site: ['temple', 4, -30, { label: 'The house of the Lord', gap: 30, hidden: true }], ruins: ['stones', 4, -10, { n: 14, label: 'The ruins' }], hills: ['spot', 36, 14, { label: 'The mountain' }] },
    cast: { zerub: ['ruins', 'judah', '2a5a8a', { name: 'Zerubbabel', off: [-5, 2] }], joshua: ['ruins', 'elder', 'f2ecdc', { name: 'Joshua the priest', off: [5, 2] }] },
    crowds: [['ruins', 60, 16, 6]],
    start: ['town', 14, -8],
    goals: [{ get: ['hills', 6, 'wood', 8] }, { get: ['ruins', 6, 'stone', 7] }, { act: ['build', 'ruins', 3] }],
    cues: { '1:4': [['say', 'player', 'Consider your ways!']], '1:6': [['weather', 'cloudy']], '1:12': [['say', 'zerub', 'We will obey']], '1:13': [['weather', 'clear'], ['say', 'player', 'I am with you, says the Lord']], '2:4': [['say', 'player', 'Be strong, and work!']], '2:9': [['show', 'site'], ['chime'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['What still lay waste?', 'The house of the Lord', 'The market', 'The king’s garden', 'The well', 'Haggai 1:4'],
    ['What did God tell them to fetch from the mountain?', 'Wood', 'Gold', 'Water', 'Honey', 'Haggai 1:8'],
    ['Be strong and work, for I am...', 'with you', 'going away', 'too busy', 'angry always', 'Haggai 2:4'],
    ['The silver is mine, and the... is mine', 'gold', 'camel', 'tent', 'sword', 'Haggai 2:8'],
  ],
});

chapter('zechariah', {
  title: 'Not by Might', book: 'Zechariah', ref: 'Zechariah 2–4',
  intro: 'Zechariah saw wonderful things at night: a man with a measuring line, and a golden lampstand that never ran dry.',
  look: { ...LOOK, hour: 22 },
  beats: [
    ['1:8'], ['2:1'], ['2:2'],
    { goal: 'Follow the man with the measuring line.' },
    ['2:4'], ['2:5', 'God'], ['4:2'], ['4:6'],
    { goal: 'Fill the lamps of the lampstand (0/7).' },
    ['4:9'], ['4:10'],
  ],
  scene: {
    places: { home: ['village', -32, 28, { n: 6, label: 'Jerusalem' }], line: ['spot', 20, -14, { label: 'The measuring' }], lamp: ['temple', 0, -40, { label: 'The house of the Lord', gap: 30 }], oil: ['spot', -10, -18] },
    cast: { man: ['home', 'youth', 'f2ecdc', { name: 'A man with a line', off: [12, -10] }] },
    start: ['home', 10, -6],
    goals: [{ to: 'line', off: [0, 2] }, { get: ['oil', 7, 'lamp', 6] }],
    cues: { '2:1': [['angel', 'man', 0]], '2:2': [['walk', 'man', 'line', 0, 0], ['say', 'man', 'To measure Jerusalem']], '2:5': [['fire', 'lamp', 1.0, 0], ['chime']], '4:2': [['angel', 'lamp', 2], ['chime']], '4:6': [['chime']], '4:10': [['hour', 7]] },
  },
  trivia: [
    ['What was in the man’s hand?', 'A measuring line', 'A sword', 'A harp', 'A loaf', 'Zechariah 2:1'],
    ['God would be unto Jerusalem a wall of...', 'fire', 'ice', 'wood', 'sand', 'Zechariah 2:5'],
    ['Not by might, nor by power, but by my...', 'spirit', 'army', 'gold', 'walls', 'Zechariah 4:6'],
    ['How many lamps were on the candlestick?', 'Seven', 'Three', 'Twelve', 'One', 'Zechariah 4:2'],
  ],
});

chapter('zechariah_king', {
  title: 'Your King Is Coming', book: 'Zechariah', ref: 'Zechariah 8–9',
  intro: 'God promised streets full of playing children, and a gentle King riding on a donkey.',
  look: { ...LOOK, theme: 'eden' },
  beats: [
    ['8:3', 'God'], ['8:4', 'God'], ['8:5', 'God'],
    { goal: 'Play in the streets with the children (0/3).' },
    ['8:16', 'God'], ['9:9', 'Zechariah'],
    { goal: 'Go to the gate to watch for the King.' },
    ['9:10'], ['14:8'], ['14:9'],
  ],
  scene: {
    places: { city: ['town', 0, -26, { n: 12, label: 'Jerusalem', gap: 36 }], p1: ['spot', -10, -12], p2: ['spot', 12, -18], p3: ['well', 2, -40], gate: ['gate', 0, 24, { label: 'The gate' }] },
    cast: { c1: ['city', 'youth', '3a7a9a', { name: 'Child', off: [-6, 8], size: 0.6, follow: true }], c2: ['city', 'youth', '9a5a3a', { name: 'Child', off: [6, 9], size: 0.6 }], old: ['city', 'elder', '6a6a6a', { name: 'Old man', off: [8, 12] }] },
    beasts: { donkey: ['donkey', 'gate', { off: [3, -3] }] },
    crowds: [['city', 60, 14, 5]],
    start: ['city', 0, 16],
    goals: [{ visit: ['p1', 'p2', 'p3'], off: [0, 0], each: [['chime']] }, { to: 'gate', off: [0, -5] }],
    cues: { '8:4': [['say', 'old', 'What a happy street!']], '8:5': [['do', 'c1', 'jump'], ['do', 'c2', 'jump']], '9:9': [['do', 'all', 'jump'], ['chime']], '14:8': [['weather', 'rain']], '14:9': [['weather', 'clear'], ['do', 'all', 'pray']] },
  },
  trivia: [
    ['Who will be playing in the streets?', 'Boys and girls', 'Soldiers', 'Lions', 'Merchants', 'Zechariah 8:5'],
    ['What will the King ride?', 'An ass (a donkey)', 'A war horse', 'A camel', 'A chariot of gold', 'Zechariah 9:9'],
    ['Speak every man the... to his neighbour', 'truth', 'riddle', 'rumour', 'price', 'Zechariah 8:16'],
    ['The Lord shall be king over...', 'all the earth', 'one village', 'the sea only', 'the hills only', 'Zechariah 14:9'],
  ],
});

chapter('malachi', {
  title: 'Bring Your Best', book: 'Malachi', ref: 'Malachi 1–3',
  intro: 'The people had grown careless with God. Malachi asked them to give him their best again.',
  look: { ...LOOK },
  beats: [
    ['1:1'], ['1:2'], ['1:6', 'God'],
    { goal: 'Go to the house of the Lord.' },
    ['3:6', 'God'], ['3:7', 'God'], ['3:10', 'God'],
    { goal: 'Bring grain into the storehouse (0/6).' },
    ['3:11', 'God'], ['3:12', 'God'],
  ],
  scene: {
    places: { town: ['village', -30, 26, { n: 7, label: 'Jerusalem' }], temple: ['temple', 6, -34, { label: 'The house of the Lord', gap: 30 }], field: ['field', 30, 6, { label: 'The fields' }] },
    cast: { priest: ['temple', 'elder', 'f2ecdc', { name: 'Priest', off: [-4, 12] }] },
    start: ['town', 14, -8],
    goals: [{ to: 'temple', off: [0, 12] }, { get: ['field', 6, 'grain', 7] }],
    cues: { '1:6': [['say', 'player', 'Honour your Father']], '3:7': [['say', 'priest', 'Where shall we return?']], '3:10': [['weather', 'rain'], ['chime']], '3:11': [['weather', 'clear']], '3:12': [['chime'], ['do', 'priest', 'pray']] },
  },
  trivia: [
    ['A son honoureth his...', 'father', 'cousin', 'friend', 'king only', 'Malachi 1:6'],
    ['I am the Lord, I...', 'change not', 'sleep not', 'speak not', 'hide always', 'Malachi 3:6'],
    ['Return unto me, and I will...', 'return unto you', 'leave you', 'count your gold', 'build your wall', 'Malachi 3:7'],
    ['God would open the windows of...', 'heaven', 'the temple', 'the palace', 'the ark', 'Malachi 3:10'],
  ],
});

chapter('sunrise', {
  title: 'The Sun of Righteousness', book: 'Malachi', ref: 'Malachi 3–4',
  intro: 'These are the last words of the Old Testament. God remembered those who loved him, and promised a sunrise.',
  look: { ...LOOK, theme: 'eden', hour: 5 },
  beats: [
    ['3:16'], ['3:17', 'God'],
    { goal: 'Climb the hill before the sun comes up.' },
    ['4:2', 'God'], ['4:4', 'God'],
    { goal: 'Run like the calves set free (0/3).' },
    ['4:5', 'God'], ['4:6', 'God'],
  ],
  scene: {
    places: { town: ['village', -30, 24, { n: 7, label: 'Jerusalem' }], hill: ['spot', 8, -28, { label: 'The hill' }], r1: ['spot', 30, -10], r2: ['spot', 24, 20], r3: ['spot', -10, -40] },
    cast: { friend: ['town', 'builder', '6a5a3a', { name: 'Friend', off: [10, -6], follow: true }], child: ['town', 'youth', '3a7a9a', { name: 'Child', off: [12, -4], size: 0.6, follow: true }] },
    beasts: { calf: ['cow', 'r1', { off: [2, 2] }] },
    start: ['town', 12, -8],
    goals: [{ to: 'hill', off: [0, 0] }, { visit: ['r1', 'r2', 'r3'], off: [0, 0], each: [['chime']] }],
    cues: { '3:16': [['say', 'friend', 'God is listening']], '3:17': [['chime']], '4:2': [['hour', 7], ['chime'], ['do', 'all', 'jump']], '4:6': [['walk', 'child', 'hill', 2, 0], ['chime'], ['do', 'friend', 'wave']] },
  },
  trivia: [
    ['What was written before God for those who feared him?', 'A book of remembrance', 'A list of debts', 'A song book', 'A map', 'Malachi 3:16'],
    ['The Sun of righteousness shall arise with healing in his...', 'wings', 'hands only', 'words only', 'sandals', 'Malachi 4:2'],
    ['Which prophet did God promise to send?', 'Elijah', 'Moses', 'Jonah', 'Samuel', 'Malachi 4:5'],
    ['He shall turn the heart of the fathers to the...', 'children', 'fields', 'kings', 'mountains', 'Malachi 4:6'],
  ],
});

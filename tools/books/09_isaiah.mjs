// Isaiah. The judgments on the nations are passed over; the chapters follow the call, the promises and the comfort.
import { chapter } from './lib.mjs';

chapter('isaiah_call', {
  title: 'Here Am I, Send Me', book: 'Isaiah', ref: 'Isaiah 1–6',
  intro: 'In the year that king Uzziah died, a young man named Isaiah saw something he never forgot.',
  look: { theme: 'rebekah', player: 'youth', shirt: '4a4a7a', hour: 10 },
  beats: [
    ['1:1'], ['1:17', 'God'], ['1:18', 'God'], ['2:4', 'Isaiah'],
    { goal: 'Beat the swords into plowshares (0/4).' },
    ['6:1', 'Isaiah'], ['6:2', 'Isaiah'], ['6:3', 'Angel'],
    { goal: 'Go up into the temple.' },
    ['6:4', 'Isaiah'], ['6:5', 'Isaiah'], ['6:6-7', 'Isaiah'], ['6:8', 'Isaiah'],
  ],
  scene: {
    places: { city: ['town', -32, 30, { n: 12, label: 'Jerusalem' }], forge: ['fire', 24, 20, { size: 0.8, label: 'The smithy' }], temple: ['temple', 4, -44, { label: "The Lord's house", gap: 28 }], door: ['spot', 4, -32] },
    cast: { smith: ['forge', 'builder', '6a4a2a', { name: 'Smith', off: [2, 2] }] },
    crowds: [['city', 60, 14, 6]],
    start: ['city', 16, -12],
    goals: [{ get: ['forge', 4, 'arrow', 5], each: [['chime']] }, { to: 'door' }],
    cues: { '1:18': [['snow', 8]], '2:4': [['say', 'smith', 'No more war!']], '6:1': [['pillar', 'temple', false]], '6:3': [['angel', 'door', 5], ['say', 'angel', 'Holy, holy, holy']], '6:4': [['quake']], '6:5': [['do', 'player', 'pray']], '6:6-7': [['say', 'angel', 'Thy sin is purged'], ['chime']], '6:8': [['say', 'player', 'Here am I; send me!']] },
  },
  trivia: [
    ['Though your sins be as scarlet, they shall be as white as...', 'snow', 'milk', 'sand', 'clouds', 'Isaiah 1:18'],
    ['They shall beat their swords into...', 'plowshares', 'crowns', 'gates', 'harps', 'Isaiah 2:4'],
    ['What did the seraphims cry?', 'Holy, holy, holy', 'Peace, peace', 'Run, run', 'Woe, woe', 'Isaiah 6:3'],
    ['What did Isaiah answer?', 'Here am I; send me', 'Send another', 'I cannot speak', 'Not yet', 'Isaiah 6:8'],
  ],
});

chapter('prince', {
  title: 'The Prince of Peace', book: 'Isaiah', ref: 'Isaiah 7–12',
  intro: 'In dark days Isaiah told of a child who was coming, and of a world where no one would be hurt.',
  look: { theme: 'eden', player: 'elder', shirt: '7a3a5a', hour: 18 },
  beats: [
    ['7:14', 'Isaiah'], ['9:2', 'Isaiah'],
    { goal: 'Light lamps for the people in darkness (0/5).' },
    ['9:6', 'Isaiah'], ['9:7', 'Isaiah'], ['11:1', 'Isaiah'], ['11:2', 'Isaiah'], ['11:6', 'Isaiah'],
    { goal: 'Walk among the wolf, the lamb and the lion (0/4).' },
    ['11:7-8', 'Isaiah'], ['11:9', 'Isaiah'],
    { goal: 'Draw water with joy from the well.' },
    ['12:2-3', 'Isaiah'],
  ],
  scene: {
    places: { village: ['village', -28, 28, { n: 7, label: 'Galilee' }], stump: ['rock', 20, 22, { label: "Jesse's root" }], meadow: ['field', 6, -24, { n: 12, label: 'The holy mountain' }], well: ['well', -34, -18, { label: 'Wells of salvation' }] },
    cast: { child: ['meadow', 'youth', 'f0e6c8', { name: 'A little child', size: 0.6, off: [0, 2] }] },
    beasts: { wolf: ['wolf', 'meadow', { off: [-6, 0] }], lamb: ['sheep', 'meadow', { off: [-3, -2], size: 0.7 }], lion: ['lion', 'meadow', { off: [5, -1] }], calf: ['cow', 'meadow', { off: [3, -4], size: 0.6 }] },
    crowds: [['village', 40, 12, 5]],
    start: ['village', 12, -10],
    goals: [{ get: ['village', 5, 'lamp', 11], each: [['chime']] }, { get: ['meadow', 4, 'light', 8], each: [['chime']] }, { to: 'well', off: [0, 4], do: [['put', 'jar', 'well', 3]] }],
    cues: { '9:2': [['hour', 22]], '9:6': [['hour', 6], ['chime'], ['angel', 'village', 8]], '11:6': [['hour', 10], ['say', 'child', 'Come along!'], ['follow', 'child']], '11:9': [['chime']] },
  },
  trivia: [
    ['The people that walked in darkness have seen a...', 'great light', 'long road', 'high wall', 'deep sea', 'Isaiah 9:2'],
    ['Which of these names is given to the child?', 'The Prince of Peace', 'The Lord of War', 'The Shepherd King of Egypt', 'The Old Judge', 'Isaiah 9:6'],
    ['Who shall dwell with the lamb?', 'The wolf', 'The fox', 'The eagle', 'The serpent only', 'Isaiah 11:6'],
    ['Who shall lead them?', 'A little child', 'A soldier', 'A wise old man', 'A queen', 'Isaiah 11:6'],
  ],
});

chapter('comfort', {
  title: 'Comfort Ye My People', book: 'Isaiah', ref: 'Isaiah 40–49',
  intro: 'God had a message for tired people far from home: you are not forgotten.',
  look: { theme: 'hagar', player: 'elder', shirt: '3a6a6a', hour: 16 },
  beats: [
    ['40:1', 'God'], ['40:3', 'Isaiah'],
    { goal: 'Make the way straight in the desert: clear the stones (0/5).' },
    ['40:8', 'Isaiah'], ['40:11', 'Isaiah'],
    { goal: 'Carry the lost lambs back to the shepherd (0/3).' },
    ['40:26', 'Isaiah'], ['40:28', 'Isaiah'], ['40:29', 'Isaiah'], ['40:31', 'Isaiah'],
    { goal: 'Mount up to the high rock where the eagles are.' },
    ['41:10', 'God'], ['43:1', 'God'], ['43:2', 'God'], ['49:15-16', 'God'],
  ],
  scene: {
    places: { camp: ['camp', 0, 32, { tents: 6, r: 9, label: 'The weary camp' }], way: ['spot', 0, -6, { label: 'A highway' }], shepherd: ['tent', 30, 10, { label: 'The shepherd' }], crag: ['rock', -24, -44, { label: 'The crag' }] },
    cast: { shep: ['shepherd', 'judah', '7a5a2a', { name: 'Shepherd', off: [-2, 2] }] },
    beasts: { l1: ['sheep', 'camp', { off: [-16, -6], size: 0.6 }], l2: ['sheep', 'camp', { off: [15, -10], size: 0.6 }], l3: ['sheep', 'camp', { off: [-6, -20], size: 0.6 }], e1: ['eagle', 'crag', { off: [4, 3] }] },
    crowds: [['camp', 50, 14, 6]],
    start: ['camp', 0, -10],
    goals: [{ get: ['way', 5, 'stone', 7] }, { visit: ['camp', 'way', 'shepherd'], off: [-3, 4], each: [['chime']], do: [['follow', 'l1'], ['follow', 'l2'], ['follow', 'l3']] }, { to: 'crag', off: [0, 5] }],
    cues: { '40:11': [['say', 'shep', 'He shall carry the lambs']], '40:26': [['hour', 22]], '40:28': [['hour', 7]], '40:31': [['chime'], ['do', 'player', 'jump']], '43:2': [['weather', 'rain']], '49:15-16': [['weather', 'clear'], ['say', 'player', 'He will not forget me']] },
  },
  trivia: [
    ['The grass withereth, but the ... of our God shall stand for ever.', 'word', 'wall', 'garden', 'tower', 'Isaiah 40:8'],
    ['They that wait upon the Lord shall mount up with wings as...', 'eagles', 'doves', 'bees', 'angels', 'Isaiah 40:31'],
    ['Fear thou not; for...', 'I am with thee', 'it is far away', 'you are strong', 'the night is short', 'Isaiah 41:10'],
    ['I have called thee by thy...', 'name', 'tribe', 'height', 'work', 'Isaiah 43:1'],
  ],
});

chapter('servant', {
  title: 'The Servant of the Lord', book: 'Isaiah', ref: 'Isaiah 52–53',
  intro: 'Isaiah saw someone who would suffer for others. Read slowly; this is one of the most wonderful passages in the Bible.',
  look: { theme: 'moriah', player: 'elder', shirt: '6a4a4a', hour: 15 },
  beats: [
    ['52:7', 'Isaiah'],
    { goal: 'Bring good news up the mountain.' },
    ['53:1', 'Isaiah'], ['53:2', 'Isaiah'], ['53:3', 'Isaiah'], ['53:4', 'Isaiah'], ['53:5', 'Isaiah'], ['53:6', 'Isaiah'],
    { goal: 'Gather the sheep that have gone astray (0/4).' },
    ['53:7', 'Isaiah'], ['53:11', 'God'], ['53:12', 'God'],
  ],
  scene: {
    places: { village: ['village', 0, 32, { n: 6, label: 'Zion' }], top: ['altar', 0, -44, { label: 'The mountain' }], a: ['rock', -30, 4], b: ['rock', 30, -4], c: ['tree', -20, -22], d: ['tree', 24, 22] },
    cast: { watch: ['top', 'youth', '3a5a7a', { name: 'Watchman', off: [3, 3] }] },
    beasts: { s1: ['sheep', 'a', { off: [0, 4] }], s2: ['sheep', 'b', { off: [0, 4] }], s3: ['sheep', 'c', { off: [0, 4] }], s4: ['sheep', 'd', { off: [0, 4] }] },
    start: ['village', 0, -12],
    goals: [{ to: 'top', off: [0, 5], do: [['say', 'watch', 'Thy God reigneth!']] }, { visit: ['a', 'b', 'c', 'd'], off: [0, 4], each: [['chime']], do: [['follow', 's1'], ['follow', 's2'], ['follow', 's3'], ['follow', 's4']] }],
    cues: { '53:3': [['weather', 'cloudy']], '53:5': [['do', 'player', 'pray']], '53:6': [['say', 'player', 'All we like sheep...']], '53:11': [['weather', 'clear'], ['hour', 17], ['chime']] },
  },
  trivia: [
    ['How beautiful upon the mountains are the feet of him that bringeth...', 'good tidings', 'gold', 'water', 'the army', 'Isaiah 52:7'],
    ['All we like ... have gone astray.', 'sheep', 'birds', 'camels', 'leaves', 'Isaiah 53:6'],
    ['With whose stripes are we healed?', "The servant's", "The king's", "The priest's", "Isaiah's", 'Isaiah 53:5'],
    ['He is brought as a ... to the slaughter.', 'lamb', 'lion', 'horse', 'dove', 'Isaiah 53:7'],
  ],
});

chapter('highway', {
  title: 'The Desert Shall Blossom', book: 'Isaiah', ref: 'Isaiah 35, 55 and 65',
  intro: 'Isaiah saw the desert bursting into flower, and a road leading home.',
  look: { theme: 'hagar', player: 'kate', shirt: 'b85a3a', woman: true, hour: 9 },
  beats: [
    ['35:1', 'Isaiah'],
    { goal: 'Plant flowers in the dry places (0/6).' },
    ['35:3-4', 'Isaiah'], ['35:5-6', 'Isaiah'],
    { goal: 'Help your neighbours to the holy way (0/3).' },
    ['35:8', 'Isaiah'], ['35:10', 'Isaiah'], ['55:1', 'God'],
    { goal: 'Come to the waters and drink.' },
    ['55:8-9', 'God'], ['55:12', 'Isaiah'], ['65:25', 'God'],
  ],
  scene: {
    places: { dry: ['rock', 24, 8, { label: 'The wilderness' }], camp: ['camp', 0, 32, { tents: 5, r: 9 }], a: ['tent', -30, 10], b: ['tent', -24, -20], c: ['tent', 28, -24], way: ['gate', 0, -40, { label: 'The way of holiness' }], water: ['well', -6, -18, { label: 'The waters' }] },
    cast: { blind: ['a', 'elder', '6a6a5a', { name: 'A blind man', off: [0, 3] }], deaf: ['b', 'eve', '7a5a6a', { name: 'A deaf woman', off: [0, 3] }], lame: ['c', 'builder', '5a5a4a', { name: 'A lame man', off: [0, 3] }] },
    beasts: { wolf: ['wolf', 'way', { off: [-6, 6] }], lamb: ['sheep', 'way', { off: [-4, 6], size: 0.7 }] },
    start: ['camp', 0, -10],
    goals: [{ get: ['dry', 6, 'light', 8], each: [['chime']] }, { visit: ['a', 'b', 'c'], off: [0, 6], each: [['chime']], do: [['follow', 'blind'], ['follow', 'deaf'], ['follow', 'lame']] }, { to: 'water', off: [0, 3] }],
    cues: { '35:5-6': [['say', 'blind', 'I see!'], ['say', 'deaf', 'I hear!'], ['say', 'lame', 'I can leap!'], ['do', 'all', 'jump']], '35:10': [['do', 'all', 'jump']], '55:1': [['put', 'jar', 'water', 3]], '55:12': [['weather', 'clear'], ['chime']] },
  },
  trivia: [
    ['The desert shall rejoice, and blossom as the...', 'rose', 'fig', 'vine', 'palm', 'Isaiah 35:1'],
    ['Then shall the lame man leap as an...', 'hart (a deer)', 'ox', 'ant', 'owl', 'Isaiah 35:6'],
    ['Every one that thirsteth, come ye to the...', 'waters', 'gate', 'market', 'king', 'Isaiah 55:1'],
    ['What shall the trees of the field do?', 'Clap their hands', 'Fall down', 'Walk away', 'Stay silent', 'Isaiah 55:12'],
  ],
});

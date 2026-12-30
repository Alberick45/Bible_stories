// Daniel. The furnace and the lions are told as rescues; the fate of the accusers (6:24) is left out.
import { chapter } from './lib.mjs';

chapter('daniel1', {
  title: 'Daniel Would Not Defile Himself', book: 'Daniel', ref: 'Daniel 1',
  intro: 'Daniel and his three friends were carried to Babylon and chosen to serve in the king’s palace.',
  look: { theme: 'rebekah', player: 'youth', shirt: '2a5a8a', hour: 10 },
  beats: [
    ['1:3-4'], ['1:5'], ['1:6-7'],
    { goal: 'Walk to the king’s palace with your three friends.' },
    ['1:8'], ['1:12', 'Daniel'], ['1:13', 'Daniel'],
    { goal: 'Gather vegetables and fetch water (0/6).' },
    ['1:15'], ['1:17'],
    { goal: 'Study the learning of the Chaldeans (0/3).' },
    ['1:19'], ['1:20'],
  ],
  scene: {
    places: { gate: ['gate', -6, 34, { label: 'Babylon' }], palace: ['palace', 6, -48, { label: "The king's palace", gap: 30 }], hall: ['hall', 6, -20], table: ['feast', 30, -8, { label: "The king's meat" }], garden: ['vineyard', -34, -8, { label: 'The garden' }], school: ['tent', 30, 24, { label: 'The school', col: '3a6a8a' }] },
    cast: { hananiah: ['gate', 'youth', '8a3a3a', { name: 'Shadrach', off: [-3, -5], follow: true, size: 0.9 }], mishael: ['gate', 'youth', '3a7a4a', { name: 'Meshach', off: [3, -5], follow: true, size: 0.9 }], azariah: ['gate', 'youth', '7a6a2a', { name: 'Abednego', off: [0, -3], follow: true, size: 0.9 }], steward: ['table', 'builder', '6a4a6a', { name: 'Melzar', off: [-3, 2] }], king: ['hall', 'nimrod', '7a2a6a', { name: 'Nebuchadnezzar', crown: true, off: [0, -3] }], g1: ['gate', 'cain', '8a2a1a', { name: 'Guard', spear: true, off: [-2, -13], follow: true }], g2: ['gate', 'builder', '8a2a1a', { name: 'Guard', spear: true, off: [2, -13], follow: true }] },
    start: ['gate', 0, -10],
    goals: [{ to: 'hall', off: [0, 7] }, { get: ['garden', 6, 'fruit', 6] }, { get: ['school', 3, 'scroll', 6] }],
    cues: { '1:5': [['say', 'steward', 'The king’s meat and wine']], '1:8': [['say', 'player', 'Not for me, thank you']], '1:12': [['say', 'player', 'Prove us ten days']], '1:15': [['chime'], ['say', 'steward', 'How well you look!']], '1:19': [['say', 'king', 'None is like these four']] },
  },
  trivia: [
    ['What did Daniel purpose in his heart?', 'Not to defile himself', 'To run away', 'To be rich', 'To fight the king', 'Daniel 1:8'],
    ['What did they ask to eat?', 'Pulse (vegetables) and water', 'The king’s meat', 'Only bread', 'Honey cakes', 'Daniel 1:12'],
    ['For how many days were they tested?', 'Ten', 'Three', 'Forty', 'Seven', 'Daniel 1:12'],
    ['How did the king find them?', 'Ten times better', 'Too weak', 'Just the same', 'Very sleepy', 'Daniel 1:20'],
  ],
});

chapter('kingsdream', {
  title: "The King's Forgotten Dream", book: 'Daniel', ref: 'Daniel 2',
  intro: 'The king had a dream that troubled him, and no wise man could tell him what it was.',
  look: { theme: 'rebekah', player: 'youth', shirt: '2a5a8a', hour: 21 },
  beats: [
    ['2:1'], ['2:5', 'King'], ['2:11'], ['2:16'],
    { goal: 'Go home and tell your three friends.' },
    ['2:18'], ['2:19'], ['2:20', 'Daniel'],
    { goal: 'Go in to the king.' },
    ['2:27-28', 'Daniel'], ['2:31', 'Daniel'], ['2:32-33', 'Daniel'], ['2:34', 'Daniel'], ['2:35', 'Daniel'], ['2:44', 'Daniel'],
    ['2:47', 'King'], ['2:48'],
  ],
  scene: {
    places: { home: ['tent', -34, 24, { label: "Daniel's house" }], hall: ['hall', 6, -30, { label: "The king's court", gap: 30 }], image: ['idol', 24, -34, { col: 'd4a63a', hidden: true }], city: ['town', 32, 30, { n: 10, label: 'Babylon' }] },
    cast: { king: ['hall', 'nimrod', '7a2a6a', { name: 'Nebuchadnezzar', crown: true, off: [0, -3] }], s: ['home', 'youth', '8a3a3a', { name: 'Shadrach', off: [-2, -3], size: 0.9 }], m: ['home', 'youth', '3a7a4a', { name: 'Meshach', off: [2, -3], size: 0.9 }], a: ['home', 'youth', '7a6a2a', { name: 'Abednego', off: [0, -5], size: 0.9 }], wise: ['hall', 'elder', '4a3a6a', { name: 'Wise man', off: [-4, 3] }] },
    start: ['hall', 0, 8],
    goals: [{ to: 'home', off: [3, 1] }, { to: 'hall', off: [0, 4] }],
    cues: { '2:5': [['say', 'king', 'Tell me my dream!']], '2:11': [['say', 'wise', 'No man can do it']], '2:18': [['do', 'all', 'pray'], ['do', 'player', 'pray']], '2:19': [['angel', 'home', 3], ['chime']], '2:27-28': [['chime']], '2:31': [['show', 'image']], '2:34': [['throw', 'home', 'image']], '2:35': [['fall', 'image']], '2:47': [['say', 'king', 'Your God is a God of gods']] },
  },
  trivia: [
    ['Who could tell the king his dream?', 'God, through Daniel', 'The magicians', 'The astrologers', 'The king’s son', 'Daniel 2:28'],
    ["What was the image's head made of?", 'Fine gold', 'Iron', 'Clay', 'Wood', 'Daniel 2:32'],
    ['What broke the image?', 'A stone cut without hands', 'A great wind', 'An army', 'A fire', 'Daniel 2:34'],
    ['God shall set up a kingdom which shall...', 'never be destroyed', 'last a year', 'be in Babylon', 'be made of silver', 'Daniel 2:44'],
  ],
});

chapter('furnace', {
  title: 'The Fiery Furnace', book: 'Daniel', ref: 'Daniel 3',
  intro: 'The king made a golden image and ordered everyone to bow. Three friends stayed standing.',
  look: { theme: 'sodom', player: 'youth', shirt: '8a3a3a', hour: 11, set: { trees: 34, grass: 20000, water: false } },
  beats: [
    ['3:1'], ['3:4-5'], ['3:6'],
    { goal: 'You are Shadrach. Go to the plain of Dura with your friends.' },
    ['3:12'], ['3:15', 'King'], ['3:17', 'Shadrach'], ['3:18', 'Shadrach'], ['3:19'], ['3:21'],
    { goal: 'Walk about in the midst of the fire.' },
    ['3:24', 'King'], ['3:25', 'King'], ['3:26', 'King'],
    { goal: 'Come out of the fire.' },
    ['3:27'], ['3:28', 'King'],
  ],
  scene: {
    places: { city: ['village', -30, 34, { n: 8, label: 'Babylon' }], image: ['idol', -14, -30, { col: 'e0b43a', label: 'The golden image', size: 3.2, gap: 20 }], plain: ['spot', -6, -14, { label: 'Plain of Dura' }], furnace: ['furnace', 30, -24, { label: 'The furnace', face: [-6, -14], gap: 20 }], out: ['spot', 26, -2] },
    cast: { king: ['plain', 'nimrod', '7a2a6a', { name: 'Nebuchadnezzar', crown: true, off: [10, 2] }], m: ['city', 'youth', '3a7a4a', { name: 'Meshach', off: [10, -8], follow: true, size: 0.9 }], a: ['city', 'youth', '7a6a2a', { name: 'Abednego', off: [13, -6], follow: true, size: 0.9 }], g1: ['plain', 'cain', '8a2a1a', { name: 'Mighty man', spear: true, off: [6, 6] }], g2: ['plain', 'builder', '8a2a1a', { name: 'Mighty man', spear: true, off: [-6, 6] }] },
    crowds: [['plain', 120, 18, 6]],
    start: ['city', 10, -10],
    goals: [{ to: 'plain', off: [0, 2] }, { to: 'furnace', off: [2, 0] }, { to: 'out' }],
    cues: { '3:4-5': [['chime'], ['say', 'king', 'Fall down and worship!']], '3:6': [['bow', 'image', ['m', 'a', 'king']], ['say', 'king', 'Bow down!']], '3:15': [['say', 'king', 'Who is that God?']], '3:17': [['say', 'player', 'Our God is able']], '3:18': [['say', 'player', 'But if not, we will not bow']], '3:19': [['stand'], ['fire', 'furnace', 1.3, 0], ['say', 'king', 'Heat it seven times more!']], '3:21': [['cast', 'furnace', ['g1', 'g2'], ['m', 'a']]], '3:25': [['angel', 'furnace', 0], ['say', 'king', 'I see four men!']], '3:27': [['say', 'm', 'Not one hair singed!'], ['chime']], '3:28': [['do', 'king', 'pray']] },
  },
  trivia: [
    ['Who would not bow to the golden image?', 'Shadrach, Meshach and Abednego', 'The princes', 'The king', 'The musicians', 'Daniel 3:12'],
    ['Our God whom we serve is able to...', 'deliver us', 'make us rich', 'hide the king', 'stop the music only', 'Daniel 3:17'],
    ['How many men did the king see walking in the fire?', 'Four', 'Three', 'Two', 'None', 'Daniel 3:25'],
    ['What was not even on them when they came out?', 'The smell of fire', 'Their coats', 'Their shoes', 'Water', 'Daniel 3:27'],
  ],
});

chapter('treedream', {
  title: 'The Great Tree', book: 'Daniel', ref: 'Daniel 4',
  intro: 'The king grew very proud of all he had built. Then he dreamed of a tree that reached to heaven.',
  look: { theme: 'eden', player: 'youth', shirt: '2a5a8a', hour: 13 },
  beats: [
    ['4:4', 'King'], ['4:10-11', 'King'], ['4:12', 'King'], ['4:14', 'King'],
    { goal: 'Go to the king and tell him what the dream means.' },
    ['4:22', 'Daniel'], ['4:25', 'Daniel'], ['4:27', 'Daniel'], ['4:30', 'King'], ['4:33'],
    { goal: 'Watch over the king in the fields (0/3).' },
    ['4:34', 'King'], ['4:36', 'King'], ['4:37', 'King'],
  ],
  scene: {
    places: { palace: ['palace', 0, -48, { label: "The king's palace", gap: 30 }], court: ['hall', 0, -22], tree: ['tree', 24, 6, { size: 2.6, label: 'The great tree' }], f1: ['field', -26, 14, { label: 'The fields' }], f2: ['spot', -36, -18], f3: ['spot', -12, 34] },
    cast: { king: ['court', 'nimrod', '7a2a6a', { name: 'Nebuchadnezzar', crown: true, off: [0, -3] }] },
    beasts: { ox: ['cow', 'f1', { off: [3, 3] }], deer: ['deer', 'tree'], bird: ['dove', 'tree', { off: [-3, 2] }] },
    start: ['court', 6, 14],
    goals: [{ who: 'king', off: [0, 3] }, { visit: ['f1', 'f2', 'f3'], off: [0, 4], each: [['chime']] }],
    cues: { '4:14': [['thunder'], ['say', 'king', 'Hew down the tree?']], '4:22': [['say', 'player', 'The tree is you, O king']], '4:30': [['say', 'king', 'Is not this great Babylon?']], '4:33': [['walk', 'king', 'f1', 0, 0], ['weather', 'cloudy']], '4:34': [['weather', 'clear'], ['do', 'king', 'pray']], '4:36': [['walk', 'king', 'court', 0, 0], ['chime']] },
  },
  trivia: [
    ['In the dream, how high did the tree reach?', 'Unto heaven', 'To the palace roof', 'To the clouds only', 'As high as a man', 'Daniel 4:11'],
    ['What did the king eat when he was driven out?', 'Grass, as oxen', 'Figs', 'Bread', 'Fish', 'Daniel 4:33'],
    ['When did his understanding return?', 'When he lifted his eyes to heaven', 'When he bathed', 'When the army came', 'After a feast', 'Daniel 4:34'],
    ['Those that walk in pride God is able to...', 'abase (bring low)', 'crown', 'reward', 'forget', 'Daniel 4:37'],
  ],
});

chapter('wall', {
  title: 'The Writing on the Wall', book: 'Daniel', ref: 'Daniel 5',
  intro: 'A new king made a great feast, and drank from the holy cups taken from God’s house.',
  look: { theme: 'rebekah', player: 'elder', shirt: '2a5a8a', hour: 21 },
  beats: [
    ['5:1'], ['5:3'], ['5:5'], ['5:6'], ['5:7', 'Narrator'],
    { goal: 'You are Daniel, now old. Go in to the feast.' },
    ['5:13', 'King'], ['5:17', 'Daniel'], ['5:23', 'Daniel'],
    { goal: 'Go close and read the writing.' },
    ['5:25', 'Daniel'], ['5:26', 'Daniel'], ['5:27', 'Daniel'], ['5:28', 'Daniel'], ['5:29'], ['5:30-31'],
  ],
  scene: {
    places: { home: ['tent', -34, 28, { label: "Daniel's house" }], feast: ['feast', 4, -18, { label: 'The great feast' }], wall: ['hall', 4, -32, { gap: 10 }], hand: ['spot', 4, -36] },
    cast: { king: ['feast', 'cain', '7a2a4a', { name: 'King Belshazzar', crown: true, off: [0, -3] }], queen: ['feast', 'eve', '6a3a8a', { name: 'The queen', off: [5, -2], hidden: true }], guest: ['feast', 'judah', '6a6a3a', { name: 'A lord', off: [-5, 1] }] },
    crowds: [['feast', 40, 11, 5]],
    start: ['home', 6, -8],
    goals: [{ to: 'feast', off: [0, 6] }, { to: 'hand', off: [0, 6] }],
    cues: { '5:3': [['put', 'horn', 'feast', 4], ['say', 'king', 'Drink up!']], '5:5': [['pillar', 'hand', false], ['thunder']], '5:6': [['say', 'king', 'A hand!']], '5:7': [['show', 'queen'], ['say', 'queen', 'Call Daniel']], '5:25': [['chime']], '5:29': [['say', 'king', 'Clothe him in scarlet']], '5:30-31': [['weather', 'storm'], ['quake']] },
  },
  trivia: [
    ['What did the king see writing on the wall?', 'The fingers of a hand', 'A bird', 'An angel’s face', 'A star', 'Daniel 5:5'],
    ['What vessels did he drink from?', 'Those from the house of God', 'New silver ones', 'Clay ones', 'His father’s own', 'Daniel 5:3'],
    ['What did TEKEL mean?', 'Weighed, and found wanting', 'Well done', 'Long life', 'Great riches', 'Daniel 5:27'],
    ['Who could read the writing?', 'Daniel', 'The queen', 'The wise men', 'The king', 'Daniel 5:17'],
  ],
});

chapter('lions', {
  title: "Daniel in the Lions' Den", book: 'Daniel', ref: 'Daniel 6',
  intro: 'King Darius set Daniel over the whole kingdom. Some were jealous, and laid a trap.',
  look: { theme: 'joseph', player: 'elder', shirt: '2a5a8a', hour: 12 },
  beats: [
    ['6:3'], ['6:4'], ['6:5'], ['6:7'], ['6:10'],
    { goal: 'Go to your window toward Jerusalem and pray.' },
    ['6:11'], ['6:13'], ['6:14'], ['6:16'],
    { goal: 'Kneel among the lions and pray.' },
    ['6:17'], ['6:18'], ['6:19-20'], ['6:21', 'Daniel'], ['6:22', 'Daniel'], ['6:23'],
    { goal: 'Give thanks to God before the king.' },
    ['6:26', 'King'], ['6:27', 'King'],
  ],
  scene: {
    places: { window: ['tent', -28, 14, { label: "Daniel's window", col: 'd9c9a0' }], palace: ['hall', 6, -34, { label: "The king's house", gap: 26 }], den: ['den', 30, 8, { label: "The lions' den", gap: 24 }], out: ['spot', 30, 20] },
    cast: { king: ['palace', 'judah', '5a2a7a', { name: 'King Darius', crown: true, off: [0, -2] }], p1: ['palace', 'cain', '6a3a2a', { name: 'A president', off: [5, 3] }], p2: ['palace', 'nimrod', '3a4a4a', { name: 'A prince', off: [-5, 3] }], g1: ['window', 'cain', '8a2a1a', { name: 'Soldier', spear: true, off: [12, -3], hidden: true }], g2: ['window', 'builder', '8a2a1a', { name: 'Soldier', spear: true, off: [12, 3], hidden: true }] },
    beasts: { l1: ['lion', 'den', { off: [-3, 2] }], l2: ['lion', 'den', { off: [3, 2] }], l3: ['lion', 'den', { off: [0, -1] }] },
    start: ['palace', 0, 10],
    goals: [{ to: 'window', off: [0, 4], do: [['do', 'player', 'pray']] }, { to: 'den', off: [0, 0], do: [['do', 'player', 'pray']] }, { to: 'den', off: [0, 11] }],
    cues: { '6:5': [['say', 'p1', 'We must use his God']], '6:11': [['show', 'g1'], ['show', 'g2'], ['walk', 'p1', 'window', 4, 4], ['walk', 'p2', 'window', 6, 0], ['say', 'p2', 'There! He is praying!']], '6:7': [['say', 'p2', 'Sign the decree, O king']], '6:13': [['say', 'p1', 'Daniel still prays!']], '6:16': [['say', 'king', 'Thy God will deliver thee'], ['walk', 'king', 'den', -10, 7], ['walk', 'p1', 'den', 10, 6], ['walk', 'p2', 'den', 4, -11], ['cast', 'den', ['g1', 'g2']]], '6:17': [['hour', 21], ['say', 'g1', 'Seal the stone!']], '6:19-20': [['hour', 6], ['say', 'king', 'O Daniel!']], '6:21': [['say', 'player', 'O king, live for ever']], '6:22': [['angel', 'den', 1], ['say', 'player', 'God shut the lions’ mouths']], '6:23': [['haul', 'den'], ['say', 'king', 'Take Daniel up!']], '6:26': [['chime']] },
  },
  trivia: [
    ['How often did Daniel pray each day?', 'Three times', 'Once', 'Ten times', 'Never', 'Daniel 6:10'],
    ['Toward which city did he open his windows?', 'Jerusalem', 'Babylon', 'Nineveh', 'Bethel', 'Daniel 6:10'],
    ['Who shut the lions’ mouths?', "God's angel", 'The king', 'A zookeeper', 'Daniel’s friends', 'Daniel 6:22'],
    ['Why was no hurt found on Daniel?', 'He believed in his God', 'The lions were old', 'He had a sword', 'It was too dark', 'Daniel 6:23'],
  ],
});

chapter('visions', {
  title: 'Visions of the End', book: 'Daniel', ref: 'Daniel 7–12',
  intro: 'Daniel saw visions of kingdoms rising and falling, and of the One whose kingdom never ends.',
  look: { theme: 'abram', player: 'elder', shirt: 'e8e2d0', hour: 22 },
  beats: [
    ['7:2-3', 'Daniel'], ['7:9', 'Daniel'], ['7:13', 'Daniel'], ['7:14', 'Daniel'],
    { goal: 'Watch from three high places (0/3).' },
    ['9:3', 'Daniel'], ['9:4', 'Daniel'],
    { goal: 'Kneel by the altar and pray for your people.' },
    ['9:19', 'Daniel'], ['9:21', 'Daniel'], ['10:12', 'Angel'], ['10:19', 'Angel'],
    { goal: 'Go to the great river.' },
    ['12:3', 'Angel'], ['12:13', 'Angel'],
  ],
  scene: {
    places: { home: ['tent', 0, 28, { label: "Daniel's tent" }], north: ['rock', 0, -46], east: ['rock', 44, -4], west: ['rock', -44, -4], altar: ['altar', -16, 8], river: ['well', 22, -24, { label: 'The great river' }] },
    start: ['home', 0, -8],
    goals: [{ visit: ['north', 'east', 'west'], off: [0, 5], each: [['chime']] }, { to: 'altar', off: [0, 3], do: [['do', 'player', 'pray']] }, { to: 'river', off: [0, 5] }],
    cues: { '7:2-3': [['weather', 'storm'], ['thunder']], '7:9': [['weather', 'clear'], ['pillar', 'north', true]], '7:13': [['angel', 'north', 10]], '7:14': [['chime']], '9:21': [['angel', 'altar', 3], ['say', 'angel', 'Daniel, I am come']], '10:19': [['say', 'angel', 'Peace be unto thee, be strong']], '12:3': [['chime']], '12:13': [['hour', 6]] },
  },
  trivia: [
    ['Who came with the clouds of heaven?', 'One like the Son of man', 'A great eagle', 'A king of Persia', 'A lion', 'Daniel 7:13'],
    ['His dominion is an...', 'everlasting dominion', 'old story', 'army of iron', 'small kingdom', 'Daniel 7:14'],
    ['Who flew swiftly to Daniel while he prayed?', 'Gabriel', 'Michael the king', 'Elijah', 'Moses', 'Daniel 9:21'],
    ['They that be wise shall shine as...', 'the brightness of the firmament', 'a lamp', 'silver coins', 'the sea', 'Daniel 12:3'],
  ],
});

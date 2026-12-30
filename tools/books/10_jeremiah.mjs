// Jeremiah and Lamentations. The sorrows of the siege are told gently: the hardest verses are left out.
import { chapter } from './lib.mjs';

chapter('jeremiah_call', {
  title: 'Say Not, I Am a Child', book: 'Jeremiah', ref: 'Jeremiah 1',
  intro: 'Jeremiah was young when God called him. He thought he was too young.',
  look: { theme: 'bethel', player: 'youth', shirt: '7a5a3a', hour: 7 },
  beats: [
    ['1:1-2'], ['1:4'], ['1:5', 'God'], ['1:6', 'Jeremiah'], ['1:7', 'God'], ['1:8', 'God'], ['1:9'],
    { goal: 'Go out and look for the rod of an almond tree.' },
    ['1:11', 'Jeremiah'], ['1:12', 'God'], ['1:13', 'Jeremiah'],
    { goal: 'Look at the seething pot.' },
    ['1:17', 'God'], ['1:19', 'God'],
  ],
  scene: {
    places: { home: ['village', 0, 28, { n: 8, label: 'Anathoth' }], quiet: ['rock', 6, -12], almond: ['tree', 34, -18, { col: 'e8c8d8', label: 'The almond tree' }], pot: ['fire', -32, -20, { size: 1.0, label: 'A seething pot' }] },
    cast: { father: ['home', 'elder', 'e0d8c0', { name: 'Hilkiah the priest', off: [6, -8] }] },
    start: ['quiet', 0, 6],
    goals: [{ to: 'almond', off: [0, 4], do: [['chime']] }, { to: 'pot', off: [0, 4] }],
    cues: { '1:4': [['pillar', 'quiet', false]], '1:6': [['say', 'player', 'I am only a child!']], '1:9': [['angel', 'quiet', 1], ['chime']], '1:19': [['say', 'player', 'Thou art with me']] },
  },
  trivia: [
    ['What did Jeremiah say he was?', 'A child', 'A king', 'A soldier', 'A shepherd', 'Jeremiah 1:6'],
    ['What did God put his words into?', "Jeremiah's mouth", 'A scroll', 'A stone', 'A jar', 'Jeremiah 1:9'],
    ['What rod did Jeremiah see?', 'Of an almond tree', 'Of an olive tree', 'Of iron', 'Of gold', 'Jeremiah 1:11'],
    ['Why need Jeremiah not be afraid?', 'God was with him', 'He had a strong army', 'He could hide', 'He was tall', 'Jeremiah 1:8'],
  ],
});

chapter('potter', {
  title: "The Potter's House", book: 'Jeremiah', ref: 'Jeremiah 17–24',
  intro: 'God sent Jeremiah to watch a potter at work. A spoiled pot was not thrown away.',
  look: { theme: 'joseph', player: 'youth', shirt: '8a4a2a', hour: 11 },
  beats: [
    ['17:7-8', 'Jeremiah'], ['18:1-2'],
    { goal: "Go down to the potter's house." },
    ['18:3', 'Jeremiah'], ['18:4', 'Jeremiah'], ['18:6', 'God'],
    { goal: 'Fetch clay for the potter (0/5).' },
    ['20:9', 'Jeremiah'], ['23:4', 'God'], ['23:5', 'God'], ['23:23-24', 'God'],
    { goal: 'Find the two baskets of figs before the temple (0/2).' },
    ['24:1-2'], ['24:6-7', 'God'],
  ],
  scene: {
    places: { city: ['town', -30, 30, { n: 12, label: 'Jerusalem' }], shop: ['tent', 28, 6, { label: "The potter's house", col: 'a86a3a' }], clay: ['rock', 40, -28, { label: 'The clay pit' }], temple: ['temple', -12, -46, { label: "The Lord's house", gap: 28 }] },
    cast: { potter: ['shop', 'builder', '8a5a3a', { name: 'The potter', off: [0, 3] }] },
    crowds: [['city', 60, 14, 6]],
    start: ['city', 16, -12],
    goals: [{ to: 'shop', off: [0, 6] }, { get: ['clay', 5, 'brick', 6] }, { get: ['temple', 2, 'fruit', 13] }],
    cues: { '18:3': [['do', 'potter', 'kneel'], ['put', 'jar', 'potter', 3]], '18:4': [['say', 'potter', 'I will make it again']], '20:9': [['fire', 'player', 0.3, 1.0]], '23:5': [['chime']], '24:6-7': [['chime']] },
  },
  trivia: [
    ['What did the potter do with the spoiled vessel?', 'He made it again', 'He threw it away', 'He sold it', 'He hid it', 'Jeremiah 18:4'],
    ['As the clay is in the potter’s hand, so are ye in...', 'mine hand', 'the king’s hand', 'your own hand', 'the city', 'Jeremiah 18:6'],
    ["God's word was in Jeremiah's heart as a burning...", 'fire', 'lamp', 'coal pit', 'star', 'Jeremiah 20:9'],
    ['What was in the two baskets?', 'Figs', 'Bread', 'Fish', 'Grapes', 'Jeremiah 24:1'],
  ],
});

chapter('kingscroll', {
  title: 'The King Who Burned the Scroll', book: 'Jeremiah', ref: 'Jeremiah 36',
  intro: 'Jeremiah was shut up and could not go to the temple. So he had every word written down.',
  look: { theme: 'peniel', player: 'youth', shirt: '4a6a4a', hour: 10 },
  beats: [
    ['36:2', 'God'], ['36:4'],
    { goal: 'Bring Baruch the roll, pen and ink (0/3).' },
    ['36:5', 'Jeremiah'], ['36:6', 'Jeremiah'], ['36:10'],
    { goal: "Carry the roll to the Lord's house and read it to the people." },
    ['36:21'], ['36:22'], ['36:23'], ['36:24'], ['36:26'],
    { goal: 'Help Baruch find a new roll (0/4).' },
    ['36:28', 'God'], ['36:32'],
  ],
  scene: {
    places: { room: ['tent', 0, 30, { label: "Jeremiah's room" }], shelf: ['spot', 24, 24], temple: ['temple', -26, -40, { label: "The Lord's house", gap: 28 }], court: ['spot', -26, -24], palace: ['hall', 30, -26, { label: "The king's winter house" }], market: ['market', 30, 14] },
    cast: { jeremiah: ['room', 'elder', '6a5a4a', { name: 'Jeremiah', off: [-2, -2] }], baruch: ['room', 'youth', '3a5a8a', { name: 'Baruch', off: [3, -2] }], king: ['palace', 'cain', '7a2a4a', { name: 'King Jehoiakim', crown: true, off: [0, 0] }] },
    crowds: [['court', 70, 12, 4]],
    start: ['room', 0, -8],
    goals: [{ get: ['shelf', 3, 'scroll', 5], do: [['do', 'baruch', 'kneel']] }, { to: 'court', off: [0, 3], do: [['walk', 'baruch', 'court', 2, 0]] }, { get: ['market', 4, 'scroll', 8] }],
    cues: { '36:4': [['say', 'jeremiah', 'Write every word']], '36:10': [['say', 'baruch', 'Hear the words of the Lord']], '36:22': [['fire', 'palace', 0.7, 0.2]], '36:23': [['say', 'king', 'Into the fire!']], '36:26': [['walk', 'jeremiah', 'market', -4, -4], ['walk', 'baruch', 'market', -2, -5]], '36:32': [['say', 'jeremiah', 'Write it all again'], ['chime']] },
  },
  trivia: [
    ['Who wrote down the words of Jeremiah?', 'Baruch', 'Ezra', 'Gemariah', 'The king', 'Jeremiah 36:4'],
    ['What did the king do with the roll?', 'Cut it and burned it', 'Kept it safe', 'Read it aloud', 'Sent it away', 'Jeremiah 36:23'],
    ['Who hid Jeremiah and Baruch?', 'The Lord', 'The king', 'The soldiers', 'A fisherman', 'Jeremiah 36:26'],
    ['What happened after the roll was burned?', 'The words were written again', 'It was forgotten', 'Jeremiah gave up', 'The king wrote one', 'Jeremiah 36:32'],
  ],
});

chapter('cistern', {
  title: 'Down in the Miry Dungeon', book: 'Jeremiah', ref: 'Jeremiah 37–38',
  intro: 'Some men did not like what Jeremiah said. They lowered him into a deep, muddy pit. One man cared.',
  look: { theme: 'joseph', player: 'builder', shirt: '2a5a5a', hour: 14 },
  beats: [
    ['38:4'], ['38:5', 'King'], ['38:6'],
    { goal: 'You are Ebedmelech. Go to the king in the gate.' },
    ['38:7'], ['38:9'], ['38:10', 'King'],
    { goal: 'Gather old cloths and soft rags, and the cords (0/5).' },
    ['38:11'], ['38:12'],
    { goal: 'Go to the dungeon and draw Jeremiah up.' },
    { goal: 'Pull him up with the cords!' }, ['38:13'], ['39:16', 'God'], ['39:18', 'God'],
  ],
  scene: {
    places: { court: ['village', -28, 30, { n: 8, label: 'Jerusalem' }], gate: ['gate', -30, -24, { label: 'Gate of Benjamin' }], store: ['tent', 26, 24, { label: "The king's treasury" }], pit: ['den', 24, -26, { label: 'The dungeon', gap: 18 }] },
    cast: { king: ['gate', 'judah', '6a2a6a', { name: 'King Zedekiah', crown: true, off: [0, 4] }], prince: ['gate', 'cain', '7a3a2a', { name: 'A prince', off: [5, 4] }], jeremiah: ['pit', 'elder', '6a5a4a', { name: 'Jeremiah', off: [6, 9] }], g1: ['gate', 'builder', '8a2a1a', { name: 'Soldier', spear: true, off: [7, 6] }] },
    start: ['court', 14, -10],
    goals: [{ who: 'king', off: [0, 3] }, { get: ['store', 5, 'wood', 6] }, { to: 'pit', off: [0, 8] }, { act: ['draw', 'jeremiah'], do: [['rise', 'jeremiah'], ['raise', 'jeremiah', 'pit'], ['chime']] }],
    cues: { '38:4': [['say', 'prince', 'Put this man away!']], '38:6': [['walk', 'prince', 'pit', -9, 2], ['walk', 'g1', 'pit', -8, 5], ['lower', 'jeremiah', 'pit'], ['say', 'prince', 'Let him down into the mire!']], '38:9': [['say', 'player', 'He will die down there!']], '38:12': [['say', 'player', 'Put these under thine arms']], '38:13': [['say', 'jeremiah', 'God bless you, friend']], '39:18': [['chime']] },
  },
  trivia: [
    ['What was in the bottom of the dungeon?', 'Mire (mud)', 'Water', 'Straw', 'Snakes', 'Jeremiah 38:6'],
    ['Who rescued Jeremiah?', 'Ebedmelech the Ethiopian', 'Baruch', 'The princes', 'Nebuchadnezzar', 'Jeremiah 38:10-13'],
    ['What went under his arms so the cords would not hurt?', 'Old rags and cloths', 'Leather shields', 'Wooden boards', 'Sheepskins of gold', 'Jeremiah 38:12'],
    ['What did God promise Ebedmelech?', 'I will surely deliver thee', 'You will be king', 'You will have gold', 'You will sail home', 'Jeremiah 39:18'],
  ],
});

chapter('hope', {
  title: 'A Field and a Promise', book: 'Jeremiah', ref: 'Jeremiah 29–33',
  intro: 'The enemy was at the walls. Then God told Jeremiah to do a strange thing: buy a field.',
  look: { theme: 'laban', player: 'youth', shirt: '6a6a2a', hour: 15 },
  beats: [
    ['29:11', 'God'], ['29:13', 'God'], ['32:8', 'Jeremiah'],
    { goal: 'Weigh out seventeen shekels of silver (0/4).' },
    ['32:9', 'Jeremiah'], ['32:14', 'Jeremiah'],
    { goal: 'Put the deeds in an earthen jar to keep.' },
    ['32:15', 'God'], ['32:17', 'Jeremiah'], ['32:27', 'God'], ['31:3', 'God'], ['31:33', 'God'],
    { goal: 'Plant the field, for one day the people will come home (0/5).' },
    ['33:3', 'God'], ['33:11', 'God'],
  ],
  scene: {
    places: { city: ['town', -34, 26, { n: 10, label: 'Jerusalem' }], scales: ['market', 8, 8], jar: ['tent', 30, -10, { label: 'A safe place' }], field: ['field', 4, -34, { n: 18, label: "Hanameel's field" }] },
    cast: { cousin: ['scales', 'judah', '5a6a3a', { name: 'Hanameel', off: [2, 2] }], baruch: ['jar', 'youth', '3a5a8a', { name: 'Baruch', off: [-2, 3] }] },
    start: ['city', 20, -8],
    goals: [{ get: ['scales', 4, 'gold', 4] }, { to: 'jar', off: [0, 4], do: [['put', 'jar', 'jar', 2]] }, { get: ['field', 5, 'grain', 7] }],
    cues: { '29:11': [['chime']], '32:8': [['say', 'cousin', 'Buy my field']], '32:14': [['say', 'baruch', 'I will keep them safe']], '32:27': [['thunder']], '31:3': [['angel', 'field', 5]], '33:11': [['say', 'player', 'Joy will be heard again!'], ['chime']] },
  },
  trivia: [
    ['I know the thoughts that I think toward you... thoughts of...', 'peace, and not of evil', 'war', 'sorrow', 'silence', 'Jeremiah 29:11'],
    ['Where were the deeds put to keep them safe?', 'In an earthen vessel', 'In the river', 'Under a tree', 'In the king’s box', 'Jeremiah 32:14'],
    ['Is any thing too hard for...', 'God?', 'a king?', 'an army?', 'a prophet?', 'Jeremiah 32:27'],
    ['Call unto me, and I will...', 'answer thee', 'leave thee', 'test thee', 'hide', 'Jeremiah 33:3'],
  ],
});

chapter('lament', {
  title: 'New Every Morning', book: 'Lamentations', ref: 'Lamentations 1–5',
  intro: 'What Jeremiah warned of came to pass: Jerusalem fell, and the people were taken away. He wept, and still he hoped.',
  look: { theme: 'sodom', player: 'elder', shirt: '5a5a5a', hour: 19 },
  beats: [
    ['39:8', 'Narrator', 'Jeremiah'], ['1:1', 'Jeremiah'], ['1:12', 'Jeremiah'],
    { goal: 'Walk through the fallen city.' },
    ['3:21-22', 'Jeremiah'], ['3:23', 'Jeremiah'],
    { goal: 'Wait through the night until morning.' },
    ['3:24', 'Jeremiah'], ['3:25-26', 'Jeremiah'], ['3:31-32', 'Jeremiah'], ['3:40-41', 'Jeremiah'],
    { goal: 'Build a small altar of prayer among the stones (0/4).' },
    ['5:19', 'Jeremiah'], ['5:21', 'Jeremiah'],
  ],
  scene: {
    places: { ruin: ['wall', 0, -28, { r: 13, houses: 4, col: '8a7a60', label: 'Jerusalem' }], street: ['spot', 0, -24], hill: ['rock', 26, 22, { label: 'A hill to wait on' }], altar: ['spot', -24, 14] },
    cast: { one: ['hill', 'eve', '6a5a5a', { name: 'A mourner', off: [3, 2] }] },
    start: ['ruin', 0, 30],
    goals: [{ to: 'street', off: [0, 6] }, { to: 'hill', off: [0, 4], do: [['hour', 6]] }, { get: ['altar', 4, 'stone', 4], do: [['do', 'player', 'pray']] }],
    cues: { '39:8': [['fire', 'ruin', 1.6, 0], ['fall', 'ruin']], '1:1': [['weather', 'cloudy']], '1:12': [['say', 'one', '...']], '3:21-22': [['weather', 'clear']], '3:23': [['chime'], ['say', 'player', 'Great is thy faithfulness']], '5:21': [['chime']] },
  },
  trivia: [
    ['Which city did Lamentations weep over?', 'Jerusalem', 'Babylon', 'Nineveh', 'Jericho', 'Lamentations 1:7'],
    ['His compassions are new every...', 'morning', 'year', 'sabbath only', 'harvest', 'Lamentations 3:23'],
    ['Great is thy...', 'faithfulness', 'army', 'city', 'silence', 'Lamentations 3:23'],
    ['The Lord is good unto them that...', 'wait for him', 'run from him', 'are rich', 'are strong', 'Lamentations 3:25'],
  ],
});

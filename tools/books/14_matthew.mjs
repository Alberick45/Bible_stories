// Matthew. Told for young children: Herod's cruelty and other frightening parts are left out. The player is always a
// witness or a disciple, never Jesus himself.
import { chapter } from './lib.mjs';

const LOOK = { theme: 'rebekah', player: 'youth', shirt: '3a6a8a', hour: 10 };
const jesus = (place, off) => [place, 'abel', 'f4efe2', { name: 'Jesus', off }];

chapter('wisemen', {
  title: 'Wise Men Follow a Star', book: 'Matthew', ref: 'Matthew 2',
  intro: 'Far away in the east, wise men saw a new star and set out to find a newborn King.',
  look: { ...LOOK, player: 'elder', shirt: '6a2a7a', hour: 21 },
  beats: [
    ['2:1'], ['2:2', 'Wise man'], ['2:9'],
    { goal: 'Follow the star to Bethlehem.' },
    ['2:10'], ['2:11'],
    { goal: 'Take up your gifts and lay them before the child (0/3).' },
    ['2:12'],
  ],
  scene: {
    places: { road: ['camp', -10, 44, { label: 'The long road' }], bethlehem: ['village', -30, -16, { n: 8, label: 'Bethlehem', gap: 30 }], house: ['stable', 16, -34, { label: 'Where the young child was' }], star: ['star', 16, -34], gifts: ['spot', 16, -24] },
    cast: { mary: ['house', 'eve', '2a5a9a', { name: 'Mary', off: [-1.4, 0.7] }], joseph: ['house', 'builder', '6a4a2a', { name: 'Joseph', off: [1.5, 0.5] }], w2: ['road', 'nimrod', '8a3a2a', { name: 'Wise man', off: [-3, 2], follow: true }], w3: ['road', 'elder', '2a6a4a', { name: 'Wise man', off: [3, 2], follow: true }] },
    beasts: { ox: ['cow', 'house', { off: [2.4, -0.9] }], donkey: ['donkey', 'house', { off: [-2.6, -0.3] }], lamb: ['sheep', 'house', { off: [2.8, 2.4] }] },
    start: ['road', 0, -4],
    goals: [{ to: 'house', off: [0, 6] }, { get: ['gifts', 3, 'gold', 3] }],
    cues: { '2:2': [['say', 'player', 'Where is the new King?']], '2:10': [['hour', 21], ['chime']], '2:11': [['bow', 'house', ['mary', 'joseph']], ['say', 'mary', 'He is called Jesus']], '2:12': [['hour', 21], ['stand'], ['chime']] },
  },
  trivia: [
    ['What led the wise men?', 'A star', 'A cloud', 'A river', 'A sheep', 'Matthew 2:9'],
    ['Where was Jesus born?', 'Bethlehem of Judaea', 'Nineveh', 'Jericho', 'Babylon', 'Matthew 2:1'],
    ['Which were the gifts?', 'Gold, frankincense and myrrh', 'Bread, fish and honey', 'Sheep, goats and doves', 'Silver, wool and oil', 'Matthew 2:11'],
    ['What did the wise men do when they saw the child?', 'Fell down and worshipped him', 'Ran away', 'Laughed', 'Went to sleep', 'Matthew 2:11'],
  ],
});

chapter('baptism', {
  title: 'Jesus Is Baptised', book: 'Matthew', ref: 'Matthew 3',
  intro: 'John was preaching by the river, telling people to turn back to God. Then Jesus came to him.',
  look: { ...LOOK, theme: 'eden', hour: 9 },
  beats: [
    ['3:1'], ['3:2', 'John'], ['3:4'],
    { goal: 'Go down to the river with the people.' },
    ['3:11', 'John'], ['3:13'], ['3:14', 'John'], ['3:15', 'Jesus'],
    { goal: 'Stand beside Jesus at the water.' },
    ['3:16'], ['3:17'],
  ],
  scene: {
    places: { town: ['village', -30, 28, { n: 7, label: 'Judaea' }], river: ['spot', 8, -20, { label: 'Jordan' }], rocks: ['rock', 18, -28] },
    cast: { john: ['river', 'builder', '6a4a2a', { name: 'John', off: [0, -2] }], jesus: jesus('town', [8, -12]) },
    crowds: [['river', 70, 16, 6]],
    start: ['town', 12, -10],
    goals: [{ to: 'river', off: [0, 7] }, { to: 'river', off: [3, 1] }],
    cues: { '3:2': [['say', 'john', 'Get your hearts ready!']], '3:13': [['walk', 'jesus', 'river', 1.5, 0]], '3:14': [['say', 'john', 'Should you come to me?']], '3:16': [['angel', 'jesus', 6], ['dove', 'jesus'], ['chime']], '3:17': [['chime'], ['do', 'all', 'pray']] },
  },
  trivia: [
    ['Who preached in the wilderness?', 'John the Baptist', 'Peter', 'Herod', 'Moses', 'Matthew 3:1'],
    ['In which river was Jesus baptised?', 'Jordan', 'Nile', 'Euphrates', 'Kishon', 'Matthew 3:13'],
    ['The Spirit of God descended like a...', 'dove', 'lion', 'eagle', 'lamb', 'Matthew 3:16'],
    ['The voice from heaven said, This is my...', 'beloved Son', 'servant king', 'chosen city', 'holy mountain', 'Matthew 3:17'],
  ],
});

chapter('temptation', {
  title: 'Jesus Says No', book: 'Matthew', ref: 'Matthew 4',
  intro: 'In the empty wilderness Jesus was hungry and alone. He answered every trick with God’s word.',
  look: { ...LOOK, theme: 'sodom', set: { water: false, trees: 8 }, hour: 12 },
  beats: [
    ['4:1'], ['4:2'], ['4:3'], ['4:4', 'Jesus'],
    { goal: 'Walk through the wilderness with what you have learned (0/3).' },
    ['4:7', 'Jesus'], ['4:10', 'Jesus'], ['4:11'],
  ],
  scene: {
    places: { rocks: ['rock', 0, -18, { label: 'The wilderness' }], s1: ['spot', -22, 8], s2: ['rock', 24, -4], s3: ['spot', 2, -38] },
    cast: { jesus: jesus('rocks', [0, 4]) },
    start: ['rocks', 4, 16],
    goals: [{ visit: ['s1', 's2', 's3'], off: [0, 4], each: [['chime']] }],
    cues: { '4:3': [['thunder']], '4:4': [['say', 'jesus', 'Man shall not live by bread alone']], '4:10': [['say', 'jesus', 'Worship God only']], '4:11': [['angel', 'jesus', 3], ['chime']] },
  },
  trivia: [
    ['For how long did Jesus fast?', 'Forty days and forty nights', 'Three days', 'Seven days', 'One night', 'Matthew 4:2'],
    ['Man shall not live by... alone', 'bread', 'water', 'gold', 'sleep', 'Matthew 4:4'],
    ['Whom only shall we serve?', 'The Lord our God', 'A king', 'Ourselves', 'The stars', 'Matthew 4:10'],
    ['Who came and ministered unto him?', 'Angels', 'Soldiers', 'Shepherds', 'Merchants', 'Matthew 4:11'],
  ],
});

chapter('beatitudes', {
  title: 'Blessed Are the Kind', book: 'Matthew', ref: 'Matthew 5',
  intro: 'Great crowds followed Jesus. He went up a mountain, sat down, and began to teach them.',
  look: { ...LOOK, theme: 'eden' },
  beats: [
    ['5:1'], ['5:2'],
    { goal: 'Climb the hill to hear Jesus.' },
    ['5:3', 'Jesus'], ['5:5', 'Jesus'], ['5:7', 'Jesus'], ['5:8', 'Jesus'], ['5:9', 'Jesus'],
    { goal: 'Be a light: set the lamps shining (0/5).' },
    ['5:14', 'Jesus'], ['5:16', 'Jesus'], ['5:44', 'Jesus'],
  ],
  scene: {
    places: { town: ['village', -30, 28, { n: 7, label: 'Galilee' }], hill: ['spot', 6, -24, { label: 'The mountain' }], lamps: ['spot', -16, -30] },
    cast: { jesus: jesus('hill', [0, 0]), friend: ['town', 'builder', '8a5a2a', { name: 'Friend', off: [10, -8], follow: true }] },
    crowds: [['hill', 110, 20, 6]],
    start: ['town', 12, -10],
    goals: [{ to: 'hill', off: [0, 5] }, { get: ['lamps', 5, 'lamp', 6] }],
    cues: { '5:3': [['say', 'jesus', 'Blessed are you']], '5:9': [['chime']], '5:14': [['say', 'jesus', 'You are the light!'], ['hour', 19]], '5:16': [['chime']], '5:44': [['do', 'friend', 'wave']] },
  },
  trivia: [
    ['Blessed are the merciful: for they shall obtain...', 'mercy', 'gold', 'a crown', 'land', 'Matthew 5:7'],
    ['Who shall be called the children of God?', 'The peacemakers', 'The loudest', 'The richest', 'The fastest', 'Matthew 5:9'],
    ['Jesus said, Ye are the... of the world', 'light', 'king', 'salt cellar', 'wall', 'Matthew 5:14'],
    ['What did Jesus say to do to your enemies?', 'Love them', 'Hide from them', 'Trick them', 'Forget them', 'Matthew 5:44'],
  ],
});

chapter('lordsprayer', {
  title: 'Teach Us to Pray', book: 'Matthew', ref: 'Matthew 6',
  intro: 'Jesus showed his friends how to talk to God, simply and truly, and told them not to worry.',
  look: { ...LOOK, theme: 'eden', hour: 8 },
  beats: [
    ['6:6', 'Jesus'], ['6:9', 'Jesus'], ['6:10', 'Jesus'], ['6:11', 'Jesus'], ['6:12', 'Jesus'], ['6:13', 'Jesus'],
    { goal: 'Go to a quiet place and pray.' },
    ['6:26', 'Jesus'], ['6:28', 'Jesus'],
    { goal: 'Consider the birds and the lilies (0/3).' },
    ['6:33', 'Jesus'],
  ],
  scene: {
    places: { home: ['village', -28, 24, { n: 6, label: 'Galilee' }], hill: ['spot', 4, -16, { label: 'The hillside' }], quiet: ['tent', 26, 4, { label: 'A quiet place', col: '8a7a5a' }], l1: ['spot', -18, -28], l2: ['tree', 22, -30, { size: 1.6 }], l3: ['field', 34, -14] },
    cast: { jesus: jesus('hill', [0, 0]) },
    beasts: { b1: ['dove', 'l2'], b2: ['dove', 'l2', { off: [2, 2] }] },
    crowds: [['hill', 40, 11, 4]],
    start: ['hill', 0, 7],
    goals: [{ to: 'quiet', off: [0, 0], do: [['do', 'player', 'pray']] }, { visit: ['l1', 'l2', 'l3'], off: [0, 3], each: [['chime']] }],
    cues: { '6:9': [['say', 'jesus', 'Our Father'], ['do', 'all', 'pray']], '6:13': [['chime']], '6:26': [['say', 'jesus', 'Look at the birds']], '6:33': [['chime']] },
  },
  trivia: [
    ['How does the prayer begin?', 'Our Father which art in heaven', 'O mighty king', 'Dear friend', 'Hear, O city', 'Matthew 6:9'],
    ['Give us this day our daily...', 'bread', 'gold', 'rest', 'coat', 'Matthew 6:11'],
    ['Who feeds the birds of the air?', 'Your heavenly Father', 'The farmer', 'The king', 'Nobody', 'Matthew 6:26'],
    ['Seek ye first the...', 'kingdom of God', 'biggest house', 'best seat', 'finest coat', 'Matthew 6:33'],
  ],
});

chapter('tworocks', {
  title: 'The House on the Rock', book: 'Matthew', ref: 'Matthew 7',
  intro: 'Jesus told of two builders: one wise, one foolish. Then the rain came down.',
  look: { ...LOOK, theme: 'joseph' },
  beats: [
    ['7:7', 'Jesus'], ['7:12', 'Jesus'], ['7:24', 'Jesus'],
    { goal: 'Build on the rock: carry the stones (0/6).' },
    ['7:25', 'Jesus'], ['7:26', 'Jesus'], ['7:27', 'Jesus'],
    { goal: 'Run to the house that stands.' },
    ['7:28'],
  ],
  scene: {
    places: { teach: ['spot', 0, 4, { label: 'Where Jesus taught' }], rock: ['rock', -22, -20, { label: 'The rock' }], wise: ['village', -28, -28, { n: 3, r: 7, label: "The wise man's house" }], sand: ['spot', 24, -18, { label: 'The sand' }], fool: ['wall', 28, -20, { r: 4, houses: 1, col: 'c8a878', label: "The foolish man's house" }], stones: ['spot', 6, -30] },
    cast: { jesus: jesus('teach', [0, 0]) },
    crowds: [['teach', 50, 13, 4]],
    start: ['teach', 0, 8],
    goals: [{ get: ['stones', 6, 'stone', 7] }, { to: 'wise', off: [8, 8] }],
    cues: { '7:12': [['say', 'jesus', 'Treat others kindly']], '7:25': [['weather', 'storm'], ['thunder']], '7:27': [['fall', 'fool'], ['quake']], '7:28': [['weather', 'clear'], ['chime']] },
  },
  trivia: [
    ['Ask, and it shall be...', 'given you', 'hidden', 'sold', 'lost', 'Matthew 7:7'],
    ['Where did the wise man build?', 'Upon a rock', 'Upon the sand', 'In a tree', 'On the water', 'Matthew 7:24'],
    ['What happened to the house on the sand?', 'It fell', 'It stood', 'It grew', 'It floated away whole', 'Matthew 7:27'],
    ['Who is like the wise man?', 'One who hears and does', 'One who only hears', 'One who sleeps', 'One who shouts', 'Matthew 7:24'],
  ],
});

chapter('matthew_water', {
  title: 'Walking on the Water', book: 'Matthew', ref: 'Matthew 14',
  intro: 'The disciples were rowing against the wind in the dark, when they saw someone walking on the sea.',
  look: { ...LOOK, player: 'builder', hour: 3 },
  beats: [
    ['14:22'], ['14:23'], ['14:24'],
    { goal: 'You are Peter. Get into the ship.' },
    ['14:25'], ['14:26'], ['14:27', 'Jesus'], ['14:28', 'Peter'], ['14:29', 'Jesus'],
    { goal: 'Step out and walk to Jesus.' },
    ['14:30'], ['14:31', 'Jesus'], ['14:32'], ['14:33'],
  ],
  scene: {
    places: { town: ['village', -26, 16, { n: 6, label: 'The shore' }], dock: ['spot', 31, 0, { label: 'The ship' }], ship: ['ship', 46, 0], calm: ['calm', 56, 0, { half: 7 }] },
    cast: { jesus: ['calm', 'abel', 'f4efe2', { name: 'Jesus', off: [5, 0], hidden: true }], d1: ['ship', 'cain', '8a5a2a', { name: 'Disciple', off: [-1.6, 3] }], d2: ['ship', 'isaac', '4a6a4a', { name: 'Disciple', off: [1.6, -4] }] },
    start: ['town', 14, -8],
    goals: [{ to: 'dock', off: [0, 0], do: [['go', 'ship']] }, { to: 'calm', off: [2, 0] }],
    cues: { '14:24': [['weather', 'storm']], '14:25': [['hour', 3], ['show', 'jesus']], '14:26': [['say', 'd1', 'Who is that?']], '14:27': [['say', 'jesus', 'Be of good cheer!']], '14:29': [['say', 'jesus', 'Come.']], '14:30': [['hour', 3], ['thunder'], ['say', 'player', 'Lord, save me!']], '14:32': [['weather', 'clear'], ['go', 'ship']], '14:33': [['do', 'all', 'pray']] },
  },
  trivia: [
    ['Who walked on the water to Jesus?', 'Peter', 'John the Baptist', 'Herod', 'Nicodemus', 'Matthew 14:29'],
    ['Jesus said, Be of good cheer; it is I; be not...', 'afraid', 'late', 'hungry', 'angry', 'Matthew 14:27'],
    ['Why did Peter begin to sink?', 'He saw the wind and was afraid', 'He was heavy', 'The ship hit him', 'He fell asleep', 'Matthew 14:30'],
    ['What happened when they got into the ship?', 'The wind ceased', 'It rained harder', 'The ship broke', 'Night fell', 'Matthew 14:32'],
  ],
});

chapter('therock', {
  title: 'Who Do You Say I Am?', book: 'Matthew', ref: 'Matthew 16–18',
  intro: 'Jesus asked his friends a great question, and taught them who is greatest in his kingdom.',
  look: { ...LOOK, player: 'builder' },
  beats: [
    ['16:13'], ['16:14'], ['16:15', 'Jesus'], ['16:16', 'Peter'], ['16:17', 'Jesus'],
    { goal: 'Walk with Jesus to the town.' },
    ['18:1'], ['18:2'], ['18:3', 'Jesus'], ['18:4', 'Jesus'],
    { goal: 'Welcome the little ones (0/3).' },
    ['18:21', 'Peter'], ['18:22', 'Jesus'],
  ],
  scene: {
    places: { hill: ['spot', -14, 14, { label: 'On the way' }], town: ['village', 12, -22, { n: 8, label: 'Capernaum', gap: 30 }], k1: ['spot', 2, -8], k2: ['spot', 24, -10], k3: ['spot', 14, -36] },
    cast: { jesus: jesus('hill', [0, 0]), d1: ['hill', 'cain', '8a5a2a', { name: 'Disciple', off: [-3, 2], follow: true }], child: ['town', 'isaac', '3a8a5a', { name: 'Little child', off: [-4, 10], size: 0.6 }] },
    start: ['hill', 3, 5],
    goals: [{ to: 'town', off: [-2, 14], do: [['walk', 'jesus', 'town', -4, 14]] }, { visit: ['k1', 'k2', 'k3'], off: [0, 0], each: [['chime']] }],
    cues: { '16:15': [['say', 'jesus', 'Who do you say I am?']], '16:16': [['say', 'player', 'You are the Christ!'], ['chime']], '18:2': [['walk', 'child', 'town', -3, 13]], '18:3': [['say', 'jesus', 'Become like a child']], '18:22': [['say', 'jesus', 'Keep on forgiving'], ['chime']] },
  },
  trivia: [
    ['Who said, Thou art the Christ?', 'Simon Peter', 'Herod', 'A shepherd', 'Pilate', 'Matthew 16:16'],
    ['Whom did Jesus set in the midst of them?', 'A little child', 'A king', 'A soldier', 'A rich man', 'Matthew 18:2'],
    ['Who is greatest in the kingdom of heaven?', 'Whoever humbles himself like a child', 'The strongest', 'The richest', 'The tallest', 'Matthew 18:4'],
    ['How often should we forgive?', 'Seventy times seven', 'Once', 'Three times', 'Never', 'Matthew 18:22'],
  ],
});

chapter('hosanna', {
  title: 'Hosanna! The King Comes', book: 'Matthew', ref: 'Matthew 21',
  intro: 'Jesus rode into Jerusalem on a young donkey, and the whole city came out to greet him.',
  look: { ...LOOK, theme: 'eden' },
  beats: [
    ['21:1'], ['21:2', 'Jesus'], ['21:3', 'Jesus'],
    { goal: 'Go and bring the donkey to Jesus.' },
    ['21:6'], ['21:7'], ['21:8'],
    { goal: 'Cut palm branches and lay them in the way (0/6).' },
    ['21:9'], ['21:10'], ['21:11'],
  ],
  scene: {
    places: { olives: ['spot', -6, 36, { label: 'Mount of Olives' }], village: ['village', -36, 18, { n: 6, label: 'Bethphage' }], palms: ['spot', 18, 12], city: ['town', 2, -34, { n: 12, label: 'Jerusalem', gap: 36 }] },
    cast: { jesus: jesus('olives', [0, 0]), d1: ['olives', 'builder', '8a5a2a', { name: 'Disciple', off: [3, 1] }] },
    beasts: { donkey: ['donkey', 'village', { off: [10, 4] }] },
    crowds: [['city', 130, 22, 6]],
    start: ['olives', -4, 3],
    goals: [{ who: 'donkey', off: [0, 2] }, { get: ['palms', 6, 'wood', 8] }],
    cues: { '21:2': [['say', 'jesus', 'Bring the donkey to me']], '21:7': [['walk', 'donkey', 'olives', 1, 0]], '21:8': [['walk', 'jesus', 'city', 0, 18], ['walk', 'donkey', 'city', 0.8, 18]], '21:9': [['say', 'd1', 'Hosanna!'], ['do', 'all', 'jump'], ['chime']], '21:10': [['say', 'd1', 'Who is this?']] },
  },
  trivia: [
    ['What did Jesus ride into Jerusalem?', 'A young donkey', 'A horse', 'A camel', 'A chariot', 'Matthew 21:7'],
    ['What did the people cut and spread in the way?', 'Branches from the trees', 'Nets', 'Stones', 'Ropes', 'Matthew 21:8'],
    ['What did the crowd shout?', 'Hosanna', 'Go away', 'Silence', 'Run', 'Matthew 21:9'],
    ['From which town was Jesus known to come?', 'Nazareth of Galilee', 'Babylon', 'Nineveh', 'Ur', 'Matthew 21:11'],
  ],
});

// Psalms, Proverbs, Ecclesiastes and the Song of Solomon. These are songs and sayings rather than one story,
// so each chapter gathers the best-loved passages into a walk. The harsh verses of some psalms are left out.
import { chapter } from './lib.mjs';

chapter('psalm_shepherd', {
  title: 'The Lord Is My Shepherd', book: 'Psalms', ref: 'Psalms 23',
  intro: 'David kept sheep before he was ever a king. Walk the hills with him, and hear his best-loved song.',
  look: { theme: 'bethel', player: 'youth', shirt: '8a6a3a', hour: 8 },
  beats: [
    ['23:1', 'David'],
    { goal: 'Call your sheep together (0/4).' },
    ['23:2', 'David'],
    { goal: 'Lead the flock beside the still waters.' },
    ['23:3', 'David'], ['23:4', 'David'],
    { goal: 'Walk through the dark valley without fear.' },
    ['23:5', 'David'],
    { goal: 'Come to the table that is prepared (0/4).' },
    ['23:6', 'David'],
  ],
  scene: {
    places: { fold: ['tent', 0, 30, { label: 'The sheepfold' }], pasture: ['field', 32, 8, { label: 'Green pastures', n: 14 }], still: ['well', 40, -30, { label: 'Still waters' }], left: ['rock', -12, -34], right: ['rock', 6, -40], valley: ['spot', -3, -36, { label: 'The valley' }], table: ['feast', -34, -6, { label: 'A table' }] },
    beasts: { s1: ['sheep', 'fold', { off: [-8, -6] }], s2: ['sheep', 'fold', { off: [9, -7] }], s3: ['sheep', 'fold', { off: [-6, -14] }], s4: ['sheep', 'fold', { off: [7, -15] }], wolf: ['wolf', 'valley', { off: [9, -8], hidden: true }] },
    start: ['fold', 0, -6],
    goals: [{ visit: ['pasture', 'fold', 'still', 'table'], off: [2, 5], each: [['chime']], do: [['follow', 's1'], ['follow', 's2'], ['follow', 's3'], ['follow', 's4']] }, { to: 'still', off: [0, 4], do: [['say', 'player', 'Drink, little ones']] }, { to: 'valley' }, { get: ['table', 4, 'fruit', 5] }],
    cues: { '23:4': [['hour', 19], ['weather', 'cloudy'], ['show', 'wolf'], ['say', 'player', 'I will fear no evil']], '23:5': [['hide', 'wolf'], ['weather', 'clear'], ['hour', 16]], '23:6': [['chime'], ['angel', 'table', 3]] },
  },
  trivia: [
    ['Who is my shepherd?', 'The Lord', 'The king', 'My brother', 'A prophet', 'Psalms 23:1'],
    ['He maketh me to lie down in...', 'green pastures', 'a soft bed', 'the desert', 'a cave', 'Psalms 23:2'],
    ['Why would David fear no evil?', 'Thou art with me', 'He had a sword', 'It was daytime', 'He could run fast', 'Psalms 23:4'],
    ['Where would David dwell for ever?', 'In the house of the Lord', 'In a tent', 'In Egypt', 'In the fields', 'Psalms 23:6'],
  ],
});

chapter('psalm_stars', {
  title: 'The Heavens Declare', book: 'Psalms', ref: 'Psalms 8 and 19',
  intro: 'At night David looked up, and the whole sky seemed to be singing about its Maker.',
  look: { theme: 'abram', player: 'youth', shirt: '3a5a8a', hour: 22 },
  beats: [
    ['8:1', 'David'], ['8:3-4', 'David'],
    { goal: 'Look up from three high places (0/3).' },
    ['8:5-6', 'David'], ['8:7-8', 'David'],
    { goal: 'See the creatures put in your care (0/3).' },
    ['19:1', 'David'], ['19:2-3', 'David'], ['19:4-5', 'David'],
    { goal: 'Watch the sun come up like a bridegroom.' },
    ['19:7', 'David'], ['19:10', 'David'], ['19:14', 'David'],
  ],
  scene: {
    places: { camp: ['camp', 0, 30, { tents: 4, r: 9 }], north: ['rock', 0, -46, { label: 'North hill' }], east: ['rock', 44, -4, { label: 'East hill' }], west: ['rock', -44, -4, { label: 'West hill' }], fold: ['spot', 26, 26, { label: 'Flocks' }], wild: ['tree', -28, 26, { label: 'Wild places' }], brook: ['well', 4, -18, { label: 'The brook' }] },
    beasts: { sheep: ['sheep', 'fold'], ox: ['cow', 'fold', { off: [-3, 3] }], deer: ['deer', 'wild'], bird: ['dove', 'brook'] },
    start: ['camp', 0, -8],
    goals: [{ visit: ['north', 'east', 'west'], off: [0, 5], each: [['chime']] }, { visit: ['fold', 'wild', 'brook'], off: [0, 4] }, { to: 'east', off: [-6, 0], do: [['hour', 6]] }],
    cues: { '8:3-4': [['say', 'player', 'What is man, that thou art mindful of him?']], '19:1': [['chime']], '19:4-5': [['hour', 5]], '19:7': [['hour', 9]], '19:14': [['do', 'player', 'pray']] },
  },
  trivia: [
    ['The heavens declare...', 'the glory of God', 'the coming rain', 'the hour of the day', 'the king’s name', 'Psalms 19:1'],
    ['Man was made a little lower than the...', 'angels', 'mountains', 'eagles', 'stars', 'Psalms 8:5'],
    ['The sun comes out like a...', 'bridegroom from his chamber', 'lion from a den', 'king to war', 'bird from a nest', 'Psalms 19:5'],
    ['God’s judgments are more to be desired than...', 'gold', 'sleep', 'bread', 'horses', 'Psalms 19:10'],
  ],
});

chapter('psalm_tree', {
  title: 'A Tree by the Waters', book: 'Psalms', ref: 'Psalms 1 and 119',
  intro: 'The first psalm tells of two paths, and of a tree that never withers.',
  look: { theme: 'eden', player: 'youth', shirt: '4a7a3a', hour: 10 },
  beats: [
    ['1:1', 'David'], ['1:2', 'David'],
    { goal: 'Sit and think upon the law by the river.' },
    ['1:3', 'David'],
    { goal: 'Gather fruit from the tree planted by the water (0/5).' },
    ['1:4'], ['1:6'], ['119:9', 'David'], ['119:11', 'David'],
    { goal: 'Carry a lamp along the path at evening (0/4).' },
    ['119:105', 'David'], ['119:130', 'David'],
  ],
  scene: {
    places: { home: ['village', -34, 30, { label: 'Home', n: 5 }], river: ['well', 16, -10, { label: 'The river' }], tree: ['tree', 30, -18, { size: 1.6, label: 'The planted tree' }], chaff: ['field', -34, -22, { n: 16, label: 'The threshing floor' }], p1: ['stones', 6, -36, { n: 3 }], p2: ['rock', -10, -48] },
    cast: { teacher: ['river', 'elder', '6a5a8a', { name: 'Teacher', off: [-3, 2] }], child: ['river', 'youth', 'b8721e', { name: 'A child', off: [3, 3], size: 0.75 }] },
    start: ['home', 6, -6],
    goals: [{ to: 'river', off: [0, 4], do: [['do', 'player', 'pray']] }, { get: ['tree', 5, 'fruit', 5] }, { visit: ['river', 'p1', 'p2', 'home'], off: [2, 5], each: [['chime']] }],
    cues: { '1:4': [['say', 'teacher', 'The chaff blows away']], '119:9': [['say', 'child', 'How can I keep my way clean?']], '119:11': [['say', 'teacher', 'Hide the word in your heart']], '119:105': [['hour', 19], ['say', 'player', 'A light unto my path']] },
  },
  trivia: [
    ['The godly man is like a tree planted by...', 'the rivers of water', 'the city wall', 'the king’s house', 'a mountain', 'Psalms 1:3'],
    ['The ungodly are like...', 'the chaff the wind driveth away', 'a strong oak', 'a lion', 'a deep well', 'Psalms 1:4'],
    ['Thy word is a lamp unto my...', 'feet', 'house', 'friends', 'eyes only', 'Psalms 119:105'],
    ['Where did David hide God’s word?', 'In his heart', 'In a jar', 'Under a stone', 'In his tent', 'Psalms 119:11'],
  ],
});

chapter('psalm_refuge', {
  title: 'My Refuge', book: 'Psalms', ref: 'Psalms 46, 91 and 121',
  intro: 'When storms rage and nights are long, where can we run? These psalms know.',
  look: { theme: 'sinai', player: 'elder', shirt: '5a6a7a', hour: 17 },
  beats: [
    ['46:1'], ['46:2'],
    { goal: 'Find shelter in the cave before the storm.' },
    ['91:1'], ['91:2'], ['91:4'], ['91:5'], ['91:11'],
    { goal: 'Light the watch fires for the travellers (0/3).' },
    ['46:10', 'God'], ['121:1'], ['121:2'], ['121:3-4'],
    { goal: 'Climb to where you can see the hills.' },
    ['121:7-8'],
  ],
  scene: {
    places: { camp: ['camp', 0, 30, { tents: 5, r: 9 }], cave: ['cave', -30, -14, { label: 'A shelter' }], f1: ['spot', 24, 12], f2: ['spot', 30, -20], f3: ['spot', 0, -26], lookout: ['rock', 8, -52, { label: 'The lookout' }] },
    cast: { friend: ['camp', 'judah', '7a5a3a', { name: 'Traveller', off: [3, -4], follow: true }] },
    beasts: { bird: ['eagle', 'cave', { off: [5, 4] }] },
    start: ['camp', 0, -8],
    goals: [{ to: 'cave', off: [0, 5] }, { visit: ['f1', 'f2', 'f3'], each: [['chime']] }, { to: 'lookout', off: [0, 5] }],
    cues: { '46:2': [['weather', 'storm'], ['quake']], '91:4': [['say', 'player', 'Under his wings']], '91:5': [['hour', 22], ['weather', 'cloudy']], '91:11': [['angel', 'cave', 2]], '46:10': [['weather', 'clear']], '121:1': [['hour', 6]], '121:7-8': [['chime']] },
  },
  trivia: [
    ['God is our refuge and...', 'strength', 'silver', 'harvest', 'ship', 'Psalms 46:1'],
    ['Be still, and know that...', 'I am God', 'it is night', 'you are strong', 'the storm is coming', 'Psalms 46:10'],
    ['He shall give his ... charge over thee.', 'angels', 'soldiers', 'servants', 'elders', 'Psalms 91:11'],
    ['He that keepeth thee will not...', 'slumber', 'walk', 'speak', 'hear', 'Psalms 121:3'],
  ],
});

chapter('psalm_praise', {
  title: 'Make a Joyful Noise', book: 'Psalms', ref: 'Psalms 100, 139 and 150',
  intro: 'The book of Psalms ends with trumpets, harps and dancing. Everyone is invited.',
  look: { theme: 'rebekah', player: 'youth', shirt: 'b8721e', hour: 10 },
  beats: [
    ['100:1'], ['100:2'], ['100:3'],
    { goal: 'Gather the musicians from around the city (0/4).' },
    ['100:4'], ['100:5'], ['139:1'], ['139:9-10'], ['139:14'],
    { goal: 'Go up to the courts with thanksgiving.' },
    ['150:1'], ['150:3'], ['150:4'], ['150:5'],
    { goal: 'Blow the trumpets (0/5).' },
    ['150:6'],
  ],
  scene: {
    places: { city: ['town', -36, 26, { n: 12, label: 'The city' }], temple: ['temple', 6, -46, { label: "The Lord's house", gap: 28 }], court: ['spot', 6, -28], harp: ['market', 32, 20], drum: ['tent', 40, -10], horns: ['spot', 6, -20] },
    cast: { singer: ['harp', 'eve', 'b83a6a', { name: 'Singer' }], harper: ['drum', 'youth', '3a6a9a', { name: 'Harper' }], drummer: ['city', 'builder', '7a5a2a', { name: 'Drummer', off: [14, -6] }], priest: ['court', 'elder', 'e8e2d0', { name: 'Priest', off: [3, -3] }] },
    crowds: [['city', 90, 16, 6]],
    start: ['city', 16, -14],
    goals: [{ who: 'singer', off: [0, 2], do: [['follow', 'singer']] }, { to: 'court', off: [0, 3] }, { get: ['horns', 5, 'horn', 6], each: [['chime']] }],
    cues: { '100:1': [['say', 'priest', 'Make a joyful noise!']], '139:14': [['say', 'player', 'I am wonderfully made']], '150:4': [['do', 'all', 'jump']], '150:6': [['chime'], ['do', 'all', 'jump'], ['say', 'priest', 'Praise ye the Lord!']] },
  },
  trivia: [
    ['Serve the Lord with...', 'gladness', 'silence', 'fear only', 'grumbling', 'Psalms 100:2'],
    ['Fearfully and ... made.', 'wonderfully', 'quickly', 'quietly', 'slowly', 'Psalms 139:14'],
    ['Which of these is named in Psalm 150?', 'Trumpet', 'Piano', 'Violin', 'Flute of gold', 'Psalms 150:3'],
    ['Let every thing that hath breath...', 'praise the Lord', 'go to sleep', 'run home', 'keep silence', 'Psalms 150:6'],
  ],
});

chapter('proverbs_wisdom', {
  title: 'Get Wisdom', book: 'Proverbs', ref: 'Proverbs 1–4',
  intro: 'King Solomon asked God for wisdom, and wrote it down for the young. This is for you.',
  look: { theme: 'joseph', player: 'youth', shirt: '6a4a8a', hour: 9 },
  beats: [
    ['1:1'], ['1:7', 'Solomon'], ['1:8', 'Solomon'],
    { goal: 'Sit and hear your father and mother.' },
    ['2:4-5', 'Solomon'],
    { goal: 'Search for wisdom as for hidden treasure (0/5).' },
    ['3:5-6', 'Solomon'], ['3:9-10', 'Solomon'], ['3:13-14', 'Solomon'], ['3:27', 'Solomon'],
    { goal: 'Do good today: take bread to your neighbours (0/3).' },
    ['4:7', 'Solomon'], ['4:18', 'Solomon'], ['4:23', 'Solomon'],
  ],
  scene: {
    places: { house: ['village', 0, 26, { label: 'Home', n: 5 }], seat: ['tree', -8, -4], dig: ['cave', -42, -20, { label: 'Hidden treasure' }], n1: ['tent', 30, 6, { label: 'Neighbours' }], n2: ['tent', 34, -24], n3: ['tent', 8, -38] },
    cast: { father: ['seat', 'elder', '5a4a6a', { name: 'Father', off: [2, 1] }], mother: ['seat', 'eve', '7a4a5a', { name: 'Mother', off: [-2, 1] }], n1: ['n1', 'judah', '4a6a5a', { off: [0, 3] }], n2: ['n2', 'eve', '8a6a3a', { off: [0, 3] }], n3: ['n3', 'builder', '6a3a3a', { off: [0, 3] }] },
    start: ['house', 0, -12],
    goals: [{ to: 'seat', off: [0, 4] }, { get: ['dig', 5, 'gold', 7] }, { visit: ['n1', 'n2', 'n3'], off: [0, 5], each: [['put', 'bread', 'player', 1], ['chime']] }],
    cues: { '1:8': [['say', 'father', 'My son, hear'], ['say', 'mother', 'And remember']], '3:5-6': [['say', 'father', 'Trust with all thine heart'], ['chime']], '3:27': [['say', 'mother', 'Do not say, tomorrow']], '4:18': [['hour', 12]] },
  },
  trivia: [
    ['The fear of the Lord is the beginning of...', 'knowledge', 'winter', 'trouble', 'the day', 'Proverbs 1:7'],
    ['Trust in the Lord with all thine...', 'heart', 'money', 'friends', 'strength of arm', 'Proverbs 3:5'],
    ['What is the principal thing?', 'Wisdom', 'Gold', 'Food', 'A big house', 'Proverbs 4:7'],
    ['Keep thy ... with all diligence.', 'heart', 'sandals', 'sheep', 'coins', 'Proverbs 4:23'],
  ],
});

chapter('proverbs_ant', {
  title: 'Go to the Ant', book: 'Proverbs', ref: 'Proverbs 6–31',
  intro: 'Wise sayings for every day: about work, about words, about friends.',
  look: { theme: 'joseph', player: 'kate', shirt: '2a7a6a', woman: true, hour: 8 },
  beats: [
    ['6:6', 'Solomon'], ['6:7-8', 'Solomon'],
    { goal: 'Gather food in the harvest like the ant (0/6).' },
    ['10:1', 'Solomon'], ['12:22', 'Solomon'], ['15:1', 'Solomon'],
    { goal: 'Make peace between the two quarrelling neighbours.' },
    ['16:18', 'Solomon'], ['17:17', 'Solomon'], ['17:22', 'Solomon'], ['18:10', 'Solomon'], ['22:1', 'Solomon'], ['22:6', 'Solomon'],
    { goal: 'Visit the wise woman and see her good work.' },
    ['31:20'], ['31:26'], ['31:30'],
  ],
  scene: {
    places: { home: ['village', -30, 30, { label: 'Home', n: 6 }], barn: ['tent', 0, 10, { label: 'The store', col: 'b8904a' }], field: ['field', 34, 4, { label: 'Harvest', n: 30 }], quarrel: ['market', -32, -22, { label: 'The market' }], lady: ['tent', 22, -38, { label: "The wise woman's house", col: '6a3a8a' }] },
    cast: { a: ['quarrel', 'cain', '8a3a2a', { name: 'Angry man', off: [-1.5, 3] }], b: ['quarrel', 'nimrod', '3a4a7a', { name: 'Cross man', off: [1.5, 3] }], wise: ['lady', 'eve', '6a3a8a', { name: 'The wise woman', off: [0, 4] }], poor: ['lady', 'elder', '6a6a5a', { name: 'A poor man', off: [4, 6] }] },
    start: ['home', 10, -10],
    goals: [{ get: ['field', 6, 'grain', 7], each: [['chime']] }, { to: 'quarrel', off: [0, 5] }, { who: 'wise', off: [0, 2] }],
    cues: { '6:6': [['say', 'player', 'Look how the ants work!']], '12:22': [['say', 'player', 'I will tell the truth']], '15:1': [['say', 'a', 'You took my jar!'], ['say', 'player', 'A soft answer...']], '16:18': [['do', 'a', 'angry']], '17:17': [['say', 'a', 'Forgive me, friend'], ['say', 'b', 'And me'], ['chime']], '17:22': [['do', 'all', 'jump']], '31:20': [['say', 'wise', 'Come and eat'], ['put', 'bread', 'poor', 2]] },
  },
  trivia: [
    ['Which little creature does Solomon tell us to watch?', 'The ant', 'The bee', 'The mouse', 'The frog', 'Proverbs 6:6'],
    ['A soft answer turneth away...', 'wrath', 'rain', 'friends', 'sleep', 'Proverbs 15:1'],
    ['A friend loveth...', 'at all times', 'on feast days', 'when paid', 'in summer', 'Proverbs 17:17'],
    ['Train up a child in the way...', 'he should go', 'to the city', 'of riches', 'he likes best', 'Proverbs 22:6'],
  ],
});

chapter('seasons', {
  title: 'A Time for Every Purpose', book: 'Ecclesiastes', ref: 'Ecclesiastes 1–12',
  intro: 'The Preacher watched the sun rise and set, and asked what really matters.',
  look: { theme: 'laban', player: 'elder', shirt: '6a5a4a', hour: 7 },
  beats: [
    ['1:4-5', 'Preacher'], ['3:1', 'Preacher'], ['3:2', 'Preacher'],
    { goal: 'A time to plant: sow the field (0/5).' },
    ['3:4', 'Preacher'], ['3:11', 'Preacher'], ['4:9-10', 'Preacher'],
    { goal: 'Two are better than one: help your friend up.' },
    ['4:12', 'Preacher'], ['5:2', 'Preacher'], ['9:10', 'Preacher'], ['11:1', 'Preacher'],
    { goal: 'Cast your bread upon the waters (0/3).' },
    ['12:1', 'Preacher'], ['12:13', 'Preacher'],
  ],
  scene: {
    places: { home: ['village', -28, 30, { label: 'Home', n: 6 }], field: ['field', 30, 8, { label: 'The field', n: 20 }], road: ['rock', -30, -20, { label: 'The road' }], water: ['well', 26, -32, { label: 'The waters' }] },
    cast: { friend: ['road', 'judah', '4a6a7a', { name: 'A friend', off: [0, 4] }] },
    start: ['home', 10, -10],
    goals: [{ get: ['field', 5, 'grain', 6] }, { who: 'friend', off: [0, 2], do: [['rise', 'friend'], ['say', 'friend', 'Thank you!'], ['follow', 'friend']] }, { get: ['water', 3, 'bread', 5] }],
    cues: { '1:4-5': [['hour', 18]], '3:2': [['hour', 9]], '3:4': [['do', 'player', 'jump']], '4:9-10': [['lie', 'friend'], ['say', 'friend', 'Help, I fell!']], '12:1': [['hour', 19], ['chime']] },
  },
  trivia: [
    ['To every thing there is a...', 'season', 'price', 'song', 'door', 'Ecclesiastes 3:1'],
    ['Two are better than...', 'one', 'ten', 'a hundred', 'a king', 'Ecclesiastes 4:9'],
    ['A threefold cord is not quickly...', 'broken', 'tied', 'sold', 'found', 'Ecclesiastes 4:12'],
    ['When should we remember our Creator?', 'In the days of our youth', 'Only when old', 'Only at night', 'Never', 'Ecclesiastes 12:1'],
  ],
});

chapter('springtime', {
  title: 'The Winter Is Past', book: 'Song of Solomon', ref: 'Song of Solomon 2 and 8',
  intro: "Solomon's Song is a song of love. Here is its picture of spring, when everything wakes up.",
  look: { theme: 'eden', player: 'kate', shirt: 'b8508a', woman: true, hour: 9 },
  beats: [
    ['2:10'], ['2:11'], ['2:12'],
    { goal: 'Gather the flowers that appear on the earth (0/6).' },
    ['2:13'], ['2:15'],
    { goal: 'Chase the little foxes out of the vineyard (0/3).' },
    ['2:16'], ['8:7'],
  ],
  scene: {
    places: { home: ['tent', 0, 28, { label: 'Home', col: '8a5a7a' }], garden: ['tree', 26, 0, { size: 1.3, label: 'The garden', col: '5a9a3a' }], vines: ['vineyard', -30, -14, { label: 'The vineyard' }] },
    beasts: { dove: ['dove', 'garden'], f1: ['fox', 'vines', { off: [-5, 4], size: 0.7 }], f2: ['fox', 'vines', { off: [6, -3], size: 0.7 }], f3: ['fox', 'vines', { off: [1, -7], size: 0.7 }] },
    start: ['home', 0, -6],
    goals: [{ get: ['garden', 6, 'light', 7], each: [['chime']] }, { get: ['vines', 3, 'light', 8], each: [['chime']], do: [['hide', 'f1'], ['hide', 'f2'], ['hide', 'f3']] }],
    cues: { '2:11': [['weather', 'clear'], ['hour', 10]], '2:12': [['chime'], ['say', 'player', 'The singing of birds!']], '2:15': [['say', 'player', 'Little foxes spoil the vines']] },
  },
  trivia: [
    ['For, lo, the ... is past.', 'winter', 'summer', 'harvest', 'night', 'Song of Solomon 2:11'],
    ['Which bird’s voice is heard in the land?', 'The turtle dove', 'The owl', 'The raven', 'The rooster', 'Song of Solomon 2:12'],
    ['What spoils the vines?', 'The little foxes', 'The big bears', 'The sheep', 'The frogs', 'Song of Solomon 2:15'],
    ['Many waters cannot quench...', 'love', 'thirst', 'fire', 'the sun', 'Song of Solomon 8:7'],
  ],
});

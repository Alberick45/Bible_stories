// Luke: the Christmas story, the stories Jesus told, and his going up into heaven.
import { chapter } from './lib.mjs';

const LOOK = { theme: 'rebekah', player: 'youth', shirt: '2a6a5a', hour: 10 };
const jesus = (place, off) => [place, 'abel', 'f4efe2', { name: 'Jesus', off }];

chapter('luke_mary', {
  title: 'An Angel Visits Mary', book: 'Luke', ref: 'Luke 1',
  intro: 'In the little town of Nazareth, God sent the angel Gabriel to a young woman named Mary.',
  look: { ...LOOK, player: 'eve', woman: true, shirt: '2a5a9a', theme: 'eden', hour: 8 },
  beats: [
    ['1:26'], ['1:27'],
    { goal: 'You are Mary. Go home.' },
    ['1:28', 'Angel'], ['1:30', 'Angel'], ['1:31', 'Angel'], ['1:32', 'Angel'], ['1:37', 'Angel'], ['1:38', 'Mary'],
    { goal: 'Hurry to the hill country to tell Elisabeth.' },
    ['1:46-47', 'Mary'], ['1:49', 'Mary'],
  ],
  scene: {
    places: { nazareth: ['village', -28, 26, { n: 8, label: 'Nazareth' }], home: ['tent', 0, 8, { label: "Mary's home", col: '7a8aaa' }], hills: ['village', 24, -32, { n: 5, label: 'The hill country', gap: 30 }] },
    cast: { elisabeth: ['hills', 'eve', '8a5a6a', { name: 'Elisabeth', off: [-6, 9] }] },
    start: ['nazareth', 12, -8],
    goals: [{ to: 'home', off: [0, 3] }, { to: 'hills', off: [-5, 12] }],
    cues: { '1:28': [['angel', 'home', 1], ['chime']], '1:30': [['say', 'player', 'Who is it?']], '1:38': [['do', 'player', 'pray'], ['chime']], '1:46-47': [['say', 'elisabeth', 'Blessed are you!'], ['chime']] },
  },
  trivia: [
    ['What was the angel’s name?', 'Gabriel', 'Michael', 'Raphael', 'Samuel', 'Luke 1:26'],
    ['What name was the child to be given?', 'JESUS', 'John', 'David', 'Joseph', 'Luke 1:31'],
    ['With God nothing shall be...', 'impossible', 'seen', 'easy', 'small', 'Luke 1:37'],
    ['My soul doth... the Lord', 'magnify', 'forget', 'question', 'fear to name', 'Luke 1:46'],
  ],
});

chapter('nativity', {
  title: 'The Birth of Jesus', book: 'Luke', ref: 'Luke 2',
  intro: 'Joseph and Mary travelled to Bethlehem. The town was full, and there was no room at the inn.',
  look: { ...LOOK, player: 'youth', shirt: '8a7a5a', hour: 22 },
  beats: [
    ['2:4'], ['2:6'], ['2:7'],
    ['2:8'], ['2:9'], ['2:10', 'Angel'], ['2:11', 'Angel'], ['2:12', 'Angel'],
    ['2:13'], ['2:14', 'Angel'], ['2:15'],
    { goal: 'You are a shepherd boy. Go to the manger in Bethlehem.' },
    ['2:16'], ['2:19'],
    { goal: 'Tell the good news in the town (0/3).' },
    ['2:20'],
  ],
  scene: {
    places: { fields: ['field', -28, 24, { label: 'The shepherds’ fields' }], bethlehem: ['village', 6, -20, { n: 8, label: 'Bethlehem', gap: 30 }], manger: ['stable', 36, -40, { label: 'The stable' }], star: ['star', 36, -40], t1: ['spot', -6, -18], t2: ['spot', 12, -4], t3: ['well', 2, -36] },
    cast: { mary: ['manger', 'eve', '2a5a9a', { name: 'Mary', off: [-1.4, 0.7] }], joseph: ['manger', 'builder', '6a4a2a', { name: 'Joseph', off: [1.5, 0.5] }], shep: ['fields', 'elder', '7a6a4a', { name: 'Shepherd', off: [3, 2], follow: true }] },
    beasts: { s1: ['sheep', 'fields', { off: [4, 4] }], s2: ['sheep', 'fields', { off: [-4, 2] }], ox: ['cow', 'manger', { off: [2.4, -0.9] }], donkey: ['donkey', 'manger', { off: [-2.6, -0.3] }] },
    start: ['fields', 0, 0],
    goals: [{ to: 'manger', off: [0, 4] }, { visit: ['t1', 't2', 't3'], off: [0, 0], each: [['chime']] }],
    cues: { '2:9': [['angel', 'fields', 5], ['chime']], '2:13': [['angel', 'fields', 8], ['angel', 'bethlehem', 9], ['chime']], '2:15': [['say', 'shep', 'Let us go and see!']], '2:16': [['hour', 23], ['bow', 'manger', ['mary', 'joseph']]], '2:19': [['chime']], '2:20': [['hour', 23], ['stand'], ['say', 'shep', 'Glory to God!']] },
  },
  trivia: [
    ['Where did Mary lay the baby?', 'In a manger', 'In a golden bed', 'In a basket on the river', 'In a tent', 'Luke 2:7'],
    ['Why was the baby laid in a manger?', 'There was no room in the inn', 'It was the finest place', 'The king asked for it', 'It was raining', 'Luke 2:7'],
    ['Whom did the angel tell about the baby in the manger?', 'Shepherds', 'Kings', 'Soldiers', 'Fishermen', 'Luke 2:8-10'],
    ['Glory to God in the highest, and on earth...', 'peace', 'riches', 'silence', 'war', 'Luke 2:14'],
  ],
});

chapter('luke_temple', {
  title: 'The Boy Jesus in the Temple', book: 'Luke', ref: 'Luke 2',
  intro: 'When Jesus was twelve, the family went up to Jerusalem for the feast. On the way home, he was missing!',
  look: { ...LOOK, player: 'builder', shirt: '6a4a2a' },
  beats: [
    ['2:40'], ['2:42'], ['2:43'], ['2:44'],
    { goal: 'You are Joseph. Search for Jesus along the road (0/3).' },
    ['2:45'], ['2:46'], ['2:47'],
    { goal: 'Go into the temple.' },
    ['2:48', 'Mary'], ['2:49', 'Jesus'], ['2:51'], ['2:52'],
  ],
  scene: {
    places: { home: ['village', -34, 30, { n: 6, label: 'The road home' }], c1: ['camp', -16, 12, { label: 'The company' }], c2: ['market', 28, 14], c3: ['well', 22, -10], temple: ['temple', 0, -36, { label: 'The temple', gap: 30 }] },
    cast: { boy: ['temple', 'youth', 'f4efe2', { name: 'Jesus', off: [0, 9], size: 0.75 }], mary: ['home', 'eve', '2a5a9a', { name: 'Mary', off: [12, -8], follow: true }], t1: ['temple', 'elder', '4a3a6a', { name: 'Teacher', off: [-3, 9] }], t2: ['temple', 'elder', '5a4a3a', { name: 'Teacher', off: [3, 9] }] },
    start: ['home', 14, -8],
    goals: [{ visit: ['c1', 'c2', 'c3'], off: [0, 4], each: [['chime']] }, { to: 'temple', off: [0, 13] }],
    cues: { '2:44': [['say', 'mary', 'Where is Jesus?']], '2:47': [['say', 't1', 'How wise he is!']], '2:49': [['say', 'boy', 'My Father’s business'], ['chime']], '2:51': [['walk', 'boy', 'home', 10, -8]] },
  },
  trivia: [
    ['How old was Jesus at this feast?', 'Twelve', 'Five', 'Twenty', 'Thirty', 'Luke 2:42'],
    ['Where did they find him?', 'In the temple', 'In the market', 'By the river', 'In a cave', 'Luke 2:46'],
    ['What was he doing?', 'Hearing and asking the teachers questions', 'Playing', 'Sleeping', 'Building', 'Luke 2:46'],
    ['Jesus increased in wisdom and...', 'stature', 'silver', 'sheep', 'land', 'Luke 2:52'],
  ],
});

chapter('luke_samaritan', {
  title: 'The Good Samaritan', book: 'Luke', ref: 'Luke 10',
  intro: 'A man asked, “Who is my neighbour?” Jesus answered with a story.',
  look: { ...LOOK, theme: 'sodom', set: { water: false, trees: 20 }, player: 'elder', shirt: '8a5a2a', hour: 14 },
  beats: [
    ['10:25'], ['10:27'], ['10:29'], ['10:30', 'Jesus'], ['10:31', 'Jesus'], ['10:32', 'Jesus'], ['10:33', 'Jesus'],
    { goal: 'You are the Samaritan. Go to the hurt man.' },
    ['10:34', 'Jesus'],
    { goal: 'Fetch oil and wine and cloths (0/4).' },
    ['10:35', 'Jesus'], ['10:36', 'Jesus'], ['10:37'],
  ],
  scene: {
    places: { road: ['spot', -4, 30, { label: 'The road to Jericho' }], hurt: ['rock', 2, -6], packs: ['spot', 18, 8], inn: ['hall', 24, -34, { label: 'The inn', gap: 26 }] },
    cast: { man: ['hurt', 'israelite', 'b8a890', { name: 'The hurt man', off: [0, 2.5] }], priest: ['road', 'elder', 'f2ecdc', { name: 'A priest', off: [-3, -4] }], levite: ['road', 'cain', '5a5a8a', { name: 'A Levite', off: [3, -2] }], host: ['inn', 'builder', '6a5a3a', { name: 'Innkeeper', off: [0, 8] }] },
    beasts: { donkey: ['donkey', 'road', { off: [4, 4] }] },
    start: ['road', 0, 6],
    goals: [{ to: 'hurt', off: [0, 4] }, { get: ['packs', 4, 'jar', 5] }],
    cues: { '10:30': [['lie', 'man']], '10:31': [['walk', 'priest', 'inn', -10, 16]], '10:32': [['walk', 'levite', 'inn', 10, 16]], '10:33': [['walk', 'donkey', 'hurt', 3, 5]], '10:34': [['chime']], '10:35': [['rise', 'man'], ['walk', 'man', 'inn', -2, 9], ['walk', 'donkey', 'inn', 3, 10], ['say', 'host', 'I will care for him']], '10:37': [['chime']] },
  },
  trivia: [
    ['Who stopped to help the hurt man?', 'A Samaritan', 'A priest', 'A Levite', 'A king', 'Luke 10:33'],
    ['Where did he take him?', 'To an inn', 'To the temple', 'To a cave', 'To Rome', 'Luke 10:34'],
    ['What did he give the host?', 'Two pence', 'A ring', 'A lamb', 'Nothing', 'Luke 10:35'],
    ['Jesus said, Go, and do thou...', 'likewise', 'nothing', 'better than all', 'as you please', 'Luke 10:37'],
  ],
});

chapter('luke_sheep', {
  title: 'The Lost Sheep', book: 'Luke', ref: 'Luke 15',
  intro: 'Some grumbled that Jesus welcomed people who had done wrong. So he told them about a lost sheep.',
  look: { ...LOOK, theme: 'joseph', player: 'builder' },
  beats: [
    ['15:1'], ['15:2'], ['15:4', 'Jesus'],
    { goal: 'Search the hills for the lost sheep (0/3).' },
    ['15:5', 'Jesus'], ['15:6', 'Jesus'], ['15:7', 'Jesus'],
    { goal: 'Sweep the house and find the lost coin (0/5).' },
    ['15:9', 'Jesus'], ['15:10', 'Jesus'],
  ],
  scene: {
    places: { fold: ['field', -22, 22, { label: 'The ninety and nine' }], h1: ['rock', 24, 16], h2: ['spot', 30, -20], h3: ['rock', -24, -26], house: ['village', 0, -40, { n: 5, label: 'Home', gap: 26 }] },
    cast: { friend: ['house', 'cain', '8a5a2a', { name: 'Neighbour', off: [-6, 10] }] },
    beasts: { s1: ['sheep', 'fold', { off: [3, 2] }], s2: ['sheep', 'fold', { off: [-3, 1] }], s3: ['sheep', 'fold', { off: [0, -4] }], lost: ['sheep', 'h3', { off: [3, 3] }] },
    start: ['fold', 4, 6],
    goals: [{ visit: ['h1', 'h2', 'h3'], off: [0, 4], each: [['chime']] }, { get: ['house', 5, 'gold', 8] }],
    cues: { '15:5': [['follow', 'lost'], ['chime']], '15:6': [['say', 'friend', 'You found it!'], ['do', 'friend', 'jump']], '15:9': [['chime']], '15:10': [['angel', 'house', 6]] },
  },
  trivia: [
    ['How many sheep did the man have?', 'An hundred', 'Ten', 'A thousand', 'Twelve', 'Luke 15:4'],
    ['What did he do when he found it?', 'Laid it on his shoulders, rejoicing', 'Scolded it', 'Sold it', 'Tied it up', 'Luke 15:5'],
    ['There is joy in heaven over one sinner that...', 'repenteth', 'hides', 'boasts', 'sleeps', 'Luke 15:7'],
    ['What did the woman lose?', 'A piece of silver', 'A sheep', 'A lamp', 'A shoe', 'Luke 15:8-9'],
  ],
});

chapter('luke_prodigal', {
  title: 'The Son Who Came Home', book: 'Luke', ref: 'Luke 15',
  intro: 'A son took his share and left home. When it was all gone, he remembered his father.',
  look: { ...LOOK, theme: 'joseph', shirt: '8a2a6a' },
  beats: [
    ['15:11', 'Jesus'], ['15:12', 'Jesus'], ['15:13', 'Jesus'],
    { goal: 'Go off to the far country.' },
    ['15:14', 'Jesus'], ['15:15', 'Jesus'], ['15:16', 'Jesus'],
    { goal: 'Feed the animals (0/4).' },
    ['15:17', 'Jesus'], ['15:18', 'Jesus'],
    { goal: 'Get up and go home to your father.' },
    ['15:20', 'Jesus'], ['15:21', 'Jesus'], ['15:22', 'Jesus'], ['15:24', 'Jesus'],
  ],
  scene: {
    places: { home: ['village', -34, 28, { n: 6, label: "Father's house" }], far: ['town', 30, -26, { n: 8, label: 'A far country', gap: 36 }], pens: ['field', 30, 20, { label: 'The animal pens' }] },
    cast: { father: ['home', 'elder', '7a4a2a', { name: 'Father', off: [8, -6] }], brother: ['home', 'cain', '6a5a3a', { name: 'Older brother', off: [4, -2] }] },
    beasts: { g1: ['goat', 'pens', { off: [3, 2] }], g2: ['goat', 'pens', { off: [-2, -3] }] },
    start: ['home', 11, -8],
    goals: [{ to: 'far', off: [-4, 14] }, { get: ['pens', 4, 'grain', 6] }, { to: 'home', off: [14, -12] }],
    cues: { '15:12': [['say', 'player', 'Give me my share']], '15:14': [['weather', 'cloudy']], '15:17': [['say', 'player', 'At home there is bread']], '15:18': [['do', 'player', 'pray']], '15:20': [['weather', 'clear'], ['walk', 'father', 'home', 13, -11], ['chime']], '15:22': [['say', 'father', 'Bring the best robe!']], '15:24': [['do', 'father', 'jump'], ['chime']] },
  },
  trivia: [
    ['What did the younger son ask for?', 'His portion of goods', 'A new name', 'His brother’s coat', 'A horse', 'Luke 15:12'],
    ['What happened in the far country?', 'A mighty famine', 'A great flood', 'A wedding', 'A war of kings', 'Luke 15:14'],
    ['What did the father do when he saw him?', 'Ran and kissed him', 'Shut the door', 'Looked away', 'Sent a servant to chase him', 'Luke 15:20'],
    ['This my son was lost, and is...', 'found', 'gone', 'rich', 'asleep', 'Luke 15:24'],
  ],
});

chapter('luke_zacchaeus', {
  title: 'Zacchaeus in the Tree', book: 'Luke', ref: 'Luke 19',
  intro: 'Zacchaeus was rich and short, and nobody much liked him. He wanted to see Jesus.',
  look: { ...LOOK, theme: 'eden', player: 'youth', shirt: '8a2a6a' },
  beats: [
    ['19:1'], ['19:2'], ['19:3'],
    { goal: 'You are Zacchaeus. Run ahead to the sycomore tree.' },
    ['19:4'], ['19:5', 'Jesus'], ['19:6'], ['19:7'],
    { goal: 'Give back what you took (0/4).' },
    ['19:8'], ['19:9', 'Jesus'], ['19:10', 'Jesus'],
  ],
  scene: {
    places: { jericho: ['town', -30, -10, { n: 10, label: 'Jericho', gap: 36 }], tree: ['tree', 14, -18, { size: 2.2, label: 'The sycomore tree' }], house: ['hall', 28, 16, { label: "Zacchaeus' house", gap: 26 }], coins: ['spot', 16, 30] },
    cast: { jesus: jesus('jericho', [10, 6]), man: ['jericho', 'cain', '5a5a4a', { name: 'A townsman', off: [14, 10] }] },
    crowds: [['jericho', 70, 16, 5]],
    start: ['jericho', 16, 14],
    goals: [{ to: 'tree', off: [0, 3] }, { get: ['coins', 4, 'gold', 6] }],
    cues: { '19:4': [['climb', 'tree'], ['walk', 'jesus', 'tree', -2, 4]], '19:5': [['say', 'jesus', 'Zacchaeus, come down!']], '19:6': [['climbdown', 'tree'], ['walk', 'jesus', 'house', -2, 8], ['chime']], '19:7': [['say', 'man', 'With HIM? Really?']], '19:8': [['do', 'player', 'pray']], '19:9': [['say', 'jesus', 'Salvation has come here'], ['chime']] },
  },
  trivia: [
    ['Why could Zacchaeus not see Jesus?', 'He was little of stature', 'He was asleep', 'It was dark', 'He was far away at sea', 'Luke 19:3'],
    ['What did he climb?', 'A sycomore tree', 'A wall', 'A tower', 'A rock', 'Luke 19:4'],
    ['Where did Jesus say he must stay?', 'At Zacchaeus’ house', 'In the temple', 'In a boat', 'On a hill', 'Luke 19:5'],
    ['The Son of man is come to seek and to save that which was...', 'lost', 'rich', 'tall', 'proud', 'Luke 19:10'],
  ],
});

chapter('luke_emmaus', {
  title: 'The Road to Emmaus', book: 'Luke', ref: 'Luke 24',
  intro: 'Two sad friends were walking home. A stranger came and walked beside them.',
  look: { ...LOOK, player: 'elder', hour: 16 },
  beats: [
    ['24:13'], ['24:14'], ['24:15'], ['24:16'], ['24:17', 'Jesus'],
    { goal: 'Walk the road to Emmaus.' },
    ['24:27'], ['24:29'], ['24:30'], ['24:31'], ['24:32'],
    { goal: 'Run back to Jerusalem to tell the others.' },
    ['24:34'], ['24:36'],
  ],
  scene: {
    places: { jerusalem: ['town', -30, 30, { n: 9, label: 'Jerusalem', gap: 34 }], start: ['spot', -6, 12, { label: 'The road' }], emmaus: ['village', 26, -30, { n: 6, label: 'Emmaus', gap: 30 }], table: ['feast', 34, -16, { label: 'Supper' }], upper: ['hall', -34, -6, { label: 'The upper room', gap: 26 }] },
    cast: { jesus: jesus('start', [3, -1]), cleopas: ['start', 'cain', '6a5a3a', { name: 'Cleopas', off: [-3, 0], follow: true }], p1: ['upper', 'builder', '8a5a2a', { name: 'Peter', off: [-2, 6] }] },
    start: ['start', 0, 0],
    goals: [{ to: 'emmaus', off: [-2, 13], do: [['walk', 'jesus', 'table', 0, -2]] }, { to: 'upper', off: [0, 8] }],
    cues: { '24:17': [['say', 'jesus', 'Why are you so sad?']], '24:29': [['hour', 19], ['say', 'cleopas', 'Stay with us']], '24:30': [['do', 'jesus', 'pray']], '24:31': [['hide', 'jesus'], ['chime']], '24:34': [['say', 'p1', 'The Lord is risen!']], '24:36': [['show', 'jesus'], ['go', 'upper', ['jesus']], ['chime']] },
  },
  trivia: [
    ['To which village were the two walking?', 'Emmaus', 'Bethlehem', 'Nazareth', 'Jericho', 'Luke 24:13'],
    ['When did they know it was Jesus?', 'When he broke the bread', 'When he sang', 'When it rained', 'At the city gate', 'Luke 24:30-31'],
    ['Did not our... burn within us?', 'heart', 'lamp', 'bread', 'house', 'Luke 24:32'],
    ['What did Jesus say when he stood among them?', 'Peace be unto you', 'Go to sleep', 'Lock the door', 'Hide yourselves', 'Luke 24:36'],
  ],
});

chapter('luke_ascension', {
  title: 'Jesus Goes Up into Heaven', book: 'Luke', ref: 'Luke 24',
  intro: 'Jesus led his friends out as far as Bethany, and gave them one last blessing.',
  look: { ...LOOK, theme: 'eden', player: 'builder', hour: 11 },
  beats: [
    ['24:45'], ['24:46', 'Jesus'], ['24:47', 'Jesus'], ['24:49', 'Jesus'],
    { goal: 'Follow Jesus out to Bethany.' },
    ['24:50'], ['24:51'], ['24:52'],
    { goal: 'Return to the temple with great joy.' },
    ['24:53'],
  ],
  scene: {
    places: { city: ['town', -30, 26, { n: 9, label: 'Jerusalem', gap: 34 }], hill: ['spot', 18, -22, { label: 'Bethany' }], temple: ['temple', -20, -36, { label: 'The temple', gap: 30 }] },
    cast: { jesus: jesus('city', [12, -8]), d1: ['city', 'cain', '8a5a2a', { name: 'Disciple', off: [10, -12], follow: true }], d2: ['city', 'isaac', '4a6a4a', { name: 'Disciple', off: [15, -11], follow: true }] },
    start: ['city', 13, -12],
    goals: [{ to: 'hill', off: [0, 5], do: [['walk', 'jesus', 'hill', 0, 0]] }, { to: 'temple', off: [0, 13] }],
    cues: { '24:49': [['say', 'jesus', 'Wait in the city']], '24:50': [['walk', 'jesus', 'hill', 0, 0]], '24:51': [['angel', 'jesus', 9], ['hide', 'jesus'], ['chime']], '24:52': [['do', 'all', 'pray']], '24:53': [['do', 'all', 'jump'], ['chime']] },
  },
  trivia: [
    ['As far as where did Jesus lead them?', 'Bethany', 'Babylon', 'Egypt', 'Nineveh', 'Luke 24:50'],
    ['What was Jesus doing as he was parted from them?', 'Blessing them', 'Scolding them', 'Fishing', 'Sleeping', 'Luke 24:51'],
    ['How did they return to Jerusalem?', 'With great joy', 'Very sad', 'In fear', 'In silence', 'Luke 24:52'],
    ['Where were they continually praising God?', 'In the temple', 'In a cave', 'On a ship', 'In the fields', 'Luke 24:53'],
  ],
});

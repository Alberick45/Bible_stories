// Mark: quick, busy stories of what Jesus did.
import { chapter } from './lib.mjs';

const LOOK = { theme: 'rebekah', player: 'youth', shirt: '6a4a2a', hour: 10 };
const jesus = (place, off) => [place, 'abel', 'f4efe2', { name: 'Jesus', off }];

chapter('mark_fishers', {
  title: 'Fishers of Men', book: 'Mark', ref: 'Mark 1',
  intro: 'Jesus walked by the lake of Galilee and saw fishermen casting their nets.',
  look: { ...LOOK, player: 'builder', hour: 7 },
  beats: [
    ['1:14'], ['1:15', 'Jesus'], ['1:16'],
    { goal: 'Haul your net up into the boat!' },
    { goal: 'You are Simon. Gather up your nets (0/4).' },
    ['1:17', 'Jesus'], ['1:18'],
    { goal: 'Leave your nets and follow Jesus.' },
    ['1:19'], ['1:20'],
  ],
  scene: {
    places: { town: ['village', -26, 20, { n: 7, label: 'Capernaum' }], shore: ['spot', 28, 6, { label: 'Sea of Galilee' }], ship: ['ship', 46, -18], path: ['spot', 14, -30, { label: 'Follow me' }] },
    cast: { jesus: jesus('town', [16, -14]), andrew: ['shore', 'cain', '8a5a2a', { name: 'Andrew', off: [-2, 2] }], zeb: ['ship', 'elder', '5a5a4a', { name: 'Zebedee', off: [0, 2] }] },
    start: ['shore', -5, 0],
    goals: [{ act: ['haul', 'ship'] }, { get: ['shore', 4, 'wood', 5] }, { to: 'path', off: [0, 0], do: [['walk', 'andrew', 'path', 2, 2]] }],
    cues: { '1:16': [['walk', 'jesus', 'shore', -3, -2]], '1:17': [['say', 'jesus', 'Come after me!']], '1:18': [['walk', 'jesus', 'path', -2, 0], ['chime']], '1:20': [['chime']] },
  },
  trivia: [
    ['What work did Simon and Andrew do?', 'They were fishers', 'They were kings', 'They were shepherds', 'They were potters', 'Mark 1:16'],
    ['Jesus said, I will make you to become...', 'fishers of men', 'builders of walls', 'rulers of towns', 'keepers of sheep', 'Mark 1:17'],
    ['What did they leave to follow him?', 'Their nets', 'Their shoes', 'Their bread', 'Their swords', 'Mark 1:18'],
    ['Who was the brother of James?', 'John', 'Andrew', 'Simon', 'Levi', 'Mark 1:19'],
  ],
});

chapter('mark_roof', {
  title: 'Through the Roof', book: 'Mark', ref: 'Mark 2',
  intro: 'A man could not walk, and the house was too full to get in. His four friends had an idea.',
  look: { ...LOOK },
  beats: [
    ['2:1'], ['2:2'], ['2:3'],
    { goal: 'Help carry your friend to the house.' },
    ['2:4'], ['2:5', 'Jesus'],
    { goal: 'Gather ropes to let him down (0/4).' },
    { goal: 'Let your friend down on the ropes!' }, ['2:11', 'Jesus'], ['2:12'],
  ],
  scene: {
    places: { home: ['village', -32, 30, { n: 6, label: 'The far side of town' }], house: ['village', 8, -20, { n: 5, r: 9, label: 'The full house' }], ropes: ['spot', 26, -6], door: ['spot', 8, -20] },
    cast: { jesus: jesus('door', [0, -2]), sick: ['home', 'israelite', 'c8b890', { name: 'The sick man', off: [12, -8], follow: true }], f1: ['home', 'cain', '8a5a2a', { name: 'Friend', off: [10, -10], follow: true }], f2: ['home', 'builder', '4a6a4a', { name: 'Friend', off: [14, -10], follow: true }] },
    crowds: [['door', 60, 9, 3]],
    start: ['home', 12, -12],
    goals: [{ to: 'door', off: [0, 8] }, { get: ['ropes', 4, 'wood', 5] }, { act: ['lower', 'door'] }],
    cues: { '2:3': [['say', 'f1', 'Make way, please!']], '2:4': [['say', 'f2', 'Up on the roof!']], '2:5': [['walk', 'sick', 'door', 0, 0], ['lie', 'sick'], ['say', 'jesus', 'Son, you are forgiven']], '2:11': [['say', 'jesus', 'Arise, and walk!']], '2:12': [['rise', 'sick'], ['walk', 'sick', 'home', 10, -8], ['do', 'all', 'jump'], ['chime']] },
  },
  trivia: [
    ['How many carried the sick man?', 'Four', 'Two', 'Ten', 'One', 'Mark 2:3'],
    ['Why did they break up the roof?', 'They could not get near for the crowd', 'It was leaking', 'To let in light', 'To build a tower', 'Mark 2:4'],
    ['What did Jesus see?', 'Their faith', 'Their money', 'Their fine clothes', 'Their anger', 'Mark 2:5'],
    ['Jesus said, Arise, and take up thy...', 'bed', 'net', 'staff', 'coat', 'Mark 2:11'],
  ],
});

chapter('mark_storm', {
  title: 'Peace, Be Still', book: 'Mark', ref: 'Mark 4',
  intro: 'In the evening they set out across the lake. Jesus fell asleep, and a great storm arose.',
  look: { ...LOOK, hour: 19 },
  beats: [
    ['4:35', 'Jesus'], ['4:36'],
    { goal: 'Get into the ship with Jesus.' },
    ['4:37'], ['4:38'],
    { goal: 'Bail out the water (0/4).' },
    ['4:39'], ['4:40', 'Jesus'], ['4:41'],
  ],
  scene: {
    places: { town: ['village', -26, 16, { n: 6, label: 'The shore' }], dock: ['spot', 31, 0, { label: 'The ship' }], ship: ['ship', 46, 0] },
    cast: { jesus: ['ship', 'abel', 'f4efe2', { name: 'Jesus', off: [0, 5] }], d1: ['ship', 'cain', '8a5a2a', { name: 'Disciple', off: [-1.6, -1] }], d2: ['ship', 'builder', '4a6a4a', { name: 'Disciple', off: [1.6, -3] }] },
    start: ['town', 14, -8],
    goals: [{ to: 'dock', off: [0, 0], do: [['go', 'ship'], ['lie', 'jesus']] }, { get: ['ship', 4, 'jar', 2.4] }],
    cues: { '4:35': [['say', 'd1', 'To the other side!']], '4:37': [['hour', 19], ['weather', 'storm'], ['thunder'], ['quake']], '4:38': [['say', 'd2', 'Master, wake up!']], '4:39': [['hour', 19], ['rise', 'jesus'], ['say', 'jesus', 'Peace, be still.'], ['weather', 'clear'], ['chime']], '4:41': [['do', 'd1', 'pray'], ['do', 'd2', 'pray']] },
  },
  trivia: [
    ['What was Jesus doing in the storm?', 'Sleeping on a pillow', 'Rowing', 'Fishing', 'Eating', 'Mark 4:38'],
    ['What did Jesus say to the sea?', 'Peace, be still', 'Go up higher', 'Turn to wine', 'Open a path', 'Mark 4:39'],
    ['What happened next?', 'There was a great calm', 'The ship sank', 'It snowed', 'The wind grew', 'Mark 4:39'],
    ['Who obey him?', 'Even the wind and the sea', 'Only the fish', 'Only soldiers', 'Nobody', 'Mark 4:41'],
  ],
});

chapter('mark_jairus', {
  title: 'Little Girl, Get Up', book: 'Mark', ref: 'Mark 5',
  intro: 'A father named Jairus fell at Jesus’ feet. His little daughter was very ill.',
  look: { ...LOOK },
  beats: [
    ['5:22'], ['5:23'], ['5:24'],
    { goal: 'Hurry with Jesus to the house of Jairus.' },
    ['5:35'], ['5:36', 'Jesus'], ['5:39', 'Jesus'], ['5:41', 'Jesus'],
    { goal: 'Fetch something for her to eat (0/3).' },
    ['5:42'], ['5:43'],
  ],
  scene: {
    places: { lake: ['spot', -24, 30, { label: 'By the sea' }], house: ['hall', 14, -26, { label: "Jairus' house", gap: 26 }], food: ['market', 34, 4] },
    cast: { jesus: jesus('lake', [0, 0]), jairus: ['lake', 'elder', '6a3a5a', { name: 'Jairus', off: [-2, 2] }], girl: ['house', 'eve', 'd87a9a', { name: 'The little girl', off: [0, -2], size: 0.62 }], mum: ['house', 'eve', '4a7a6a', { name: 'Mother', off: [3, -1] }] },
    crowds: [['lake', 60, 12, 4]],
    start: ['lake', 4, 4],
    goals: [{ to: 'house', off: [0, 6], do: [['walk', 'jesus', 'house', -2, 2], ['walk', 'jairus', 'house', 2, 2], ['lie', 'girl']] }, { get: ['food', 3, 'bread', 5] }],
    cues: { '5:23': [['say', 'jairus', 'Please come!']], '5:36': [['say', 'jesus', 'Only believe.']], '5:41': [['say', 'jesus', 'Little girl, arise'], ['chime']], '5:42': [['rise', 'girl'], ['walk', 'girl', 'house', 2, 3], ['do', 'mum', 'jump']] },
  },
  trivia: [
    ['Who came to ask Jesus for help?', 'Jairus', 'Zacchaeus', 'Pilate', 'Nicodemus', 'Mark 5:22'],
    ['Jesus told him, Be not afraid, only...', 'believe', 'run', 'pay', 'wait outside', 'Mark 5:36'],
    ['How old was the girl?', 'Twelve years', 'Three years', 'Twenty years', 'One year', 'Mark 5:42'],
    ['What did Jesus say they should give her?', 'Something to eat', 'A new coat', 'A crown', 'A lamp', 'Mark 5:43'],
  ],
});

chapter('mark_loaves', {
  title: 'Five Loaves and Two Fishes', book: 'Mark', ref: 'Mark 6',
  intro: 'A great crowd had followed all day into a lonely place, and they were hungry.',
  look: { ...LOOK, theme: 'eden', hour: 16 },
  beats: [
    ['6:34'], ['6:35'], ['6:36'], ['6:37', 'Jesus'], ['6:38'],
    { goal: 'Find the loaves (0/5).' },
    ['6:39'], ['6:41'],
    { goal: 'Share the bread with the people (0/3).' },
    ['6:42'], ['6:43'], ['6:44'],
  ],
  scene: {
    places: { grass: ['spot', 0, -14, { label: 'The green grass' }], basket: ['spot', -28, 12], g1: ['spot', -18, -20], g2: ['spot', 18, -16], g3: ['spot', 4, -34] },
    cast: { jesus: jesus('grass', [0, 0]), d1: ['grass', 'builder', '8a5a2a', { name: 'Disciple', off: [3, 2] }] },
    crowds: [['g1', 70, 9], ['g2', 70, 9], ['g3', 70, 9]],
    start: ['grass', 5, 8],
    goals: [{ get: ['basket', 5, 'bread', 6] }, { visit: ['g1', 'g2', 'g3'], off: [0, 0], each: [['chime']] }],
    cues: { '6:37': [['say', 'jesus', 'You give them food']], '6:38': [['say', 'd1', 'Five loaves, two fishes']], '6:41': [['do', 'jesus', 'pray'], ['chime']], '6:42': [['do', 'all', 'jump']], '6:43': [['put', 'bread', 'grass', 12]] },
  },
  trivia: [
    ['How many loaves were there?', 'Five', 'Two', 'Twelve', 'Seven', 'Mark 6:38'],
    ['How many fishes?', 'Two', 'Five', 'Ten', 'None', 'Mark 6:38'],
    ['How many baskets of pieces were left?', 'Twelve', 'One', 'Three', 'Five', 'Mark 6:43'],
    ['About how many men ate?', 'Five thousand', 'Fifty', 'Five hundred', 'Twelve', 'Mark 6:44'],
  ],
});

chapter('mark_children', {
  title: 'Let the Children Come', book: 'Mark', ref: 'Mark 10',
  intro: 'Parents brought their children to Jesus. Some grown-ups tried to send them away.',
  look: { ...LOOK, theme: 'eden', player: 'youth' },
  beats: [
    ['10:13'], ['10:14', 'Jesus'],
    { goal: 'Run to Jesus with the other children.' },
    ['10:15', 'Jesus'], ['10:16'],
    { goal: 'Pick flowers for a friend (0/4).' },
    ['10:43', 'Jesus'], ['10:45', 'Jesus'],
  ],
  scene: {
    places: { town: ['village', -30, 28, { n: 7, label: 'Judaea' }], tree: ['tree', 4, -22, { size: 1.8, label: 'Under the tree' }], garden: ['vineyard', 26, -8] },
    cast: { jesus: jesus('tree', [2, 3]), grump: ['tree', 'cain', '6a5a5a', { name: 'Disciple', off: [-3, 5] }], k1: ['town', 'isaac', '8a3a3a', { name: 'Child', off: [10, -8], size: 0.6, follow: true }], k2: ['town', 'eve', 'd8a03a', { name: 'Child', off: [13, -8], size: 0.6, follow: true }] },
    start: ['town', 12, -10],
    goals: [{ to: 'tree', off: [2, 7] }, { get: ['garden', 4, 'fruit', 6] }],
    cues: { '10:13': [['say', 'grump', 'Not now, children!']], '10:14': [['say', 'jesus', 'Let them come to me!']], '10:16': [['do', 'jesus', 'wave'], ['chime']], '10:45': [['chime']] },
  },
  trivia: [
    ['What did Jesus say about the little children?', 'Suffer them to come unto me', 'Send them home', 'Make them wait', 'Keep them quiet', 'Mark 10:14'],
    ['Of such is the kingdom of...', 'God', 'Rome', 'the rich', 'Judah', 'Mark 10:14'],
    ['What did Jesus do with the children?', 'Took them in his arms and blessed them', 'Gave them money', 'Sent them to school', 'Told them to leave', 'Mark 10:16'],
    ['Whoever would be great must be your...', 'minister (servant)', 'master', 'judge', 'king', 'Mark 10:43'],
  ],
});

chapter('mark_bartimaeus', {
  title: 'Blind Bartimaeus Sees', book: 'Mark', ref: 'Mark 10',
  intro: 'A blind man sat by the road outside Jericho. He heard that Jesus was passing by.',
  look: { ...LOOK, theme: 'sodom', set: { water: false, trees: 20 }, player: 'elder' },
  beats: [
    ['10:46'], ['10:47'], ['10:48'], ['10:49'], ['10:50'],
    { goal: 'You are Bartimaeus. Get up and go to Jesus.' },
    ['10:51', 'Jesus'], ['10:52', 'Jesus'],
    { goal: 'Look at all you can see now (0/3).' },
  ],
  scene: {
    places: { jericho: ['town', -30, -20, { n: 10, label: 'Jericho', gap: 34 }], road: ['spot', 0, 22, { label: 'The roadside' }], meet: ['spot', 4, -2], s1: ['tree', 22, 6], s2: ['well', 16, -28], s3: ['spot', -20, 30] },
    cast: { jesus: jesus('meet', [0, 0]) },
    crowds: [['meet', 60, 12, 4]],
    start: ['road', 0, 0],
    goals: [{ to: 'meet', off: [0, 3] }, { visit: ['s1', 's2', 's3'], off: [0, 3], each: [['chime']] }],
    cues: { '10:47': [['say', 'player', 'Jesus, have mercy on me!']], '10:49': [['say', 'jesus', 'Call him here.']], '10:52': [['chime'], ['say', 'jesus', 'Thy faith hath made thee whole']] },
  },
  trivia: [
    ['What was the blind man’s name?', 'Bartimaeus', 'Lazarus', 'Zacchaeus', 'Jairus', 'Mark 10:46'],
    ['What did he throw off to go to Jesus?', 'His garment', 'His sandals', 'His stick', 'His bag', 'Mark 10:50'],
    ['What did he ask for?', 'To receive his sight', 'Gold', 'A house', 'A horse', 'Mark 10:51'],
    ['Jesus said, Thy... hath made thee whole', 'faith', 'money', 'friend', 'coat', 'Mark 10:52'],
  ],
});

chapter('mark_widow', {
  title: 'The Two Small Coins', book: 'Mark', ref: 'Mark 12',
  intro: 'Jesus watched people putting money into the temple treasury. One poor woman gave very little, and very much.',
  look: { ...LOOK },
  beats: [
    ['12:28'], ['12:30', 'Jesus'], ['12:31', 'Jesus'],
    { goal: 'Go to the temple.' },
    ['12:41'], ['12:42'], ['12:43', 'Jesus'], ['12:44', 'Jesus'],
    { goal: 'Do good to your neighbours (0/3).' },
  ],
  scene: {
    places: { town: ['village', -32, 28, { n: 7, label: 'Jerusalem' }], temple: ['temple', 4, -34, { label: 'The temple', gap: 30 }], n1: ['spot', -24, -4], n2: ['spot', 30, 4], n3: ['well', 6, 26] },
    cast: { jesus: jesus('temple', [-4, 13]), widow: ['temple', 'eve', '4a4a4a', { name: 'A poor widow', off: [8, 14] }], rich: ['temple', 'nimrod', '7a2a6a', { name: 'A rich man', off: [-8, 16] }] },
    crowds: [['temple', 50, 20, 11]],
    start: ['town', 14, -8],
    goals: [{ to: 'temple', off: [0, 14] }, { visit: ['n1', 'n2', 'n3'], off: [0, 0], each: [['chime']] }],
    cues: { '12:31': [['say', 'jesus', 'Love your neighbour']], '12:41': [['walk', 'rich', 'temple', 2, 8]], '12:42': [['walk', 'widow', 'temple', 0, 8], ['chime']], '12:44': [['say', 'jesus', 'She gave all she had']] },
  },
  trivia: [
    ['How should we love God?', 'With all our heart', 'A little', 'Only on feast days', 'When it is easy', 'Mark 12:30'],
    ['Thou shalt love thy neighbour as...', 'thyself', 'a stranger', 'a king', 'thy house', 'Mark 12:31'],
    ['How much did the widow put in?', 'Two mites', 'A bag of gold', 'Ten shekels', 'Nothing', 'Mark 12:42'],
    ['Why was her gift so great?', 'She gave all that she had', 'It was made of gold', 'It was very heavy', 'She gave it loudly', 'Mark 12:44'],
  ],
});

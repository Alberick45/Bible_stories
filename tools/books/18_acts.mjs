// Acts: the Holy Spirit comes, the church grows, and Paul carries the good news as far as Rome. Told gently: Stephen is
// seen looking up to heaven and no stone is thrown on screen, and nobody is shown being hurt.
import { chapter } from './lib.mjs';

const LOOK = { theme: 'rebekah', player: 'youth', shirt: '5a3a7a', hour: 10 };
const paul = (place, off, o = {}) => [place, 'judah', '7a3a2a', { name: 'Paul', off, ...o }];
const peter = (place, off, o = {}) => [place, 'cain', '8a5a2a', { name: 'Peter', off, ...o }];

chapter('acts_ascension', {
  title: 'Wait for the Promise', book: 'Acts', ref: 'Acts 1',
  intro: 'Jesus was alive again. Before he went up into heaven, he told his friends to wait for a gift.',
  look: { ...LOOK, hour: 9 },
  beats: [
    ['1:3'], ['1:4'], ['1:8', 'Jesus'],
    { goal: 'Climb the mount called Olivet with Jesus.' },
    ['1:9'], ['1:10'], ['1:11', 'Angel'],
    { goal: 'Go back to the upper room in Jerusalem.' },
    ['1:12'], ['1:14'], ['1:24'], ['1:26'],
  ],
  scene: {
    places: { city: ['town', -28, 24, { n: 10, label: 'Jerusalem' }], olivet: ['rock', 26, -28, { label: 'Mount Olivet' }], room: ['tent', -30, -18, { label: 'The upper room', col: 'b8a078' }] },
    cast: { jesus: ['olivet', 'abel', 'f4efe2', { name: 'Jesus', off: [-4, 4] }], peter: peter('olivet', [-7, 8]), john: ['olivet', 'youth', '2a5a7a', { name: 'John', off: [-2, 9] }], matthias: ['room', 'builder', '5a6a4a', { name: 'Matthias', off: [3, 3], hidden: true }] },
    crowds: [['room', 40, 12, 6]],
    start: ['city', 8, -8],
    goals: [{ to: 'olivet', off: [-4, 8] }, { to: 'room', off: [0, 5], do: [['show', 'matthias']] }],
    cues: { '1:8': [['say', 'jesus', 'You shall be witnesses!']], '1:9': [['hide', 'jesus'], ['chime']], '1:10': [['angel', 'olivet']], '1:11': [['say', 'peter', 'He will come again!']], '1:14': [['do', 'all', 'pray']], '1:26': [['chime']] },
  },
  trivia: [
    ['What were the friends of Jesus told to wait for?', 'The promise of the Father', 'A new king', 'The harvest', 'A ship', 'Acts 1:4'],
    ['You shall be... unto me', 'witnesses', 'soldiers', 'farmers', 'judges', 'Acts 1:8'],
    ['What received Jesus out of their sight?', 'A cloud', 'A boat', 'A wall', 'A tree', 'Acts 1:9'],
    ['Who was chosen to join the eleven?', 'Matthias', 'Paul', 'Stephen', 'Barnabas', 'Acts 1:26'],
  ],
});

chapter('acts_pentecost', {
  title: 'Wind and Fire', book: 'Acts', ref: 'Acts 2',
  intro: 'The friends of Jesus were all together in one place when a sound came from heaven.',
  look: { ...LOOK, hour: 8 },
  beats: [
    ['2:1'], ['2:2'], ['2:3'], ['2:4'],
    { goal: 'Run out and tell the people in the street.' },
    ['2:5'], ['2:6'], ['2:14'], ['2:38', 'Peter'],
    { goal: 'Welcome those who believed (0/6).' },
    ['2:41'], ['2:42'], ['2:47'],
  ],
  scene: {
    places: { room: ['tent', -22, -10, { label: 'The house', col: 'b8a078' }], street: ['town', 24, -20, { n: 9, label: 'Jerusalem' }], font: ['well', 22, 16] },
    cast: { peter: peter('room', [2, 4]), john: ['room', 'youth', '2a5a7a', { name: 'John', off: [-3, 3] }], mary: ['room', 'eve', '2a5a9a', { name: 'Mary', off: [0, 2] }] },
    crowds: [['street', 260, 22, 8]],
    start: ['room', 6, 8],
    goals: [{ to: 'street', off: [-10, 6], do: [['walk', 'peter', 'street', -8, 3]] }, { ring: ['font', 6, 6], each: [['chime']] }],
    cues: { '2:2': [['thunder'], ['quake']], '2:3': [['fire', 'room', 0.35, 2.4], ['chime']], '2:4': [['say', 'peter', 'Praise the Lord!'], ['say', 'john', 'Gloire a Dieu!']], '2:14': [['say', 'peter', 'Hearken to my words!']], '2:47': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['What sound filled the house?', 'A rushing mighty wind', 'A drum', 'A river', 'A lion', 'Acts 2:2'],
    ['What sat upon each of them?', 'Cloven tongues like as of fire', 'White birds', 'Crowns of leaves', 'Drops of rain', 'Acts 2:3'],
    ['Who stood up and preached?', 'Peter', 'Herod', 'Pilate', 'Thomas', 'Acts 2:14'],
    ['About how many were added that day?', 'Three thousand', 'Twelve', 'One hundred', 'Ten', 'Acts 2:41'],
  ],
});

chapter('acts_beautiful', {
  title: 'Silver and Gold Have I None', book: 'Acts', ref: 'Acts 3–5',
  intro: 'A man who had never walked sat every day at the temple gate called Beautiful, asking for coins.',
  look: { ...LOOK, hour: 15 },
  beats: [
    ['3:1'], ['3:2'], ['3:3'],
    { goal: 'You are John. Go with Peter to the gate Beautiful.' },
    ['3:4', 'Peter'], ['3:6', 'Peter'], ['3:7'], ['3:8'], ['4:2'], ['4:19', 'Peter'], ['4:20', 'Peter'],
    { goal: 'Share what you have with those in need (0/5).' },
    ['4:32'], ['4:33'], ['5:42'],
  ],
  scene: {
    places: { city: ['village', -28, 28, { n: 8 }], temple: ['temple', 4, -42, { label: 'The temple', gap: 28 }], gate: ['gate', 4, -18, { label: 'The gate Beautiful' }], store: ['market', 30, 14, { label: 'The store' }] },
    cast: { peter: peter('gate', [-8, 16]), lame: ['gate', 'israelite', 'c8b890', { name: 'The lame man', off: [3.5, 3] }], ruler: ['temple', 'elder', '4a2a5a', { name: 'A ruler', off: [-6, 10] }] },
    crowds: [['temple', 120, 20, 12]],
    start: ['city', 14, -10],
    goals: [{ to: 'gate', off: [0, 5], do: [['walk', 'peter', 'gate', 1.5, 4], ['lie', 'lame']] }, { get: ['store', 5, 'bread', 7], each: [['chime']] }],
    cues: { '3:6': [['say', 'peter', 'Rise up and walk!']], '3:7': [['rise', 'lame'], ['chime']], '3:8': [['do', 'lame', 'jump'], ['walk', 'lame', 'temple', 3, 12]], '4:2': [['say', 'ruler', 'Speak no more of Jesus!']], '4:20': [['say', 'peter', 'We cannot but speak!']] },
  },
  trivia: [
    ['What was the name of the temple gate?', 'Beautiful', 'Golden', 'Great', 'Narrow', 'Acts 3:2'],
    ['Silver and gold have I...', 'none', 'plenty', 'hidden', 'lost', 'Acts 3:6'],
    ['What did the healed man do?', 'Walked, leaped and praised God', 'Went to sleep', 'Ran away', 'Counted coins', 'Acts 3:8'],
    ['The believers were of one heart and of one...', 'soul', 'house', 'city', 'name', 'Acts 4:32'],
  ],
});

chapter('acts_stephen', {
  title: 'Stephen Looks Up', book: 'Acts', ref: 'Acts 6–8',
  intro: 'Stephen was full of faith. He cared for the widows, and he was not afraid to speak about Jesus.',
  look: { ...LOOK, player: 'builder', hour: 12 },
  beats: [
    ['6:3'], ['6:5'],
    { goal: 'You are Stephen. Take bread to the widows (0/5).' },
    ['6:8'], ['6:12'], ['6:15'], ['7:2', 'Stephen'], ['7:48', 'Stephen'], ['7:55'], ['7:56', 'Stephen'], ['7:59'], ['7:60'], ['8:2'], ['8:4'],
  ],
  scene: {
    places: { city: ['town', -28, 24, { n: 10, label: 'Jerusalem' }], widows: ['village', 24, 18, { n: 6, label: "The widows' houses" }], council: ['hall', 6, -34, { label: 'The council', gap: 26 }] },
    cast: { widow: ['widows', 'eve', '4a4a5a', { name: 'A widow', off: [0, 2] }], chief: ['council', 'elder', '4a2a5a', { name: 'High priest', off: [0, -1] }], saul: ['council', 'judah', '3a3a3a', { name: 'A young man named Saul', off: [9, 4] }] },
    crowds: [['council', 110, 18, 9]],
    start: ['city', 8, -6],
    goals: [{ get: ['widows', 5, 'bread', 8], each: [['chime']] }],
    cues: { '6:12': [['walk', 'player', 'council', 0, 6], ['go', 'council']], '6:15': [['chime']], '7:56': [['angel', 'council', 3], ['say', 'player', 'I see the heavens opened!']], '7:60': [['say', 'player', 'Lord, forgive them.'], ['do', 'player', 'pray']], '8:2': [['weather', 'cloudy']], '8:4': [['weather', 'clear']] },
  },
  trivia: [
    ['Stephen was a man full of faith and of the...', 'Holy Ghost', 'law', 'market', 'sword', 'Acts 6:5'],
    ['How did the council see his face?', 'As the face of an angel', 'Covered', 'Very angry', 'Asleep', 'Acts 6:15'],
    ['Who did Stephen see on the right hand of God?', 'Jesus', 'Moses', 'Elijah', 'Abraham', 'Acts 7:55'],
    ['What did Stephen ask God to do for the people?', 'Not to lay the sin to their charge', 'To punish them', 'To send rain', 'To give them gold', 'Acts 7:60'],
  ],
});

chapter('acts_philip', {
  title: 'Philip and the Chariot', book: 'Acts', ref: 'Acts 8',
  intro: 'An angel told Philip to walk along a desert road. A man in a chariot was reading there.',
  look: { ...LOOK, theme: 'hagar', player: 'builder', hour: 13 },
  beats: [
    ['8:26', 'Angel'], ['8:27'], ['8:29'],
    { goal: 'You are Philip. Run to the chariot!' },
    ['8:30', 'Philip'], ['8:31'], ['8:35'], ['8:36'], ['8:37'],
    { goal: 'Go down into the water and baptise him.' },
    ['8:38'], ['8:39'],
  ],
  scene: {
    places: { home: ['camp', -34, 26, { label: 'Samaria', tents: 3 }], road: ['spot', 14, -12, { label: 'The way to Gaza' }], water: ['spot', 22, -36, { label: 'A certain water' }] },
    cast: { eunuch: ['road', 'nimrod', '8a2a6a', { name: 'The man of Ethiopia', off: [0, 0] }] },
    beasts: { h1: ['horse', 'road', { off: [2, -3] }], h2: ['horse', 'road', { off: [4, -3] }] },
    start: ['home', 10, -6],
    goals: [{ who: 'eunuch', off: [-2, 1.5] }, { act: ['dip', 'water'], do: [['chime']] }],
    cues: { '8:26': [['angel', 'home']], '8:36': [['walk', 'eunuch', 'water', 4, 2], ['follow', 'h1'], ['follow', 'h2']], '8:38': [['walk', 'eunuch', 'water', 2, 1]], '8:39': [['say', 'eunuch', 'I believe!'], ['do', 'eunuch', 'jump']] },
  },
  trivia: [
    ['Who told Philip to go south?', 'The angel of the Lord', 'The king', 'A soldier', 'Peter', 'Acts 8:26'],
    ['Whose book was the man reading?', 'Esaias the prophet', 'Moses', 'Jonah', 'David', 'Acts 8:30'],
    ['Understandest thou what thou...?', 'readest', 'eatest', 'buildest', 'carriest', 'Acts 8:30'],
    ['How did the man go on his way?', 'Rejoicing', 'Weeping', 'Angry', 'Sleeping', 'Acts 8:39'],
  ],
});

chapter('acts_damascus', {
  title: 'The Light on the Road', book: 'Acts', ref: 'Acts 9',
  intro: 'Saul wanted to stop everyone who followed Jesus. Then, on the road to Damascus, a light shone.',
  look: { ...LOOK, player: 'judah', shirt: '3a3a3a', hour: 12 },
  beats: [
    ['9:1'], ['9:2'],
    { goal: 'You are Saul. Ride toward Damascus.' },
    ['9:3'], ['9:4', 'Jesus'], ['9:5', 'Jesus'], ['9:6'], ['9:8'],
    { goal: 'Let them lead you by the hand into the city.' },
    ['9:10', 'Jesus'], ['9:17', 'Ananias'], ['9:18'], ['9:20'], ['9:23'], ['9:24'],
    { goal: 'Let your friend down the wall in a basket!' },
    ['9:25'],
  ],
  scene: {
    places: { start: ['camp', -36, 34, { label: 'Jerusalem road', tents: 2 }], road: ['spot', 0, 0, { label: 'The road' }], city: ['village', 24, -30, { n: 8, label: 'Damascus' }], house: ['tent', 24, -26, { col: 'b8a078' }], wallside: ['spot', 42, -46, { label: 'The city wall' }] },
    cast: { man: ['road', 'cain', '5a4a3a', { name: 'A companion', off: [-3, 3], follow: true }], ananias: ['house', 'elder', '6a6a5a', { name: 'Ananias', off: [3, 2], hidden: true }] },
    start: ['start', 6, -6],
    goals: [{ to: 'road', off: [0, 0] }, { to: 'house', off: [0, 4] }, { act: ['basket', 'wallside'], do: [['chime']] }],
    cues: { '9:3': [['angel', 'road', 6], ['thunder']], '9:4': [['lie', 'player']], '9:6': [['rise', 'player']], '9:17': [['show', 'ananias'], ['say', 'ananias', 'Brother Saul!']], '9:18': [['chime']], '9:20': [['say', 'player', 'Jesus is the Son of God!']], '9:23': [['hour', 20]] },
  },
  trivia: [
    ['Where was Saul going?', 'Damascus', 'Bethlehem', 'Nineveh', 'Rome', 'Acts 9:3'],
    ['Saul, Saul, why persecutest thou...?', 'me', 'them', 'him', 'us', 'Acts 9:4'],
    ['Who laid hands on Saul so he could see?', 'Ananias', 'Peter', 'Stephen', 'Philip', 'Acts 9:17'],
    ['How did Saul escape from Damascus?', 'Let down by the wall in a basket', 'On a ship', 'Through a tunnel', 'On a camel', 'Acts 9:25'],
  ],
});

chapter('acts_dorcas', {
  title: 'Dorcas Gets Up', book: 'Acts', ref: 'Acts 9',
  intro: 'In Joppa lived a woman called Tabitha, or Dorcas, who made coats and clothes for others.',
  look: { ...LOOK, player: 'cain', hour: 10 },
  beats: [
    ['9:36'],
    { goal: 'Help Dorcas gather cloth for coats (0/5).' },
    ['9:37'], ['9:38'],
    { goal: 'You are Peter. Come quickly to Joppa.' },
    ['9:39'], ['9:40', 'Peter'], ['9:41'], ['9:42'],
  ],
  scene: {
    places: { town: ['village', -26, 20, { n: 7, label: 'Joppa' }], house: ['tent', 16, -24, { label: "Dorcas's house", col: 'a87a5a' }], lydda: ['camp', 36, 24, { label: 'Lydda', tents: 3 }], shore: ['spot', 30, -8] },
    cast: { dorcas: ['house', 'eve', '8a3a6a', { name: 'Dorcas', off: [0, 2] }], friend: ['house', 'eve', '4a6a8a', { name: 'A widow', off: [-3, 3] }], man: ['house', 'youth', '7a6a50', { name: 'A messenger', off: [4, 4] }] },
    start: ['town', 12, -10],
    goals: [{ get: ['house', 5, 'wood', 8], each: [['chime']] }, { to: 'house', off: [2, 5] }],
    cues: { '9:37': [['lie', 'dorcas'], ['weather', 'cloudy']], '9:38': [['walk', 'man', 'lydda', 0, 2], ['go', 'lydda']], '9:39': [['say', 'friend', 'Look at the coats she made!']], '9:40': [['say', 'player', 'Tabitha, arise'], ['rise', 'dorcas'], ['weather', 'clear'], ['chime']], '9:42': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['What was Dorcas full of?', 'Good works', 'Gold', 'Songs', 'Fear', 'Acts 9:36'],
    ['What did the widows show Peter?', 'Coats and garments she made', 'Her jewels', 'A letter', 'Her garden', 'Acts 9:39'],
    ['What did Peter say to her?', 'Tabitha, arise', 'Go to sleep', 'Follow me home', 'Sing', 'Acts 9:40'],
    ['In which town did she live?', 'Joppa', 'Jericho', 'Cana', 'Nain', 'Acts 9:36'],
  ],
});

chapter('acts_cornelius', {
  title: 'The Sheet from Heaven', book: 'Acts', ref: 'Acts 10',
  intro: 'Cornelius was a Roman captain who prayed to God. Peter was on a rooftop, feeling hungry.',
  look: { ...LOOK, player: 'cain', hour: 12 },
  beats: [
    ['10:1'], ['10:2'], ['10:3'], ['10:5', 'Angel'],
    { goal: 'You are Peter. Go up to pray.' },
    ['10:9'], ['10:11'], ['10:12'], ['10:15', 'God'], ['10:19'],
    { goal: 'Go with the men to Caesarea.' },
    ['10:25'], ['10:34', 'Peter'], ['10:35', 'Peter'], ['10:44'], ['10:48'],
  ],
  scene: {
    places: { town: ['village', -28, 22, { n: 7, label: 'Joppa' }], roof: ['spot', -10, -16, { label: 'The place of prayer' }], sheet: ['sheet', -10, -24, { hidden: true }], house: ['hall', 30, -28, { label: 'Caesarea', gap: 24 }] },
    cast: { cornelius: ['house', 'nimrod', '8a2a1a', { name: 'Cornelius', off: [0, 2] }], man: ['roof', 'builder', '6a5a40', { name: 'Men from Cornelius', off: [8, 8], hidden: true }] },
    crowds: [['house', 40, 12, 7]],
    start: ['town', 12, -8],
    goals: [{ to: 'roof', off: [0, 2], do: [['do', 'player', 'pray']] }, { to: 'house', off: [0, 6] }],
    cues: { '10:3': [['angel', 'house']], '10:11': [['show', 'sheet'], ['chime']], '10:15': [['thunder']], '10:19': [['hide', 'sheet'], ['show', 'man']], '10:25': [['say', 'cornelius', 'Welcome!'], ['lie', 'cornelius']], '10:34': [['rise', 'cornelius']], '10:44': [['chime'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['Who was Cornelius?', 'A centurion', 'A fisherman', 'A shepherd', 'A priest', 'Acts 10:1'],
    ['What came down from heaven?', 'A great sheet', 'A ladder', 'A boat', 'A crown', 'Acts 10:11'],
    ['God is no respecter of...', 'persons', 'houses', 'animals', 'seasons', 'Acts 10:34'],
    ['Where was Peter when he saw the vision?', 'On the housetop', 'In a ship', 'In a cave', 'In the temple', 'Acts 10:9'],
  ],
});

chapter('acts_angel', {
  title: 'Peter and the Angel', book: 'Acts', ref: 'Acts 12',
  intro: 'King Herod put Peter in prison. That night his friends did not stop praying.',
  look: { ...LOOK, player: 'cain', hour: 23 },
  beats: [
    ['12:4'], ['12:5'], ['12:6'], ['12:7', 'Angel'], ['12:8', 'Angel'],
    { goal: 'Follow the angel out of the prison.' },
    ['12:10'], ['12:11', 'Peter'], ['12:12'],
    { goal: 'Knock at the door of the house!' },
    ['12:14'], ['12:15'], ['12:16'], ['12:17'],
  ],
  scene: {
    places: { prison: ['prison', 0, -14, { label: 'The prison' }], lane: ['spot', 14, 8], house: ['village', -24, 26, { n: 5, label: "The house of Mary" }], door: ['gate', -14, 16] },
    cast: { g1: ['prison', 'builder', '8a2a1a', { name: 'Soldier', spear: true, off: [-2.5, 0] }], g2: ['prison', 'nimrod', '8a2a1a', { name: 'Soldier', spear: true, off: [2.5, 0] }], rhoda: ['door', 'eve', '6a8a9a', { name: 'Rhoda', off: [2, -2], size: 0.75 }], friend: ['house', 'elder', '6a5a7a', { name: 'A friend', off: [2, 2] }] },
    start: ['prison', 0, 1],
    goals: [{ to: 'lane', off: [0, 0] }, { act: ['strike', 'door', 4], do: [['chime']] }],
    cues: { '12:6': [['lie', 'g1'], ['lie', 'g2']], '12:7': [['angel', 'prison'], ['chime']], '12:10': [['fall', 'prison']], '12:14': [['say', 'rhoda', 'It is Peter!']], '12:15': [['say', 'friend', 'You are mad!']], '12:16': [['walk', 'player', 'house', 0, 3]], '12:17': [['do', 'all', 'pray']] },
  },
  trivia: [
    ['Who was praying for Peter?', 'The church', 'The soldiers', 'The king', 'Nobody', 'Acts 12:5'],
    ['What fell off from Peter\'s hands?', 'His chains', 'His ring', 'His cup', 'His staff', 'Acts 12:7'],
    ['Who heard Peter knocking?', 'Rhoda', 'Mary of Bethany', 'Lydia', 'Martha', 'Acts 12:13'],
    ['Who opened the city gate?', 'It opened of its own accord', 'A soldier', 'A porter', 'The king', 'Acts 12:10'],
  ],
});

chapter('acts_lystra', {
  title: 'Sent Out Together', book: 'Acts', ref: 'Acts 13–15',
  intro: 'The Holy Spirit told the church to send out Barnabas and Saul, who was now called Paul.',
  look: { ...LOOK, player: 'judah', shirt: '7a3a2a', hour: 9 },
  beats: [
    ['13:2'], ['13:3'], ['13:4'],
    { goal: 'You are Paul. Set out with Barnabas for Lystra.' },
    ['14:8'], ['14:9'], ['14:10', 'Paul'], ['14:11'], ['14:15', 'Paul'], ['14:17', 'Paul'],
    { goal: 'Go back and encourage the friends (0/3).' },
    ['14:22'], ['14:27'], ['15:11'],
  ],
  scene: {
    places: { antioch: ['village', -34, 30, { n: 8, label: 'Antioch' }], lystra: ['town', 20, -28, { n: 9, label: 'Lystra' }], iconium: ['village', 34, 16, { n: 6, label: 'Iconium' }], derbe: ['camp', -30, -34, { label: 'Derbe', tents: 4 }] },
    cast: { barnabas: ['antioch', 'elder', '5a6a7a', { name: 'Barnabas', off: [4, -3], follow: true }], lame: ['lystra', 'israelite', 'c8b890', { name: 'A man who never walked', off: [-6, 9] }] },
    crowds: [['lystra', 120, 18, 9]],
    start: ['antioch', 8, -6],
    goals: [{ to: 'lystra', off: [-8, 12], do: [['lie', 'lame']] }, { visit: ['iconium', 'derbe', 'antioch'], off: [0, 8], each: [['chime']] }],
    cues: { '13:2': [['chime']], '14:10': [['say', 'player', 'Stand upright on thy feet!'], ['rise', 'lame'], ['do', 'lame', 'jump']], '14:11': [['say', 'lame', 'The gods are come down!']], '14:15': [['say', 'player', 'No! We are men like you.']], '14:17': [['weather', 'rain']], '14:22': [['weather', 'clear']] },
  },
  trivia: [
    ['Who went with Paul?', 'Barnabas', 'Pilate', 'Herod', 'Caesar', 'Acts 13:2'],
    ['What did the healed man do?', 'Leaped and walked', 'Hid', 'Wept', 'Slept', 'Acts 14:10'],
    ['What did the people think Paul and Barnabas were?', 'Gods', 'Spies', 'Kings', 'Merchants', 'Acts 14:11'],
    ['What does God give from heaven, Paul said?', 'Rain and fruitful seasons', 'Iron and stone', 'Ships', 'Crowns of gold', 'Acts 14:17'],
  ],
});

chapter('acts_lydia', {
  title: 'Songs at Midnight', book: 'Acts', ref: 'Acts 16',
  intro: 'In Philippi, Lydia opened her heart. Later Paul and Silas were put in prison, and began to sing.',
  look: { ...LOOK, player: 'judah', shirt: '7a3a2a', hour: 10 },
  beats: [
    ['16:9'], ['16:13'], ['16:14'],
    { goal: 'You are Paul. Baptise Lydia by the river.' },
    ['16:15', 'Woman'], ['16:22'], ['16:23'], ['16:24'], ['16:25'],
    { goal: 'Sing praises to God in the night!' },
    ['16:26'], ['16:28', 'Paul'], ['16:30'], ['16:31', 'Paul'], ['16:34'],
  ],
  scene: {
    places: { town: ['town', -30, 24, { n: 9, label: 'Philippi' }], river: ['spot', 22, 10, { label: 'The river side' }], prison: ['prison', 4, -30, { label: 'The inner prison' }] },
    cast: { lydia: ['river', 'eve', '6a2a7a', { name: 'Lydia', off: [-3, -2] }], silas: ['river', 'elder', '5a6a7a', { name: 'Silas', off: [3, 2], follow: true }], jailer: ['prison', 'nimrod', '8a2a1a', { name: 'The jailer', off: [7, 5] }] },
    crowds: [['river', 30, 12, 8]],
    start: ['town', 16, -6],
    goals: [{ act: ['dip', 'river'], do: [['chime']] }, { act: ['raise', 'prison'] }],
    cues: { '16:22': [['go', 'prison', ['silas']], ['hour', 22]], '16:25': [['hour', 24]], '16:26': [['quake'], ['fall', 'prison'], ['thunder']], '16:28': [['say', 'player', 'We are all here!']], '16:30': [['say', 'jailer', 'What must I do?'], ['lie', 'jailer']], '16:34': [['rise', 'jailer'], ['hour', 7], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['What did Lydia sell?', 'Purple', 'Bread', 'Fish', 'Lamps', 'Acts 16:14'],
    ['What were Paul and Silas doing at midnight?', 'Praying and singing praises', 'Sleeping', 'Digging', 'Arguing', 'Acts 16:25'],
    ['What shook the prison?', 'A great earthquake', 'An army', 'A storm at sea', 'A herd of oxen', 'Acts 16:26'],
    ['Believe on the Lord Jesus Christ, and thou shalt be...', 'saved', 'rich', 'a king', 'a soldier', 'Acts 16:31'],
  ],
});

chapter('acts_athens', {
  title: 'The Unknown God', book: 'Acts', ref: 'Acts 17–18',
  intro: 'Paul came to Athens, a city full of statues. One altar was marked: TO THE UNKNOWN GOD.',
  look: { ...LOOK, theme: 'joseph', player: 'judah', shirt: '7a3a2a', hour: 11 },
  beats: [
    ['17:11'], ['17:16'], ['17:22', 'Paul'],
    { goal: 'You are Paul. Find the altar of the unknown god.' },
    ['17:23', 'Paul'], ['17:24', 'Paul'], ['17:28', 'Paul'], ['18:2'], ['18:3'],
    { goal: 'Make tents with Aquila and Priscilla.' },
    ['18:9', 'Jesus'], ['18:10', 'Jesus'], ['18:11'],
  ],
  scene: {
    places: { athens: ['hall', -24, -26, { label: 'Athens', gap: 24 }], idol1: ['idol', 10, -30], idol2: ['idol', 24, -16], altar: ['altar', 20, -34, { label: 'To the unknown God' }], corinth: ['village', -28, 30, { n: 8, label: 'Corinth' }], shop: ['tent', 24, 24, { label: 'The tent makers', col: 'c4a878' }] },
    cast: { man: ['athens', 'elder', '8a8a9a', { name: 'A man of Athens', off: [2, 8] }], aquila: ['shop', 'builder', '6a5a40', { name: 'Aquila', off: [-3, 2] }], priscilla: ['shop', 'eve', '4a6a6a', { name: 'Priscilla', off: [3, 2] }] },
    crowds: [['athens', 90, 14, 7]],
    start: ['athens', 6, 14],
    goals: [{ to: 'altar', off: [0, 4] }, { act: ['hammer', 'shop'], do: [['chime']] }],
    cues: { '17:16': [['say', 'player', 'So many idols!']], '17:22': [['say', 'man', 'What is this new teaching?']], '17:28': [['do', 'player', 'pray']], '18:2': [['go', 'shop']], '18:11': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['What did the Bereans do daily?', 'Searched the scriptures', 'Built walls', 'Counted sheep', 'Made idols', 'Acts 17:11'],
    ['What was written on the altar?', 'To the unknown God', 'To the king', 'To the sea', 'To the sun', 'Acts 17:23'],
    ['In him we live, and move, and have our...', 'being', 'houses', 'riches', 'songs', 'Acts 17:28'],
    ['What work did Paul, Aquila and Priscilla do?', 'Tentmaking', 'Fishing', 'Farming', 'Pottery', 'Acts 18:3'],
  ],
});

chapter('acts_eutychus', {
  title: 'The Boy at the Window', book: 'Acts', ref: 'Acts 19–20',
  intro: 'Paul travelled on, teaching as he went. One night in Troas he talked until very late.',
  look: { ...LOOK, player: 'judah', shirt: '7a3a2a', hour: 19 },
  beats: [
    ['19:11'], ['19:19'], ['19:20'], ['20:7'], ['20:8'],
    { goal: 'You are Paul. Light the lamps in the upper room (0/6).' },
    ['20:9'],
    { goal: 'Go down to the young man quickly!' },
    ['20:10', 'Paul'], ['20:12'], ['20:35', 'Paul'], ['20:36'],
  ],
  scene: {
    places: { town: ['village', -28, 24, { n: 7, label: 'Troas' }], house: ['hall', 4, -24, { label: 'The upper room', gap: 22 }], below: ['spot', 16, -12] },
    cast: { eutychus: ['below', 'isaac', 'b0603a', { name: 'Eutychus', off: [0, 0], size: 0.8 }], friend: ['house', 'elder', '6a6a5a', { name: 'A friend', off: [-3, 6] }] },
    crowds: [['house', 36, 10, 5]],
    start: ['house', 0, 10],
    goals: [{ get: ['house', 6, 'lamp', 7], each: [['chime']] }, { to: 'below', off: [1.5, 1] }],
    cues: { '19:19': [['fire', 'town', 1.2]], '20:7': [['hour', 22]], '20:9': [['hour', 24], ['lie', 'eutychus']], '20:10': [['say', 'player', 'Trouble not yourselves!'], ['rise', 'eutychus'], ['chime']], '20:12': [['hour', 7], ['do', 'eutychus', 'jump']], '20:36': [['do', 'all', 'pray']] },
  },
  trivia: [
    ['What was the young man\'s name?', 'Eutychus', 'Timothy', 'Titus', 'Mark', 'Acts 20:9'],
    ['Why did he fall?', 'He fell asleep', 'He was pushed', 'The house shook', 'He was dancing', 'Acts 20:9'],
    ['It is more blessed to give than to...', 'receive', 'sleep', 'travel', 'speak', 'Acts 20:35'],
    ['Where did this happen?', 'Troas', 'Rome', 'Athens', 'Jericho', 'Acts 20:6-7'],
  ],
});

chapter('acts_agrippa', {
  title: 'Paul Before the King', book: 'Acts', ref: 'Acts 21–26',
  intro: 'In Jerusalem Paul was seized and chained. But he was not ashamed to tell his story to a king.',
  look: { ...LOOK, player: 'judah', shirt: '7a3a2a', hour: 10 },
  beats: [
    ['21:13', 'Paul'], ['21:33'], ['23:11', 'Jesus'], ['23:23'],
    { goal: 'Ride with the soldiers to Caesarea.' },
    ['25:11', 'Paul'], ['25:12'], ['26:1'],
    { goal: 'Stand before King Agrippa.' },
    ['26:13', 'Paul'], ['26:19', 'Paul'], ['26:22', 'Paul'], ['26:28', 'King'], ['26:29', 'Paul'], ['26:32', 'King'],
  ],
  scene: {
    places: { jeru: ['town', -34, 28, { n: 10, label: 'Jerusalem' }], caesarea: ['village', 18, 10, { n: 7, label: 'Caesarea' }], court: ['palace', 6, -36, { label: 'The judgment hall', gap: 28 }] },
    cast: { captain: ['jeru', 'nimrod', '8a2a1a', { name: 'Chief captain', spear: true, off: [8, -6], follow: true }], agrippa: ['court', 'elder', '6a2a7a', { name: 'King Agrippa', crown: true, off: [-2, 9] }], festus: ['court', 'builder', '7a2a2a', { name: 'Festus', off: [3, 9] }] },
    start: ['jeru', 10, -8],
    goals: [{ to: 'caesarea', off: [0, 6] }, { to: 'court', off: [0, 16] }],
    cues: { '21:33': [['say', 'captain', 'Bind him with two chains!']], '23:11': [['angel', 'jeru']], '25:12': [['say', 'festus', 'To Caesar shalt thou go!']], '26:28': [['say', 'agrippa', 'Almost...']], '26:29': [['say', 'player', 'I would that all were as I am!']] },
  },
  trivia: [
    ['Who did Paul appeal to?', 'Caesar', 'Herod', 'Pilate', 'Moses', 'Acts 25:11'],
    ['Which king heard Paul?', 'Agrippa', 'Solomon', 'Ahab', 'David', 'Acts 26:1'],
    ['Almost thou persuadest me to be a...', 'Christian', 'soldier', 'sailor', 'priest', 'Acts 26:28'],
    ['I was not disobedient unto the heavenly...', 'vision', 'letter', 'king', 'city', 'Acts 26:19'],
  ],
});

chapter('acts_shipwreck', {
  title: 'Storm and Shipwreck', book: 'Acts', ref: 'Acts 27',
  intro: 'Paul was sent to Rome by ship. The winter storms were coming, and the sailors would not listen.',
  look: { ...LOOK, theme: 'laban', player: 'judah', shirt: '7a3a2a', hour: 9 },
  beats: [
    ['27:1'], ['27:10', 'Paul'],
    { goal: 'Go aboard the ship with the prisoners.' },
    ['27:14'], ['27:18'],
    { goal: 'Help the sailors: pull the ropes!' },
    ['27:20'], ['27:23', 'Paul'], ['27:24', 'Angel'], ['27:25', 'Paul'],
    { goal: 'Share bread with everyone on board (0/6).' },
    ['27:35'], ['27:41'], ['27:44'],
  ],
  scene: {
    places: { dock: ['spot', 30, 20, { label: 'The harbour' }], ship: ['ship', 48, -8], land: ['camp', -30, -30, { label: 'The island', tents: 2 }] },
    cast: { julius: ['dock', 'nimrod', '8a2a1a', { name: 'Julius the centurion', spear: true, off: [3, -2], follow: true }], sailor: ['dock', 'builder', '4a6a8a', { name: 'Master of the ship', off: [6, -4], follow: true }] },
    start: ['dock', -6, 6],
    goals: [{ to: 'ship', off: [0, 0] }, { act: ['haul', 'ship'] }, { get: ['ship', 6, 'bread', 3], each: [['chime']] }],
    cues: { '27:10': [['say', 'sailor', 'We sail anyway!']], '27:14': [['weather', 'storm'], ['thunder']], '27:20': [['hour', 22]], '27:24': [['angel', 'ship'], ['say', 'player', 'Be of good cheer!']], '27:35': [['hour', 6], ['weather', 'cloudy']], '27:41': [['quake'], ['thunder']], '27:44': [['go', 'land', ['julius', 'sailor']], ['weather', 'clear'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['Where was Paul being taken?', 'Italy', 'Egypt', 'Babylon', 'Nineveh', 'Acts 27:1'],
    ['Who stood by Paul in the night?', 'The angel of God', 'A sailor', 'The centurion', 'A fisherman', 'Acts 27:23'],
    ['Be of good...', 'cheer', 'sleep', 'gold', 'speed', 'Acts 27:25'],
    ['How did everyone reach land?', 'Swimming, or on boards from the ship', 'On camels', 'In a second ship', 'Walking on a bridge', 'Acts 27:44'],
  ],
});

chapter('acts_rome', {
  title: 'The Snake and the Road to Rome', book: 'Acts', ref: 'Acts 28',
  intro: 'Wet and cold, they all reached an island called Melita. The people there were very kind.',
  look: { ...LOOK, theme: 'laban', player: 'judah', shirt: '7a3a2a', hour: 16 },
  beats: [
    ['28:1'], ['28:2'],
    { goal: 'Gather sticks for the fire (0/6).' },
    ['28:3'], ['28:4'],
    { goal: 'Shake the viper off into the fire!' },
    ['28:5'], ['28:6'], ['28:8'], ['28:15'],
    { goal: 'Walk on into Rome.' },
    ['28:16'], ['28:30'], ['28:31'],
  ],
  scene: {
    places: { shore: ['spot', 24, 22, { label: 'Melita' }], fire: ['fire', 8, 0, { size: 1.4 }], village: ['village', -30, 20, { n: 6 }], rome: ['town', 6, -40, { n: 12, label: 'Rome', gap: 26 }] },
    cast: { native: ['fire', 'builder', '6a6a3a', { name: 'An islander', off: [3, 2] }], publius: ['village', 'elder', '8a7a5a', { name: "Publius's father", off: [6, -4] }], guard: ['shore', 'nimrod', '8a2a1a', { name: 'Soldier', spear: true, off: [3, 2], follow: true }] },
    crowds: [['fire', 40, 10, 6]],
    start: ['shore', 0, 0],
    goals: [{ get: ['shore', 6, 'wood', 9], each: [['chime']] }, { act: ['strike', 'fire', 2.6], do: [['chime']] }, { to: 'rome', off: [0, 14] }],
    cues: { '28:4': [['say', 'native', 'Look, a viper!']], '28:6': [['say', 'native', 'He is not hurt!']], '28:8': [['do', 'player', 'pray'], ['chime']], '28:15': [['do', 'all', 'jump']], '28:31': [['chime']] },
  },
  trivia: [
    ['What was the island called?', 'Melita', 'Cyprus', 'Crete', 'Patmos', 'Acts 28:1'],
    ['What came out of the fire and fastened on Paul\'s hand?', 'A viper', 'A scorpion', 'A frog', 'A locust', 'Acts 28:3'],
    ['What happened to Paul?', 'He felt no harm', 'He fell ill', 'He ran away', 'He lost his hand', 'Acts 28:5'],
    ['What did Paul preach in Rome?', 'The kingdom of God', 'The laws of Rome', 'How to sail', 'How to farm', 'Acts 28:31'],
  ],
});

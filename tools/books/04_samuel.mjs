// 1 and 2 Samuel. (The witch of Endor and the Bathsheba story are not staged; Nathan's lamb parable is.)
import { chapter } from './lib.mjs';

const DAVID = { theme: 'laban', player: 'youth', shirt: 'b0603a' };
const KING = { theme: 'rebekah', player: 'judah', shirt: '7a2a6a' };

chapter('hannah', {
  title: "Hannah's Prayer", book: '1 Samuel', ref: '1 Samuel 1–2',
  intro: 'There was a woman named Hannah who had no child, and who wept and prayed before the Lord.',
  look: { theme: 'joseph', player: 'kate', shirt: '6a4a8a', woman: true, hour: 9 },
  beats: [
    ['1:2'], ['1:8'], ['1:10-11', 'Hannah'],
    { goal: 'Go up to the house of the Lord in Shiloh and pray.' },
    ['1:12-13'], ['1:17', 'Narrator'], ['1:20'], ['1:27-28', 'Hannah'],
    { goal: 'Bring little Samuel to Eli the priest.' },
    ['2:1-2', 'Hannah'], ['2:19'], ['2:26'],
    { goal: 'Carry the little coat to Samuel.' },
  ],
  scene: {
    places: { home: ['village', -40, 34, { label: 'Ramah' }], shiloh: ['tabernacle', 8, -36, { label: 'Shiloh', gap: 26 }] },
    cast: { eli: ['shiloh', 'elder', 'd9d0b8', { name: 'Eli', off: [-3, 12] }], elkanah: ['home', 'judah', '7a5a3a', { name: 'Elkanah', off: [2, 2] }], samuel: ['home', 'youth', 'f2ecdc', { name: 'Samuel', size: 0.6, off: [0, 3], hidden: true }] },
    start: ['home', 0, -2],
    goals: [{ to: 'shiloh', off: [0, 10], do: [['do', 'player', 'pray']] }, { who: 'eli', off: [1, 2] }, { who: 'samuel', off: [0, 1.5], do: [['chime']] }],
    cues: { '1:8': [['say', 'elkanah', 'Hannah, why weepest thou?']], '1:17': [['say', 'eli', 'Go in peace']], '1:20': [['show', 'samuel'], ['follow', 'samuel']], '2:1-2': [['walk', 'samuel', 'shiloh', -2, 12], ['do', 'player', 'pray']] },
  },
  trivia: [
    ['What did Hannah ask the Lord for?', 'A son', 'A house', 'Gold', 'Rain', '1 Samuel 1:11'],
    ['Who saw her praying and thought she was drunken?', 'Eli the priest', 'Elkanah', 'Saul', 'Jesse', '1 Samuel 1:13-14'],
    ['What was her son called?', 'Samuel', 'Samson', 'Saul', 'Solomon', '1 Samuel 1:20'],
    ['What did his mother bring him year by year?', 'A little coat', 'A sling', 'A harp', 'A lamb', '1 Samuel 2:19'],
  ],
});

chapter('samuelcall', {
  title: 'Samuel, Samuel!', book: '1 Samuel', ref: '1 Samuel 3',
  intro: 'The boy Samuel served in the house of the Lord. One night, as the lamp burned low, he heard his name.',
  look: { theme: 'abram', player: 'youth', shirt: 'f2ecdc', hour: 22 },
  beats: [
    ['3:1'], ['3:3-4'],
    { goal: 'Run to Eli, for you think he called you.' },
    ['3:5'], ['3:6'],
    { goal: 'Go back to Eli a second time.' },
    ['3:8-9'],
    { goal: 'Lie down again in your place by the lamp.' },
    ['3:10', 'God'], ['3:11', 'God'], ['3:15'], ['3:18'], ['3:19-20'],
  ],
  scene: {
    places: { shiloh: ['tabernacle', 0, -30, { gap: 24 }], bed: ['spot', 6, -14], lamp: ['spot', 8, -14], eli: ['tent', -18, -6, { label: "Eli's bed" }] },
    cast: { eli: ['eli', 'elder', 'd9d0b8', { name: 'Eli', off: [2, 3] }] },
    start: ['bed', 0, 0],
    goals: [{ who: 'eli', off: [1.5, 1] }, { who: 'eli', off: [1.5, 1] }, { to: 'bed' }],
    cues: { '3:3-4': [['put', 'lamp', 'lamp', 1], ['say', 'bed', 'Samuel!'], ['chime']], '3:5': [['say', 'eli', 'I called not; lie down again']], '3:6': [['chime']], '3:8-9': [['say', 'eli', 'Say, Speak, Lord']], '3:10': [['pillar', 'lamp', true], ['do', 'player', 'pray']], '3:15': [['hour', 6.5]] },
  },
  trivia: [
    ['Whom did Samuel think was calling him?', 'Eli', 'His mother', 'A soldier', 'The king', '1 Samuel 3:5'],
    ['How many times did the Lord call before Eli understood?', 'Three', 'One', 'Seven', 'Ten', '1 Samuel 3:8'],
    ['What was Samuel told to answer?', 'Speak, Lord; for thy servant heareth', 'Who is there?', 'Go away', 'I am sleeping', '1 Samuel 3:9'],
    ['What did all Israel come to know Samuel was?', 'A prophet of the Lord', 'A king', 'A soldier', 'A shepherd', '1 Samuel 3:20'],
  ],
});

chapter('arkdagon', {
  title: 'The Ark, the Idol & the Cows', book: '1 Samuel', ref: '1 Samuel 4–6',
  intro: 'Israel carried the ark of God into battle as if it were a charm. The Philistines took it away.',
  look: { theme: 'sodom', player: 'israelite', shirt: '8a7a46', hour: 9 },
  beats: [
    ['4:10-11'], ['5:1-2'], ['5:3'],
    { goal: 'Creep into the house of Dagon early in the morning.' },
    ['5:4'], ['5:11'], ['6:7-8', 'Narrator'],
    { goal: 'Lead the two cows that pull the new cart.' },
    ['6:12'], ['6:13'],
    { goal: 'Welcome the ark home at Bethshemesh.' },
    ['7:12'],
  ],
  scene: {
    places: { dagon: ['idol', -10, -36, { label: 'House of Dagon', col: '6a8a8a' }], ark: ['ark', -5, -34], road: ['spot', 20, -10], home: ['village', 55, 35, { label: 'Bethshemesh' }], ebenezer: ['rock', -30, 30, { label: 'Ebenezer' }] },
    cast: { farmer: ['home', 'builder', '8a6a3a', { name: 'Reaper', off: [-8, -4] }] },
    beasts: { cow1: ['cow', 'ark', { off: [4, 3] }], cow2: ['cow', 'ark', { off: [6, 3] }] },
    crowds: [['home', 70, 16, 8]],
    start: ['dagon', 12, 16],
    goals: [{ to: 'dagon', off: [0, 5], do: [['fall', 'dagon']] }, { to: 'road', do: [['follow', 'cow1'], ['follow', 'cow2']] }, { to: 'home', off: [-4, 0], do: [['walk', 'cow1', 'home', -3, 1], ['walk', 'cow2', 'home', -1, 1]] }],
    cues: { '5:11': [['say', 'ark', 'Send it away!']], '6:7-8': [['say', 'cow1', 'Moo!']], '6:13': [['say', 'farmer', 'The ark is come home!'], ['do', 'all', 'jump']], '7:12': [['say', 'player', 'Hitherto hath the Lord helped us'], ['chime']] },
  },
  trivia: [
    ['What was the name of the Philistine idol?', 'Dagon', 'Baal', 'Molech', 'Chemosh', '1 Samuel 5:2'],
    ['What happened to the idol before the ark?', 'It fell on its face', 'It grew taller', 'It spoke', 'It turned to gold', '1 Samuel 5:3-4'],
    ['What pulled the cart that carried the ark home?', 'Two milking cows', 'Two horses', 'Camels', 'Donkeys', '1 Samuel 6:7'],
    ['What did Samuel call the memorial stone?', 'Ebenezer', 'Bethel', 'Gilgal', 'Peniel', '1 Samuel 7:12'],
  ],
});

chapter('saul', {
  title: 'Lost Donkeys & a New King', book: '1 Samuel', ref: '1 Samuel 8–10',
  intro: 'The people asked for a king, like all the nations. At that very time, a tall young man went looking for his father’s lost donkeys.',
  look: { theme: 'esau', player: 'nimrod', shirt: '3a5a8a', hour: 9 },
  beats: [
    ['8:5-7'], ['9:2'], ['9:3'],
    { goal: 'Search the hills for the lost donkeys (0/3).' },
    ['9:6'], ['9:15-17'],
    { goal: 'Go to the city and find the man of God.' },
    ['9:19-20', 'Samuel'], ['10:1'],
    { goal: 'Come before all the people at Mizpeh.' },
    ['10:21-22'], ['10:23'], ['10:24', 'Samuel'],
  ],
  scene: {
    places: { home: ['village', -55, 30, { label: 'Gibeah' }], hills: ['rock', 0, -55], city: ['village', 45, -20, { label: 'Ramah', gap: 26 }], mizpeh: ['camp', 0, 45, { label: 'Mizpeh' }], stuff: ['market', 14, 52] },
    cast: { servant: ['home', 'youth', '7a6a50', { name: 'Servant', off: [3, 0], follow: true }], samuel: ['city', 'elder', 'd9d0b8', { name: 'Samuel', off: [-4, 8] }] },
    beasts: { d1: ['donkey', 'hills', { off: [6, 6] }], d2: ['donkey', 'hills', { off: [-8, 3] }], d3: ['donkey', 'city', { off: [10, -10] }] },
    crowds: [['mizpeh', 220, 28, 8]],
    start: ['home', 0, 0],
    goals: [{ visit: ['hills'], off: [2, 8] }, { who: 'samuel', off: [0, 2] }, { to: 'stuff', off: [0, -4] }],
    cues: { '8:5-7': [['say', 'mizpeh', 'Make us a king!']], '9:19-20': [['say', 'samuel', 'The asses are found']], '10:1': [['do', 'player', 'pray'], ['chime']], '10:21-22': [['say', 'samuel', 'He hath hid himself!']], '10:24': [['say', 'mizpeh', 'God save the king!'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['What was Saul looking for when he met Samuel?', "His father's asses", 'A lost sheep', 'His brother', 'A well', '1 Samuel 9:3'],
    ['How tall was Saul?', 'Higher than any of the people from the shoulders upward', 'The shortest of all', 'As tall as a cedar', 'Small like a child', '1 Samuel 9:2'],
    ['What did Samuel pour upon his head?', 'Oil', 'Water', 'Milk', 'Honey', '1 Samuel 10:1'],
    ['Where was Saul when they looked for him?', 'Hiding among the stuff', 'Up a tree', 'In a cave', 'Asleep at home', '1 Samuel 10:22'],
  ],
});

chapter('jonathan', {
  title: "Jonathan's Brave Climb", book: '1 Samuel', ref: '1 Samuel 14–15',
  intro: 'The Philistines held the high rocks. Jonathan the son of Saul said to his armourbearer, let us go up.',
  look: { theme: 'moriah', player: 'youth', shirt: '3a6a5a', hour: 8, set: { relief: 1.0 } },
  beats: [
    ['14:1'], ['14:6', 'Jonathan'],
    { goal: 'Climb up to the garrison of the Philistines.' },
    ['14:10'], ['14:13'], ['14:15'], ['14:23'], ['14:24'], ['14:27'],
    { goal: 'Taste the wild honey in the wood (0/3).' },
    ['14:45', 'People'], ['15:22', 'Samuel'],
  ],
  scene: {
    places: { camp: ['camp', -30, 36, { label: "Saul's camp" }], wood: ['tree', 30, 25, { label: 'The wood', size: 1.4 }], wood2: ['tree', 44, 36, { size: 1.2 }] },
    cast: { armour: ['camp', 'isaac', '5a5a40', { name: 'Armourbearer', off: [2, -2], follow: true }], saul: ['camp', 'nimrod', '7a2a2a', { name: 'King Saul', crown: true, off: [-3, 2] }], foe: ['camp', 'cain', '5a2a2a', { name: 'Philistines', spear: true, off: [40, -110] }] },
    crowds: [['camp', 100, 22, 10]],
    start: ['camp', 4, -12],
    goals: [{ to: 'peak', off: [0, 3], do: [['quake'], ['lie', 'foe']] }, { get: ['wood', 3, 'gold', 7] }],
    cues: { '14:15': [['quake']], '14:24': [['say', 'saul', 'Let no man eat until evening!']], '14:45': [['say', 'camp', 'Shall Jonathan die? God forbid!'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['Who went with Jonathan to the Philistine garrison?', 'His armourbearer', 'His father', 'The whole army', 'David', '1 Samuel 14:6'],
    ['By how many can the Lord save?', 'By many or by few', 'Only by many', 'Only by kings', 'Only by angels', '1 Samuel 14:6'],
    ['What did Jonathan taste in the wood?', 'Honey', 'Figs', 'Bread', 'Grapes', '1 Samuel 14:27'],
    ['Samuel said to obey is better than what?', 'Sacrifice', 'Gold', 'Sleep', 'Songs', '1 Samuel 15:22'],
  ],
});

chapter('anointed', {
  title: 'The Shepherd Boy', book: '1 Samuel', ref: '1 Samuel 16',
  intro: 'God sent Samuel to Bethlehem to anoint a new king from among the sons of Jesse.',
  look: { ...DAVID, player: 'elder', shirt: 'd9d0b8', hour: 9 },
  beats: [
    ['16:1', 'God'],
    { goal: 'Go to Bethlehem with your horn of oil.' },
    ['16:4'], ['16:6'], ['16:7', 'God'], ['16:10'], ['16:11'],
    { goal: 'Look for the youngest son among the sheep.' },
    ['16:12'], ['16:13'], ['16:17-18'], ['16:21'], ['16:23'],
    { goal: 'Take the harp to the troubled king.' },
  ],
  scene: {
    places: { town: ['village', -5, -10, { label: 'Bethlehem', gap: 24 }], pasture: ['tree', 50, -40, { label: 'The pasture' }], palace: ['hall', -55, -35, { label: "Saul's house" }] },
    cast: { jesse: ['town', 'judah', '7a5a3a', { name: 'Jesse', off: [2, 4] }], eliab: ['town', 'nimrod', '8a4a3a', { name: 'Eliab', off: [-2, 5] }], david: ['pasture', 'isaac', 'b0603a', { name: 'David', size: 0.85, off: [0, 3] }], saul: ['palace', 'nimrod', '7a2a2a', { name: 'King Saul', crown: true, off: [0, -2] }] },
    beasts: { s1: ['sheep', 'pasture', { off: [3, 4] }], s2: ['sheep', 'pasture', { off: [-4, 5] }], s3: ['sheep', 'pasture', { off: [1, 7] }] },
    start: ['town', 8, 26],
    goals: [{ who: 'jesse', off: [1, 2] }, { who: 'david', off: [0, 2], do: [['follow', 'david']] }, { to: 'palace', off: [0, 2] }],
    cues: { '16:6': [['say', 'eliab', 'Here am I']], '16:11': [['say', 'jesse', 'The youngest keepeth the sheep']], '16:13': [['say', 'david', 'Me?'], ['chime'], ['do', 'david', 'pray']], '16:23': [['chime'], ['say', 'saul', 'I am refreshed']] },
  },
  trivia: [
    ['Who was David’s father?', 'Jesse', 'Saul', 'Samuel', 'Boaz', '1 Samuel 16:1'],
    ['Man looks on the outward appearance, but the Lord looks on the...', 'heart', 'clothes', 'height', 'house', '1 Samuel 16:7'],
    ['What was David doing when Samuel came?', 'Keeping the sheep', 'Fighting', 'Sleeping', 'Building', '1 Samuel 16:11'],
    ['What did David play to refresh Saul?', 'A harp', 'A trumpet', 'A drum', 'A flute', '1 Samuel 16:23'],
  ],
});

chapter('goliath', {
  title: 'David & Goliath', book: '1 Samuel', ref: '1 Samuel 17',
  intro: 'The armies of Israel and the Philistines stood on two mountains, with a valley between them. And out came a giant.',
  look: { ...DAVID, theme: 'joseph', hour: 9 },
  beats: [
    ['17:4'], ['17:8-9', 'Goliath'], ['17:11'], ['17:17', 'Narrator'],
    { goal: 'Carry the bread and parched corn to your brothers in the camp.' },
    ['17:26', 'David'], ['17:32', 'David'], ['17:33', 'Saul'], ['17:34-35', 'David'],
    { goal: 'Remember the lion! Sling a stone and save the lamb.' },
    ['17:36', 'David'],
    { goal: 'Now the bear! Sling again.' },
    ['17:37', 'David'], ['17:38-39'],
    { goal: 'Choose five smooth stones out of the brook (0/5).' },
    ['17:40'], ['17:43', 'Goliath'], ['17:45', 'David'], ['17:47', 'David'],
    { goal: 'Run toward the giant!' },
    { goal: 'Sling your stone at Goliath!' },
    ['17:49'], ['17:51'], ['17:52'],
  ],
  scene: {
    places: { home: ['village', -60, 40, { label: 'Bethlehem', n: 5 }], camp: ['camp', -15, 20, { label: 'Israel', tents: 7 }], brook: ['spot', 8, -18, { label: 'The brook' }], valley: ['spot', 14, -52, { label: 'Valley of Elah' }], foe: ['camp', 30, -110, { label: 'Philistines', tents: 8, r: 15 }] },
    cast: { saul: ['camp', 'nimrod', '7a2a2a', { name: 'King Saul', crown: true, off: [4, 2] }], eliab: ['camp', 'judah', '8a4a3a', { name: 'Eliab', off: [-4, 2] }], goliath: ['valley', 'nimrod', '4a4a52', { name: 'GOLIATH', size: 2.9, spear: true, off: [0, -10] }] },
    beasts: { lion: ['lion', 'camp', { off: [14, -10], hidden: true }], lamb: ['sheep', 'camp', { off: [12, -11], size: 0.6, hidden: true }], bear: ['bear', 'camp', { off: [15, -6], hidden: true }] },
    crowds: [['camp', 160, 30, 12], ['foe', 180, 30, 16]],
    start: ['home', 6, 0],
    goals: [{ who: 'eliab', off: [2, 2] }, { act: ['sling', 'lion'], do: [['lie', 'lion']] }, { act: ['sling', 'bear'], do: [['lie', 'bear']] }, { get: ['brook', 5, 'stone', 6], each: [['chime']] }, { to: 'valley', off: [0, 4] }, { act: ['sling', 'goliath'], do: [['lie', 'goliath'], ['quake']] }],
    cues: { '17:8-9': [['say', 'goliath', 'Choose you a man!']], '17:11': [['say', 'saul', 'Who can fight him?']], '17:32': [['say', 'saul', 'Thou art but a youth']], '17:34-35': [['show', 'lion'], ['show', 'lamb']], '17:36': [['hide', 'lion'], ['show', 'bear']], '17:37': [['hide', 'bear'], ['hide', 'lamb']], '17:43': [['say', 'goliath', 'Am I a dog?']], '17:45': [['say', 'player', 'I come in the name of the Lord!']], '17:52': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['How many smooth stones did David choose?', 'Five', 'One', 'Twelve', 'Three', '1 Samuel 17:40'],
    ['What animals had David already overcome?', 'A lion and a bear', 'A wolf and a snake', 'Two bulls', 'A crocodile', '1 Samuel 17:34-36'],
    ['In whose name did David come?', 'The name of the Lord of hosts', "King Saul's", 'His own', "Jesse's", '1 Samuel 17:45'],
    ['What did David use?', 'A sling and a stone', 'A sword', 'A bow', 'A spear', '1 Samuel 17:50'],
  ],
});

chapter('friends', {
  title: 'David & Jonathan', book: '1 Samuel', ref: '1 Samuel 18–21',
  intro: 'Jonathan loved David as his own soul. But King Saul grew jealous of the songs the people sang.',
  look: { ...DAVID, hour: 10 },
  beats: [
    ['18:1'], ['18:3-4'], ['18:7-8'],
    { goal: 'Receive Jonathan’s robe, sword and bow.' },
    ['19:10'], ['20:20-22', 'David'],
    { goal: 'Hide in the field by the stone Ezel.' },
    ['20:35-37'], ['20:41'], ['20:42', 'David'], ['21:6'],
    { goal: 'Go to the priest at Nob and ask for bread.' },
    ['22:1-2'],
    { goal: 'Flee to the cave of Adullam.' },
  ],
  scene: {
    places: { court: ['hall', -30, 25, { label: "Saul's court" }], field: ['field', 30, 20, { label: 'The field', n: 18 }], ezel: ['rock', 42, 4, { label: 'Stone Ezel' }], nob: ['tent', 40, -45, { label: 'Nob' }], cave: ['cave', -30, -55, { label: 'Adullam' }] },
    cast: { jonathan: ['court', 'youth', '3a6a5a', { name: 'Jonathan', off: [2, 4] }], saul: ['court', 'nimrod', '7a2a2a', { name: 'King Saul', crown: true, off: [0, -2] }], lad: ['field', 'isaac', '8a7a5a', { name: 'A lad', size: 0.7, off: [-4, 4] }], priest: ['nob', 'elder', 'f2ecdc', { name: 'Ahimelech', off: [2, 3] }] },
    crowds: [['cave', 90, 14, 6]],
    start: ['court', -2, 14],
    goals: [{ who: 'jonathan', off: [1, 1.5], do: [['chime']] }, { to: 'ezel', off: [2, 6] }, { who: 'priest', off: [1, 1.5] }, { to: 'cave', off: [0, 3] }],
    cues: { '18:7-8': [['say', 'saul', 'Saul his thousands?!'], ['do', 'saul', 'angry']], '19:10': [['throw', 'saul', 'player'], ['quake']], '20:35-37': [['throw', 'jonathan', 'ezel'], ['say', 'jonathan', 'Is not the arrow beyond thee?']], '20:41': [['walk', 'jonathan', 'ezel', 1, 6]], '20:42': [['say', 'jonathan', 'Go in peace']], '21:6': [['put', 'bread', 'priest', 5]] },
  },
  trivia: [
    ['Who loved David as his own soul?', 'Jonathan', 'Saul', 'Joab', 'Absalom', '1 Samuel 18:1'],
    ['What did Jonathan shoot as a secret sign?', 'Arrows', 'Stones', 'Fire', 'Doves', '1 Samuel 20:20-22'],
    ['What bread did the priest give David?', 'Hallowed bread, the shewbread', 'Manna', 'Barley cakes', 'Leavened loaves', '1 Samuel 21:6'],
    ['To which cave did David escape?', 'Adullam', 'Machpelah', 'En-rogel', 'Carmel', '1 Samuel 22:1'],
  ],
});

chapter('spared', {
  title: 'David Spares Saul', book: '1 Samuel', ref: '1 Samuel 24, 26',
  intro: 'Saul hunted David among the rocks of the wild goats. Then the king went alone into the very cave where David hid.',
  look: { ...DAVID, theme: 'hagar', hour: 14 },
  beats: [
    ['24:2'], ['24:3'], ['24:4', 'People'],
    { goal: 'Creep up quietly and cut off the skirt of Saul’s robe.' },
    ['24:5-6'], ['24:8'], ['24:11', 'David'], ['24:16-17', 'Saul'], ['26:7'],
    { goal: 'By night, go down to Saul’s camp and take his spear and water jar (0/2).' },
    ['26:12'], ['26:13'], ['26:17', 'Saul'], ['26:21', 'Saul'],
  ],
  scene: {
    places: { cave: ['cave', 0, -40, { label: 'En-gedi', gap: 20 }], rocks: ['rock', -35, 0], camp: ['camp', 45, 25, { label: "Saul's camp" }] },
    cast: { saul: ['cave', 'nimrod', '7a2a2a', { name: 'King Saul', crown: true, off: [0, 0] }], abishai: ['rocks', 'judah', '5a5a40', { name: 'Abishai', off: [3, 3], follow: true }] },
    crowds: [['camp', 120, 22, 9]],
    start: ['rocks', 6, 8],
    goals: [{ who: 'saul', off: [0, 2], do: [['chime']] }, { get: ['camp', 2, 'jar', 4] }],
    cues: { '24:4': [['say', 'abishai', 'Now is your chance!']], '24:8': [['walk', 'saul', 'cave', 0, 20]], '24:16-17': [['say', 'saul', 'Thou art more righteous than I']], '26:7': [['hour', 23], ['walk', 'saul', 'camp', 0, 0], ['lie', 'saul']], '26:13': [['hour', 6]], '26:17': [['rise', 'saul'], ['say', 'saul', 'Is this thy voice, David?']] },
  },
  trivia: [
    ['What did David cut off in the cave?', "The skirt of Saul's robe", "Saul's beard", 'A tent rope', 'A branch', '1 Samuel 24:4'],
    ['Why would David not harm Saul?', "He was the Lord's anointed", 'He was too strong', 'David had no sword', 'It was night', '1 Samuel 24:6'],
    ['What did David take from beside the sleeping king?', 'His spear and his cruse of water', 'His crown', 'His shoes', 'His ring', '1 Samuel 26:12'],
    ['What did Saul admit?', 'I have sinned', 'I did nothing wrong', 'You are my enemy', 'I will fight you', '1 Samuel 26:21'],
  ],
});

chapter('abigail', {
  title: 'Abigail the Peacemaker', book: '1 Samuel', ref: '1 Samuel 25',
  intro: 'A rich and churlish man named Nabal had a wise and beautiful wife. Her name was Abigail.',
  look: { theme: 'rebekah', player: 'kate', shirt: '2e6a5a', woman: true, hour: 10 },
  beats: [
    ['25:3'], ['25:5-6', 'David'], ['25:10-11', 'Narrator'], ['25:13'], ['25:14'],
    { goal: 'Load loaves, raisins and figs for David’s men (0/6).' },
    ['25:18-19'], ['25:23'],
    { goal: 'Ride out to meet David before he comes.' },
    ['25:24', 'Woman'], ['25:28', 'Woman'], ['25:32-33', 'David'], ['25:35'],
  ],
  scene: {
    places: { home: ['village', -30, 30, { label: 'Carmel', n: 6 }], store: ['feast', -14, 20], meet: ['rock', 45, -35, { label: "David's covert" }] },
    cast: { nabal: ['home', 'nimrod', '8a5a2a', { name: 'Nabal', off: [-2, 2] }], david: ['meet', 'youth', 'b0603a', { name: 'David', off: [-3, 6] }] },
    beasts: { donkey: ['donkey', 'store', { off: [3, 2] }] },
    crowds: [['meet', 80, 14, 9]],
    start: ['home', 4, -2],
    goals: [{ get: ['store', 6, 'bread', 7] }, { who: 'david', off: [1, 2], do: [['do', 'player', 'pray']] }],
    cues: { '25:10-11': [['say', 'nabal', 'Who is David?']], '25:13': [['say', 'david', 'Gird on your swords!']], '25:18-19': [['follow', 'donkey']], '25:32-33': [['say', 'david', 'Blessed be thy advice']], '25:35': [['say', 'david', 'Go up in peace'], ['chime']] },
  },
  trivia: [
    ['Who was Abigail’s husband?', 'Nabal', 'David', 'Uriah', 'Boaz', '1 Samuel 25:3'],
    ['What did she take to David’s men?', 'Bread, wine, sheep, raisins and figs', 'Swords', 'Gold crowns', 'Nothing', '1 Samuel 25:18'],
    ['What did Abigail help David not to do?', 'Shed blood and avenge himself', 'Sing', 'Eat', 'Travel', '1 Samuel 25:33'],
    ['David blessed her for her...', 'advice', 'money', 'house', 'songs', '1 Samuel 25:33'],
  ],
});

chapter('gilboa', {
  title: 'How Are the Mighty Fallen', book: '1 Samuel', ref: '1 Samuel 30 – 2 Samuel 2',
  intro: 'While David was away, raiders burned his town and carried off the families.',
  look: { ...DAVID, theme: 'peniel', player: 'judah', hour: 8 },
  beats: [
    ['30:1-2'], ['30:6'], ['30:8'],
    { goal: 'Pursue the raiders and bring every family home (0/5).' },
    ['30:18-19'], ['30:24', 'David'], ['31:6'], ['1:17', 'Narrator', '2 Samuel'], ['1:23', 'David', '2 Samuel'], ['1:26', 'David', '2 Samuel'],
    { goal: 'Go up to Hebron, where Judah will crown you.' },
    ['2:4', 'Narrator', '2 Samuel'],
  ],
  scene: {
    places: { ziklag: ['village', -35, 30, { label: 'Ziklag' }], raiders: ['camp', 45, -45, { label: 'Raiders', tents: 5 }], hebron: ['village', -30, -55, { label: 'Hebron', gap: 30 }] },
    cast: { joab: ['ziklag', 'nimrod', '5a5a40', { name: 'Joab', off: [3, 2], follow: true }] },
    crowds: [['ziklag', 60, 18, 12], ['hebron', 130, 20, 14]],
    start: ['ziklag', 0, -4],
    goals: [{ get: ['raiders', 5, 'light', 12], each: [['chime']] }, { to: 'hebron', off: [0, 6] }],
    cues: { '30:1-2': [['fire', 'ziklag', 2.5]], '30:6': [['do', 'player', 'pray']], '1:17': [['weather', 'rain'], ['do', 'all', 'pray']], '2:4': [['weather', 'clear'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['How did David help himself when greatly distressed?', 'He encouraged himself in the Lord his God', 'He slept', 'He fled to Egypt', 'He gave up', '1 Samuel 30:6'],
    ['How much did David recover?', 'All', 'Half', 'Nothing', 'Only the sheep', '1 Samuel 30:19'],
    ['Who were lovely and pleasant in their lives?', 'Saul and Jonathan', 'Cain and Abel', 'Moses and Aaron', 'Ruth and Naomi', '2 Samuel 1:23'],
    ['Where did the men of Judah anoint David king?', 'Hebron', 'Jericho', 'Bethel', 'Gilgal', '2 Samuel 2:1-4'],
  ],
});

chapter('jerusalem', {
  title: 'David Brings Up the Ark', book: '2 Samuel', ref: '2 Samuel 5–7',
  intro: 'David was now king over all Israel. He took the stronghold of Zion, and called it the city of David.',
  look: { ...KING, hour: 10 },
  beats: [
    ['5:3-4'], ['5:7'], ['5:10'], ['6:2'],
    { goal: 'Go down with the people to fetch the ark of God.' },
    ['6:5'], ['6:6-7'], ['6:12'], ['6:14-15'],
    { goal: 'Dance before the ark all the way to Jerusalem (0/6).' },
    ['6:17'], ['6:19'], ['7:2', 'David'], ['7:12-13', 'God'], ['7:18', 'David'],
    { goal: 'Go in and sit before the Lord to give thanks.' },
  ],
  scene: {
    places: { city: ['town', 30, -40, { label: 'Jerusalem', gap: 30, n: 12, r: 16 }], house: ['hall', 30, -40, { gap: 0 }], start: ['village', -50, 36, { label: 'Kirjathjearim', n: 5 }], ark: ['ark', -36, 26], tent: ['tent', 8, -20, { col: '8a4a6a' }] },
    cast: { p1: ['ark', 'elder', 'f2ecdc', { name: 'Priest', off: [-2, 0] }], p2: ['ark', 'israelite', 'f2ecdc', { off: [2, 0] }], nathan: ['house', 'builder', '6a6a6a', { name: 'Nathan', off: [4, 2] }] },
    crowds: [['start', 150, 26, 10], ['city', 200, 34, 18]],
    start: ['city', 0, 12],
    goals: [{ to: 'ark', off: [0, 4], do: [['follow', 'p1'], ['follow', 'p2']] }, { visit: ['tent'], off: [0, 3], each: [['do', 'player', 'jump'], ['chime']] }, { to: 'house', off: [0, -1], do: [['do', 'player', 'pray']] }],
    cues: { '5:3-4': [['say', 'player', 'King over all Israel']], '6:5': [['chime'], ['do', 'all', 'jump']], '6:6-7': [['thunder']], '6:14-15': [['say', 'p1', 'Sound the trumpets!'], ['do', 'player', 'jump']], '6:19': [['put', 'bread', 'tent', 6]], '7:12-13': [['say', 'nathan', 'Thus saith the Lord']] },
  },
  trivia: [
    ['What did David call the stronghold of Zion?', 'The city of David', 'New Egypt', 'Bethel', 'Salem of Saul', '2 Samuel 5:7'],
    ['What did David do before the Lord with all his might?', 'Danced', 'Slept', 'Wept', 'Ran away', '2 Samuel 6:14'],
    ['What did David want to build for the Lord?', 'A house', 'A tower', 'A boat', 'A wall', '2 Samuel 7:2-5'],
    ['Who did God say would build the house?', "David's son after him", "Saul's son", 'Nathan', 'The priests', '2 Samuel 7:12-13'],
  ],
});

chapter('mephibosheth', {
  title: 'Kindness for Mephibosheth', book: '2 Samuel', ref: '2 Samuel 9',
  intro: 'David remembered his promise to his friend Jonathan, and asked if anyone of that family was still alive.',
  look: { ...KING, hour: 11 },
  beats: [
    ['9:1', 'David'], ['9:3'],
    { goal: 'Send to Lodebar and find Jonathan’s son.' },
    ['9:6'], ['9:7', 'David'], ['9:8'],
    { goal: 'Set a place for him at your own table (0/4).' },
    ['9:9-10', 'David'], ['9:11'], ['9:13'],
  ],
  scene: {
    places: { palace: ['hall', 10, -35, { label: 'Jerusalem', gap: 24 }], table: ['feast', 24, -20], lodebar: ['village', -55, 25, { label: 'Lodebar', n: 4 }] },
    cast: { ziba: ['palace', 'builder', '8a7a5a', { name: 'Ziba', off: [-3, 4] }], mephi: ['lodebar', 'youth', '5a5a7a', { name: 'Mephibosheth', off: [0, 2] }] },
    start: ['palace', 0, 2],
    goals: [{ who: 'mephi', off: [0, 2], do: [['follow', 'mephi']] }, { get: ['table', 4, 'bread', 5] }],
    cues: { '9:3': [['say', 'ziba', 'Jonathan hath yet a son']], '9:7': [['walk', 'mephi', 'table', 0, 2], ['say', 'player', 'Fear not']], '9:13': [['do', 'mephi', 'jump'], ['chime']] },
  },
  trivia: [
    ['For whose sake did David show kindness?', "Jonathan's", "Goliath's", "Nabal's", "Eli's", '2 Samuel 9:1'],
    ['What was wrong with Mephibosheth?', 'He was lame on his feet', 'He was blind', 'He could not speak', 'Nothing', '2 Samuel 9:3'],
    ['What did David give back to him?', "All the land of Saul his grandfather", 'A sword', 'A horse', 'A boat', '2 Samuel 9:7'],
    ['Where did Mephibosheth eat?', "At the king's table", 'In the field', 'Alone at home', 'In the temple', '2 Samuel 9:13'],
  ],
});

chapter('nathan', {
  title: "Nathan's Little Lamb", book: '2 Samuel', ref: '2 Samuel 12',
  intro: 'King David had done a great wrong. God sent the prophet Nathan to him, with a story.',
  look: { theme: 'rebekah', player: 'builder', shirt: '6a6a6a', hour: 12 },
  beats: [
    ['12:1'],
    { goal: 'Go in to the king with your story.' },
    ['12:2-3'], ['12:4'], ['12:5', 'David'],
    { goal: 'Find the poor man’s one little lamb.' },
    ['12:7', 'Narrator'], ['12:9', 'God'], ['12:13', 'David'], ['12:24-25'],
  ],
  scene: {
    places: { palace: ['hall', 0, -38, { label: 'The king', gap: 24 }], hut: ['tent', -40, 20, { label: 'The poor man', col: '8a7a5a' }], rich: ['village', 40, 20, { label: 'The rich man', n: 5 }] },
    cast: { david: ['palace', 'judah', '7a2a6a', { name: 'King David', crown: true, off: [0, -2] }], poor: ['hut', 'builder', '7a6a50', { name: 'Poor man', off: [2, 2] }], richman: ['rich', 'nimrod', '8a5a2a', { name: 'Rich man', off: [0, 2] }] },
    beasts: { lamb: ['sheep', 'hut', { off: [-2, 3], size: 0.6 }], f1: ['sheep', 'rich', { off: [5, 5] }], f2: ['sheep', 'rich', { off: [8, 2] }], f3: ['sheep', 'rich', { off: [3, 9] }] },
    start: ['palace', 6, 24],
    goals: [{ who: 'david', off: [0, 3] }, { to: 'hut', off: [-2, 4], do: [['say', 'lamb', 'Baa!']] }],
    cues: { '12:4': [['walk', 'richman', 'hut', 3, 3]], '12:5': [['do', 'david', 'angry']], '12:7': [['say', 'player', 'Thou art the man']], '12:13': [['do', 'david', 'pray'], ['weather', 'cloudy']], '12:24-25': [['weather', 'clear'], ['chime']] },
  },
  trivia: [
    ['Which prophet told David the story?', 'Nathan', 'Samuel', 'Elijah', 'Gad', '2 Samuel 12:1'],
    ['What did the poor man have?', 'One little ewe lamb', 'Many flocks', 'A vineyard', 'A golden cup', '2 Samuel 12:3'],
    ['What did Nathan say to David?', 'Thou art the man', 'Well done', 'Long live the king', 'Go and fight', '2 Samuel 12:7'],
    ['What did David answer?', 'I have sinned against the Lord', 'It was not me', 'Who are you?', 'Leave me', '2 Samuel 12:13'],
  ],
});

chapter('absalom', {
  title: 'Absalom in the Oak', book: '2 Samuel', ref: '2 Samuel 14–18, 23',
  intro: 'David’s handsome son Absalom stole the hearts of the people, and rose up against his own father.',
  look: { ...KING, theme: 'peniel', hour: 9 },
  beats: [
    ['14:25-26'], ['15:6'], ['15:14', 'David'],
    { goal: 'Cross the brook Kidron and go up mount Olivet, weeping.' },
    ['15:30'], ['18:5', 'David'], ['18:9'], ['18:33', 'David'], ['23:15-16'],
    { goal: 'Bring water from the well of Bethlehem (0/3).' },
    ['23:17'], ['22:2-3', 'David'],
  ],
  scene: {
    places: { city: ['town', -20, 30, { label: 'Jerusalem', n: 10 }], wood: ['tree', 50, -10, { label: 'Wood of Ephraim', size: 2.0 }], well: ['well', 30, 40, { label: 'Well of Bethlehem' }] },
    cast: { absalom: ['city', 'cain', '8a2a4a', { name: 'Absalom', off: [8, -2] }], mighty: ['city', 'nimrod', '5a5a40', { name: 'Mighty man', off: [-4, 2], follow: true }] },
    crowds: [['city', 100, 24, 16]],
    start: ['city', 0, -6],
    goals: [{ to: 'peak', off: [0, 4] }, { get: ['well', 3, 'jar', 6] }],
    cues: { '15:6': [['say', 'absalom', 'I would do you justice']], '18:9': [['walk', 'absalom', 'wood', 0, 1]], '18:33': [['weather', 'rain'], ['do', 'player', 'pray'], ['hide', 'absalom']], '23:15-16': [['weather', 'clear']], '22:2-3': [['chime'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['What was Absalom famous for?', 'His beauty and his hair', 'His great height', 'His singing', 'His riches', '2 Samuel 14:25-26'],
    ['What caught Absalom as he rode?', 'The boughs of a great oak', 'A net', 'A river', 'A wall', '2 Samuel 18:9'],
    ['What did David cry for his son?', 'O my son Absalom!', 'Well done!', 'Long live Absalom!', 'He is no son of mine', '2 Samuel 18:33'],
    ['David called the Lord his rock and his...', 'fortress', 'harp', 'throne', 'field', '2 Samuel 22:2'],
  ],
});

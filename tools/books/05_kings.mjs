// 1 and 2 Kings. (The bears of 2 Kings 2, the siege famine of 2 Kings 6 and Jezebel's end are left out.)
import { chapter } from './lib.mjs';

const PROPHET = { theme: 'moriah', player: 'elder', shirt: '7a5a38' };

chapter('solomon', {
  title: "Solomon's Wisdom", book: '1 Kings', ref: '1 Kings 1, 3–4',
  intro: 'David was old, and his son Solomon was chosen to be king after him.',
  look: { theme: 'rebekah', player: 'youth', shirt: '7a2a6a', hour: 8 },
  beats: [
    ['1:33-34', 'David'],
    { goal: 'Ride the king’s mule down to Gihon to be anointed.' },
    ['1:39'], ['3:5', 'God'], ['3:7', 'Solomon'], ['3:9', 'Solomon'], ['3:11-12', 'God'], ['3:17-18', 'Woman'], ['3:22', 'Woman'], ['3:24', 'King'],
    { goal: 'Look into both women’s eyes to find the true mother.' },
    ['3:25-26'], ['3:27', 'King'], ['3:28'],
    { goal: 'Solomon spoke of trees and beasts: find them in your garden (0/4).' },
    ['4:29'], ['4:33-34'],
  ],
  scene: {
    places: { gihon: ['well', -40, 28, { label: 'Gihon' }], palace: ['hall', 0, -36, { label: "Solomon's house", gap: 24 }], g1: ['tree', 30, 30, { label: 'Cedar', col: '2f5a34', size: 1.6 }], g2: ['tree', 46, 4, { col: '6a7a4a' }], g3: ['vineyard', 34, -30], g4: ['rock', -30, -20] },
    cast: { zadok: ['gihon', 'elder', 'f2ecdc', { name: 'Zadok the priest', off: [2, 2] }], w1: ['palace', 'eve', '8a3a3a', { name: 'First woman', off: [-3, 2] }], w2: ['palace', 'eve', '3a5a8a', { name: 'Second woman', off: [3, 2] }], guard: ['palace', 'nimrod', '6a5a3a', { name: 'Guard', off: [-5, -1], spear: true }] },
    beasts: { mule: ['donkey', 'palace', { off: [6, 16] }], l1: ['lion', 'g4', { off: [3, 3] }], d1: ['deer', 'g2', { off: [2, 4] }] },
    crowds: [['gihon', 140, 22, 7]],
    start: ['palace', 6, 20],
    goals: [{ to: 'gihon', off: [0, 3], do: [['chime']] }, { visit: ['palace'], off: [0, 3] }, { visit: ['g1', 'g2', 'g3', 'g4'], off: [0, 5], each: [['chime']] }],
    cues: { '1:39': [['say', 'gihon', 'God save king Solomon!'], ['do', 'all', 'jump']], '3:9': [['do', 'player', 'pray']], '3:11-12': [['pillar', 'palace', false], ['chime']], '3:17-18': [['say', 'w1', 'The child is mine!']], '3:22': [['say', 'w2', 'No, mine!']], '3:24': [['say', 'guard', 'Here is the sword']], '3:25-26': [['say', 'w1', 'Give her the child, only let it live!']], '3:27': [['say', 'w1', 'My baby!'], ['chime']] },
  },
  trivia: [
    ['What did Solomon ask God for?', 'An understanding heart', 'Riches', 'A long life', 'Victory', '1 Kings 3:9'],
    ['How did Solomon find the true mother?', 'She would not let the child be harmed', 'She shouted loudest', 'She had a letter', 'She was older', '1 Kings 3:25-27'],
    ['What animal did Solomon ride to be anointed?', "King David's mule", 'A white horse', 'A camel', 'An elephant', '1 Kings 1:33'],
    ['What did Solomon speak of?', 'Trees, beasts, birds and fishes', 'Only war', 'Only gold', 'Ships', '1 Kings 4:33'],
  ],
});

chapter('temple', {
  title: 'The House of the Lord', book: '1 Kings', ref: '1 Kings 5–8',
  intro: 'Solomon had rest on every side, and he set his heart to build a house for the name of the Lord.',
  look: { theme: 'joseph', player: 'builder', shirt: '8a7a5a', hour: 9 },
  beats: [
    ['5:5', 'Solomon'], ['5:6', 'Solomon'],
    { goal: 'Carry cedar logs from Lebanon (0/6).' },
    ['6:7'], ['6:14'], ['6:21'],
    { goal: 'Bring gold to cover the inside of the house (0/5).' },
    ['6:38'], ['8:6'], ['8:10-11'], ['8:22-23', 'Narrator'], ['8:27', 'Solomon'], ['8:30', 'Solomon'],
    { goal: 'Kneel before the altar with King Solomon.' },
    ['8:56', 'Solomon'], ['8:66'],
  ],
  scene: {
    places: { temple: ['temple', 0, -48, { label: 'The temple', gap: 30, hidden: true }], altar: ['altar', 0, -22, { size: 1.6 }], logs: ['tree', -48, 10, { label: 'Cedars of Lebanon', col: '2f5a34', size: 1.8 }], cedar2: ['tree', -60, -8, { col: '2f5a34', size: 1.5 }], store: ['market', 34, 10, { label: 'Store of gold' }], camp: ['village', 0, 45] },
    cast: { solomon: ['altar', 'judah', '7a2a6a', { name: 'King Solomon', crown: true, off: [3, 4] }], mason: ['altar', 'builder', '6a5a40', { name: 'Mason', off: [-6, -2] }], priest: ['altar', 'elder', 'f2ecdc', { name: 'Priest', off: [-3, 3] }] },
    crowds: [['altar', 220, 32, 10]],
    start: ['camp', 0, -10],
    goals: [{ get: ['logs', 6, 'wood', 10] }, { get: ['store', 5, 'gold', 6], do: [['show', 'temple'], ['chime']] }, { to: 'altar', off: [0, 5], do: [['do', 'player', 'pray']] }],
    cues: { '6:7': [['say', 'mason', 'No hammer is heard here']], '8:6': [['chime']], '8:10-11': [['pillar', 'temple', false], ['weather', 'cloudy']], '8:22-23': [['weather', 'clear'], ['do', 'solomon', 'pray']], '8:56': [['say', 'solomon', 'Blessed be the Lord!']], '8:66': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Who built the house of the Lord?', 'Solomon', 'David', 'Saul', 'Moses', '1 Kings 6:14'],
    ['What was not heard in the house while it was building?', 'Hammer, axe or any tool of iron', 'Singing', 'Talking', 'Trumpets', '1 Kings 6:7'],
    ['What filled the house of the Lord?', 'The cloud', 'Water', 'Smoke from war', 'Birds', '1 Kings 8:10'],
    ['How many of God’s good promises failed?', 'Not one word', 'A few', 'Half', 'All', '1 Kings 8:56'],
  ],
});

chapter('sheba', {
  title: 'The Queen of Sheba', book: '1 Kings', ref: '1 Kings 10',
  intro: 'News of Solomon’s wisdom travelled to far lands, and a great queen set out to see for herself.',
  look: { theme: 'rebekah', player: 'kate', shirt: 'b8721e', woman: true, hour: 10 },
  beats: [
    ['10:1-2'],
    { goal: 'Ride with your camels to Jerusalem.' },
    ['10:3'], ['10:4-5'], ['10:6-7', 'Woman'], ['10:9', 'Woman'],
    { goal: 'Unload the spices, gold and precious stones (0/6).' },
    ['10:10'], ['10:18-20'],
    { goal: 'Find the apes and peacocks and ivory from the king’s ships (0/3).' },
    ['10:22'], ['10:24'], ['10:13'],
  ],
  scene: {
    places: { road: ['camp', -60, 40, { label: 'Your caravan', tents: 4, r: 7 }], palace: ['hall', 10, -34, { label: 'Jerusalem', gap: 26 }], court: ['spot', 10, -18], town: ['town', 10, -36, { gap: 0, r: 22 }], ships: ['market', 48, 10, { label: 'Treasures from the ships' }] },
    cast: { solomon: ['palace', 'judah', '7a2a6a', { name: 'King Solomon', crown: true, off: [0, -2] }], servant: ['road', 'youth', '8a5a2a', { name: 'Servant', off: [3, -3], follow: true }] },
    beasts: { c1: ['camel', 'road', { off: [4, -4] }], c2: ['camel', 'road', { off: [-4, -5] }], c3: ['camel', 'road', { off: [0, -7] }], ostrich: ['ostrich', 'ships', { off: [4, 4] }], ele: ['elephant', 'ships', { off: [12, -6], size: 0.8 }] },
    start: ['road', 0, -9],
    goals: [{ to: 'palace', off: [0, 12], do: [['follow', 'c1'], ['follow', 'c2']] }, { get: ['court', 6, 'gold', 6] }, { visit: ['ships'], off: [0, 3], each: [['chime']] }],
    cues: { '10:3': [['say', 'solomon', 'Ask me anything']], '10:6-7': [['say', 'player', 'The half was not told me!']], '10:13': [['walk', 'c1', 'road', 0, 0], ['walk', 'c2', 'road', 2, 2], ['chime']] },
  },
  trivia: [
    ['Why did the queen of Sheba come?', 'To prove Solomon with hard questions', 'To make war', 'To buy land', 'To hide', '1 Kings 10:1'],
    ['What did she say was not told her?', 'The half', 'The truth', 'The way', 'The end', '1 Kings 10:7'],
    ['What carried her spices and gold?', 'Camels', 'Ships only', 'Elephants', 'Carts', '1 Kings 10:2'],
    ['What did Solomon’s navy bring?', 'Gold, silver, ivory, apes and peacocks', 'Fish only', 'Wool', 'Snow', '1 Kings 10:22'],
  ],
});

chapter('divided', {
  title: 'The Torn Cloak', book: '1 Kings', ref: '1 Kings 11–13',
  intro: 'When Solomon was old, his heart turned away. A prophet met Jeroboam in a field, wearing a new garment.',
  look: { theme: 'joseph', player: 'youth', shirt: '6a4a2a', hour: 10 },
  beats: [
    ['11:29-31', 'Narrator'],
    { goal: 'Take up ten pieces of the torn garment (0/10).' },
    ['12:3-4', 'People'], ['12:8'], ['12:14', 'King'],
    { goal: 'Go up to Shechem with the men of the ten tribes.' },
    ['12:16', 'People'], ['12:20'], ['12:28', 'King'], ['13:1'], ['13:4'], ['13:6'], ['13:8-9', 'Narrator'],
    { goal: 'Go home another way, as God commanded.' },
    ['13:18-19'], ['13:24'],
  ],
  scene: {
    places: { field: ['field', -35, 25, { label: 'The field', n: 14 }], shechem: ['town', 20, -30, { label: 'Shechem', gap: 30 }], calf: ['idol', 45, 25, { label: 'Bethel' }], tree: ['tree', 10, 45, { label: 'The oak on the road' }] },
    cast: { ahijah: ['field', 'elder', 'e8e0cc', { name: 'Ahijah', off: [2, 2] }], rehoboam: ['shechem', 'judah', '7a2a6a', { name: 'Rehoboam', crown: true, off: [0, 3] }], jeroboam: ['calf', 'nimrod', '6a3a2a', { name: 'Jeroboam', crown: true, off: [3, 3], hidden: true }], man: ['calf', 'builder', '8a8a7a', { name: 'Man of God', off: [-4, 5], hidden: true }], old: ['tree', 'elder', '8a7a5a', { name: 'Old prophet', off: [-2, 2], hidden: true }] },
    beasts: { lion: ['lion', 'tree', { off: [6, 3], hidden: true }] },
    crowds: [['shechem', 200, 28, 10]],
    start: ['field', 0, -4],
    goals: [{ get: ['field', 10, 'light', 8], each: [['chime']] }, { to: 'shechem', off: [0, 8] }, { to: 'tree', off: [0, 4] }],
    cues: { '11:29-31': [['say', 'ahijah', 'Take thee ten pieces']], '12:3-4': [['say', 'shechem', 'Make our yoke lighter!']], '12:14': [['say', 'rehoboam', 'I will add to your yoke!'], ['do', 'rehoboam', 'angry']], '12:16': [['say', 'shechem', 'To your tents, O Israel!']], '12:28': [['show', 'jeroboam']], '13:1': [['show', 'man'], ['say', 'man', 'O altar, altar!']], '13:4': [['say', 'jeroboam', 'Lay hold on him!'], ['quake']], '13:6': [['do', 'jeroboam', 'pray'], ['chime']], '13:18-19': [['show', 'old'], ['say', 'old', 'Come home with me and eat']], '13:24': [['show', 'lion'], ['say', 'lion', 'ROAR!'], ['lie', 'man']] },
  },
  trivia: [
    ['Into how many pieces did Ahijah tear the garment?', 'Twelve', 'Two', 'Seven', 'Forty', '1 Kings 11:30'],
    ['How many pieces did Jeroboam receive?', 'Ten', 'Two', 'Twelve', 'One', '1 Kings 11:31'],
    ['Whose advice did King Rehoboam follow?', "The young men's", "The old men's", "The prophet's", "His mother's", '1 Kings 12:8-14'],
    ['What did Jeroboam set up at Bethel and Dan?', 'Calves of gold', 'Altars of stone to the Lord', 'Towers', 'Wells', '1 Kings 12:28-29'],
  ],
});

chapter('elijah', {
  title: 'Elijah, the Ravens & the Widow', book: '1 Kings', ref: '1 Kings 17',
  intro: 'Wicked King Ahab ruled Israel. Then a man from Gilead stood before him: Elijah the Tishbite.',
  look: { ...PROPHET, hour: 9 },
  beats: [
    ['17:1', 'Elijah'], ['17:2-4'],
    { goal: 'Hide by the brook Cherith.' },
    ['17:5-6'], ['17:7'], ['17:8-9'],
    { goal: 'Walk to Zarephath and find the widow gathering sticks.' },
    ['17:10-11'], ['17:12', 'Woman'], ['17:13-14', 'Elijah'],
    { goal: 'Gather sticks for the widow’s fire (0/4).' },
    ['17:15-16'], ['17:17'], ['17:19'], ['17:21', 'Elijah'], ['17:22'], ['17:23', 'Elijah'], ['17:24', 'Woman'],
  ],
  scene: {
    places: { ahab: ['hall', -45, 30, { label: "Ahab's house" }], brook: ['rock', -5, -45, { label: 'Brook Cherith' }], city: ['gate', 40, -5, { label: 'Zarephath' }], house: ['village', 52, -30, { n: 5 }], sticks: ['tree', 34, 12] },
    cast: { ahab: ['ahab', 'nimrod', '7a2a2a', { name: 'King Ahab', crown: true, off: [0, 2] }], widow: ['city', 'eve', '5a4a5a', { name: 'The widow', off: [-2, 6] }], son: ['house', 'isaac', '8a7a5a', { name: 'Her son', size: 0.65, off: [3, 0] }] },
    start: ['ahab', 0, 10],
    goals: [{ to: 'brook', off: [0, 5] }, { who: 'widow', off: [0, 2] }, { get: ['sticks', 4, 'wood', 7], do: [['fire', 'widow', 0.7]] }],
    cues: { '17:1': [['say', 'player', 'No dew nor rain!'], ['weather', 'clear']], '17:5-6': [['fly', 'bread', 'player'], ['say', 'player', 'Ravens with bread!']], '17:12': [['say', 'widow', 'Only a handful of meal']], '17:15-16': [['put', 'jar', 'widow', 4], ['chime']], '17:17': [['walk', 'widow', 'house', 0, 0], ['lie', 'son']], '17:21': [['do', 'player', 'pray']], '17:22': [['rise', 'son'], ['chime']], '17:23': [['walk', 'son', 'house', 1, 3]] },
  },
  trivia: [
    ['What birds fed Elijah?', 'Ravens', 'Doves', 'Eagles', 'Sparrows', '1 Kings 17:6'],
    ['What did the widow have only a little of?', 'Meal and oil', 'Gold', 'Honey', 'Fish', '1 Kings 17:12'],
    ['What happened to the barrel of meal?', 'It did not waste away', 'It was stolen', 'It broke', 'It turned to sand', '1 Kings 17:16'],
    ['What did God do when Elijah prayed for the child?', 'The child lived again', 'It rained', 'The house fell', 'Nothing', '1 Kings 17:22'],
  ],
});

chapter('carmel', {
  title: 'Fire on Mount Carmel', book: '1 Kings', ref: '1 Kings 18',
  intro: 'For three years there had been no rain. Elijah called all Israel to mount Carmel.',
  look: { ...PROPHET, theme: 'joseph', hour: 9 },
  beats: [
    ['18:17-18', 'King'], ['18:21', 'Elijah'], ['18:24', 'Elijah'], ['18:26'], ['18:27', 'Elijah'], ['18:29'], ['18:30'],
    { goal: 'Take twelve stones and repair the altar of the Lord (0/12).' },
    ['18:31-32'],
    { goal: 'Fill the barrels and pour water over the altar (0/4).' },
    ['18:33-35'], { goal: 'Lift your hands and pray for fire from heaven!' }, ['18:36-37', 'Elijah'], ['18:38'], ['18:39', 'People'], ['18:41', 'Elijah'],
    { goal: 'Climb to the top of Carmel and watch the sea.' },
    ['18:43-44'], ['18:45'], ['18:46'],
  ],
  scene: {
    places: { altar: ['altar', 0, -30, { label: 'Altar of the Lord', size: 1.5, gap: 20 }], baal: ['altar', 30, -26, { label: 'Altar of Baal' }], idol: ['idol', 36, -34], sea: ['spot', -60, -40], camp: ['camp', -10, 45, { label: 'Israel' }] },
    cast: { ahab: ['camp', 'nimrod', '7a2a2a', { name: 'King Ahab', crown: true, off: [-8, -14] }], b1: ['baal', 'cain', '5a2a5a', { name: 'Prophets of Baal', off: [-3, 3] }], b2: ['baal', 'builder', '5a2a5a', { off: [3, 3] }], boy: ['camp', 'isaac', '8a7a5a', { name: 'Servant', size: 0.8, off: [3, -10] }] },
    crowds: [['altar', 300, 36, 14]],
    start: ['altar', 0, 18],
    goals: [{ get: ['altar', 12, 'stone', 11] }, { get: ['altar', 4, 'jar', 8] }, { act: ['raise', 'altar', 4.5] }, { to: 'peak', off: [0, 4] }],
    cues: { '18:17-18': [['say', 'ahab', 'Art thou he that troubleth Israel?']], '18:21': [['say', 'player', 'How long halt ye?']], '18:26': [['say', 'b1', 'O Baal, hear us!'], ['do', 'b1', 'jump'], ['do', 'b2', 'jump']], '18:27': [['say', 'player', 'Cry aloud! Perhaps he sleepeth!']], '18:33-35': [['put', 'jar', 'altar', 4]], '18:36-37': [['do', 'player', 'pray']], '18:38': [['firefall', 'altar', 2.5], ['fire', 'altar', 2.5, 1.0], ['quake']], '18:39': [['say', 'camp', 'The Lord, he is the God!'], ['bow', 'altar', ['player']]], '18:43-44': [['walk', 'boy', 'peak', 3, 0], ['say', 'boy', 'A little cloud, like a man’s hand!']], '18:45': [['stand'], ['weather', 'storm'], ['thunder']] },
  },
  trivia: [
    ['Where did Elijah meet the prophets of Baal?', 'Mount Carmel', 'Mount Sinai', 'Mount Nebo', 'Mount Zion', '1 Kings 18:19-20'],
    ['What was poured over the altar?', 'Water, three times', 'Oil', 'Sand', 'Milk', '1 Kings 18:33-34'],
    ['What fell from the Lord?', 'Fire', 'Snow', 'Manna', 'Stones', '1 Kings 18:38'],
    ['How big was the first cloud?', "Like a man's hand", 'Like a mountain', 'Like a house', 'Like a camel', '1 Kings 18:44'],
  ],
});

chapter('horeb', {
  title: 'The Still Small Voice', book: '1 Kings', ref: '1 Kings 19',
  intro: 'Queen Jezebel was angry, and Elijah ran for his life. He was tired and very sad.',
  look: { ...PROPHET, theme: 'hagar', hour: 17 },
  beats: [
    ['19:3'], ['19:5'], ['19:6-7'],
    { goal: 'Eat the cake and drink the water the angel brought (0/2).' },
    ['19:8'], ['19:9'], ['19:10', 'Elijah'],
    { goal: 'Go out and stand upon the mount before the Lord.' },
    ['19:11'], ['19:12'], ['19:13'], ['19:15', 'God'], ['19:18', 'God'],
    { goal: 'Go and find Elisha at his plough.' },
    ['19:19'], ['19:20', 'Elisha'], ['19:21'],
  ],
  scene: {
    places: { juniper: ['tree', -40, 35, { label: 'Juniper tree', col: '6a7a4a', size: 0.8 }], cave: ['cave', -5, -38, { label: 'Horeb', gap: 18 }], farm: ['field', 48, 20, { label: "Elisha's field" }] },
    cast: { elisha: ['farm', 'youth', '6a6a3a', { name: 'Elisha', off: [0, 0] }] },
    beasts: { o1: ['cow', 'farm', { off: [3, 1] }], o2: ['cow', 'farm', { off: [5, 1] }] },
    start: ['juniper', 1, 3],
    goals: [{ get: ['juniper', 2, 'bread', 4] }, { to: 'peak', off: [0, 4] }, { who: 'elisha', off: [0, 2], do: [['follow', 'elisha']] }],
    cues: { '19:3': [['do', 'player', 'pray']], '19:5': [['angel', 'juniper'], ['say', 'angel', 'Arise and eat']], '19:9': [['hour', 22]], '19:11': [['weather', 'storm'], ['quake']], '19:12': [['fire', 'cave', 2.0], ['weather', 'clear']], '19:13': [['say', 'cave', 'What doest thou here, Elijah?'], ['chime']], '19:18': [['hour', 8]], '19:20': [['say', 'elisha', 'I will follow thee']], '19:21': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Who woke Elijah and gave him food?', 'An angel', 'A shepherd', 'A raven', 'His servant', '1 Kings 19:5'],
    ['Was the Lord in the wind, earthquake or fire?', 'No', 'In the wind', 'In the earthquake', 'In the fire', '1 Kings 19:11-12'],
    ['What came after the fire?', 'A still small voice', 'A trumpet', 'A flood', 'Darkness', '1 Kings 19:12'],
    ['What was Elisha doing when Elijah found him?', 'Plowing with oxen', 'Fishing', 'Sleeping', 'Building', '1 Kings 19:19'],
  ],
});

chapter('naboth', {
  title: "Naboth's Vineyard", book: '1 Kings', ref: '1 Kings 21–22',
  intro: 'Beside the palace of King Ahab grew a fine vineyard. It belonged to a man called Naboth.',
  look: { theme: 'moriah', player: 'builder', shirt: '6a7a3a', hour: 11 },
  beats: [
    ['21:1-2'], ['21:3'],
    { goal: 'Tend the vines of your fathers (0/4).' },
    ['21:4'], ['21:7', 'Woman'], ['21:16'], ['21:17-18'],
    { goal: 'Go with Elijah to meet the king in the vineyard.' },
    ['21:20', 'Elijah'], ['21:27'], ['21:29', 'God'], ['22:14'], ['22:17'], ['22:34'],
  ],
  scene: {
    places: { vines: ['vineyard', 20, -14, { label: "Naboth's vineyard" }], palace: ['hall', -30, -24, { label: "Ahab's house" }], field: ['camp', 20, 45, { label: 'Battle camp' }] },
    cast: { ahab: ['vines', 'nimrod', '7a2a2a', { name: 'King Ahab', crown: true, off: [-7, 4] }], jezebel: ['palace', 'eve', '6a1a4a', { name: 'Jezebel', off: [3, 3] }], elijah: ['palace', 'elder', '7a5a38', { name: 'Elijah', off: [8, 14] }], micaiah: ['field', 'builder', '8a8a7a', { name: 'Micaiah', off: [-3, -6] }] },
    crowds: [['field', 110, 20, 9]],
    start: ['vines', 0, 8],
    goals: [{ get: ['vines', 4, 'grapes', 6] }, { to: 'vines', off: [-7, 6], do: [['walk', 'elijah', 'vines', -5, 6]] }],
    cues: { '21:3': [['say', 'player', 'The Lord forbid it me!']], '21:4': [['walk', 'ahab', 'palace', 0, 1], ['lie', 'ahab']], '21:7': [['rise', 'ahab'], ['say', 'jezebel', 'I will give thee the vineyard']], '21:16': [['walk', 'ahab', 'vines', -7, 4]], '21:20': [['say', 'elijah', 'I have found thee'], ['thunder']], '21:27': [['do', 'ahab', 'pray']], '22:17': [['say', 'micaiah', 'As sheep without a shepherd']], '22:34': [['walk', 'ahab', 'field', 0, 0], ['lie', 'ahab']] },
  },
  trivia: [
    ['Who owned the vineyard?', 'Naboth', 'Ahab', 'Elijah', 'Obadiah', '1 Kings 21:1'],
    ['Why would Naboth not sell it?', 'It was the inheritance of his fathers', 'The price was low', 'He was afraid', 'It was not his', '1 Kings 21:3'],
    ['Which prophet met Ahab there?', 'Elijah', 'Nathan', 'Jonah', 'Samuel', '1 Kings 21:17-18'],
    ['What did Ahab do when he heard the words?', 'He humbled himself', 'He laughed', 'He built a wall', 'He went to Egypt', '1 Kings 21:27'],
  ],
});

chapter('chariot', {
  title: 'The Chariot of Fire', book: '2 Kings', ref: '2 Kings 2',
  intro: 'The day had come for Elijah to be taken up to heaven, and Elisha would not leave his side.',
  look: { theme: 'joseph', player: 'youth', shirt: '6a6a3a', hour: 10 },
  beats: [
    ['2:1-2'],
    { goal: 'Follow Elijah to Bethel and Jericho (0/2).' },
    ['2:6'], ['2:8'], ['2:9'], ['2:10', 'Elijah'],
    { goal: 'Cross the Jordan and stay close to your master.' },
    ['2:11'], ['2:12'], { goal: 'Strike the waters with the mantle of Elijah!' }, ['2:13-14'], ['2:15'], ['2:19-20'],
    { goal: 'Bring a new cruse with salt to the spring.' },
    ['2:21-22'],
  ],
  scene: {
    places: { gilgal: ['camp', -55, 30, { label: 'Gilgal', tents: 3 }], bethel: ['village', -40, -30, { label: 'Bethel', n: 5 }], jericho: ['town', 20, 34, { label: 'Jericho', n: 8, r: 10 }], far: ['spot', 25, -55, { label: 'Beyond Jordan' }], spring: ['well', 30, 8, { label: 'The spring' }], cruse: ['spot', 18, 20] },
    cast: { elijah: ['gilgal', 'elder', '7a5a38', { name: 'Elijah', off: [2, 0], follow: true }], sons: ['jericho', 'builder', '8a8a7a', { name: 'Sons of the prophets', off: [-8, -8] }] },
    crowds: [['jericho', 80, 18, 9]],
    start: ['gilgal', 0, 0],
    goals: [{ visit: ['bethel', 'jericho'], off: [0, 8] }, { to: 'far', off: [0, 4] }, { act: ['smite', 'far'] }, { get: ['cruse', 1, 'jar', 2], do: [['chime']] }],
    cues: { '2:8': [['say', 'elijah', 'The waters are divided!'], ['thunder']], '2:9': [['say', 'player', 'A double portion of thy spirit']], '2:11': [['chariot', 'elijah'], ['hide', 'elijah']], '2:12': [['say', 'player', 'My father, my father!']], '2:15': [['say', 'sons', 'The spirit of Elijah rests on Elisha']], '2:19-20': [['say', 'sons', 'The water is bad']], '2:21-22': [['pillar', 'spring', false], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['How did Elijah go up into heaven?', 'By a whirlwind, with a chariot of fire', 'In a boat', 'On an eagle', 'Up a ladder', '2 Kings 2:11'],
    ['What did Elisha ask for?', "A double portion of Elijah's spirit", 'His house', 'A new cloak', 'Gold', '2 Kings 2:9'],
    ['What fell from Elijah?', 'His mantle', 'His staff', 'His ring', 'His shoes', '2 Kings 2:13'],
    ['What did Elisha cast into the spring?', 'Salt', 'Honey', 'A stone', 'Oil', '2 Kings 2:21'],
  ],
});

chapter('arrows', {
  title: 'Ditches of Water & the Arrow of Victory', book: '2 Kings', ref: '2 Kings 3, 13', year: 3140,
  intro: 'Three kings and their armies marched seven days, and there was no water. Then they remembered Elisha.',
  look: { theme: 'hagar', player: 'judah', shirt: '7a2a2a', hour: 16 },
  beats: [
    ['3:9'], ['3:11'], ['3:16-17', 'Elisha'],
    { goal: 'Make the valley full of ditches (0/6).' },
    ['3:20'], ['13:14'], ['13:15', 'Elisha'], ['13:16'],
    { goal: 'Shoot the arrow of victory toward the valley!' },
    ['13:17', 'Elisha'],
    { goal: 'Take the arrows and strike the ground (0/3).' },
    ['13:18'], ['13:19'], ['13:25'],
  ],
  scene: {
    places: { camp: ['camp', -30, 30, { label: 'Camp of three kings' }], valley: ['spot', 15, -20, { label: 'The valley' }], house: ['tent', 40, 25, { label: "Elisha's house", col: '8a7a5a' }] },
    cast: { elisha: ['camp', 'elder', '7a5a38', { name: 'Elisha', off: [3, 2] }], k2: ['camp', 'nimrod', '2a4a7a', { name: 'King Jehoshaphat', crown: true, off: [-3, 3] }] },
    crowds: [['camp', 160, 26, 10]],
    start: ['camp', 0, -6],
    goals: [{ get: ['valley', 6, 'wood', 10] }, { act: ['bow', 'valley'] }, { get: ['house', 3, 'arrow', 4], do: [['quake']] }],
    cues: { '3:11': [['say', 'k2', 'Is there not a prophet of the Lord?']], '3:16-17': [['say', 'elisha', 'Make this valley full of ditches']], '3:20': [['hour', 7], ['put', 'jar', 'valley', 8], ['chime'], ['do', 'all', 'jump']], '13:14': [['walk', 'elisha', 'house', 0, 2], ['lie', 'elisha']], '13:17': [['say', 'elisha', 'The arrow of the Lord’s deliverance!']], '13:19': [['say', 'elisha', 'Thou shouldest have smitten five or six times!']] },
  },
  trivia: [
    ['What did Elisha say to make in the valley?', 'Ditches', 'Towers', 'Fires', 'Gardens', '2 Kings 3:16'],
    ['What filled the country in the morning?', 'Water', 'Snow', 'Sand', 'Quails', '2 Kings 3:20'],
    ['What did Elisha tell the king to shoot?', 'An arrow out of the window', 'A stone', 'A spear', 'A lamp', '2 Kings 13:15-17'],
    ['How many times did the king strike the ground?', 'Three', 'Seven', 'One', 'Ten', '2 Kings 13:18'],
  ],
});

chapter('elisha', {
  title: 'Oil, a Little Room & Loaves', book: '2 Kings', ref: '2 Kings 4',
  intro: 'A poor widow cried to Elisha. She owed money, and had nothing in her house but a pot of oil.',
  look: { theme: 'rebekah', player: 'youth', shirt: '6a6a3a', hour: 9 },
  beats: [
    ['4:1', 'Woman'], ['4:2'], ['4:3', 'Elisha'],
    { goal: 'Borrow empty vessels from all the neighbours (0/8).' },
    ['4:5-6'], ['4:7'], ['4:8'], ['4:10', 'Woman'],
    { goal: 'Carry a bed, table, stool and candlestick to the little room (0/4).' },
    ['4:16', 'Elisha'], ['4:18-20'], ['4:32-33'], ['4:35'], ['4:36'], ['4:38'], ['4:39'], ['4:40', 'People'],
    { goal: 'Bring meal to cast into the pot (0/3).' },
    ['4:41', 'Elisha'], ['4:42-43'],
    { goal: 'Set the barley loaves before the people (0/6).' },
    ['4:44'],
  ],
  scene: {
    places: { widow: ['tent', -30, 24, { label: "Widow's house", col: '8a7a5a' }], town: ['village', -30, 22, { gap: 0, r: 17 }], shunem: ['village', 34, -28, { label: 'Shunem', n: 6 }], room: ['tent', 34, -28, { col: 'b8864a', gap: 0 }], field: ['field', 30, 30], table: ['feast', 0, 34], pot: ['fire', -32, -24, { label: 'The great pot' }] },
    cast: { widow: ['widow', 'eve', '5a4a5a', { name: 'Widow', off: [2, 2] }], lady: ['room', 'eve', '8a3a6a', { name: 'Shunammite woman', off: [3, 3] }], boy: ['field', 'isaac', 'b0603a', { name: 'Her son', size: 0.65, off: [2, 0] }] },
    crowds: [['table', 100, 14, 6]],
    start: ['widow', 4, 6],
    goals: [{ get: ['widow', 8, 'jar', 12] }, { get: ['room', 4, 'wood', 9] }, { get: ['pot', 3, 'jar', 6] }, { get: ['table', 6, 'bread', 5] }],
    cues: { '4:5-6': [['put', 'jar', 'widow', 6], ['chime']], '4:7': [['say', 'widow', 'All the vessels are full!']], '4:16': [['say', 'player', 'Thou shalt embrace a son']], '4:18-20': [['say', 'boy', 'My head, my head!'], ['walk', 'boy', 'room', 1, 2], ['lie', 'boy']], '4:32-33': [['do', 'player', 'pray']], '4:35': [['say', 'boy', 'Atchoo!'], ['rise', 'boy'], ['chime']], '4:36': [['say', 'lady', 'My son!']], '4:40': [['say', 'pot', 'There is death in the pot!']], '4:41': [['chime'], ['say', 'pot', 'Now it is good']], '4:44': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['What did the widow have in her house?', 'A pot of oil', 'A bag of gold', 'Ten loaves', 'Nothing at all', '2 Kings 4:2'],
    ['When did the oil stop?', 'When there was not a vessel more', 'At night', 'After one jar', 'It never stopped', '2 Kings 4:6'],
    ['How many times did the child sneeze?', 'Seven', 'Once', 'Three', 'Twelve', '2 Kings 4:35'],
    ['What did the woman build for the man of God?', 'A little chamber on the wall', 'A palace', 'A tent', 'A well', '2 Kings 4:10'],
  ],
});

chapter('naaman', {
  title: 'Naaman Washes Seven Times', book: '2 Kings', ref: '2 Kings 5',
  intro: 'Naaman was captain of the army of Syria, a great man. But he was a leper.',
  look: { theme: 'laban', player: 'nimrod', shirt: '5a3a6a', hour: 10 },
  beats: [
    ['5:1'], ['5:2-3'], ['5:5'],
    { goal: 'Drive your chariot to the door of Elisha’s house.' },
    ['5:9'], ['5:10'], ['5:11', 'King'], ['5:12', 'King'], ['5:13'],
    { goal: 'Go down and dip yourself seven times in Jordan!' },
    ['5:14'], ['5:15'],
    { goal: 'Go back and give thanks to the man of God.' },
    ['5:16'], ['5:19'],
  ],
  scene: {
    places: { syria: ['hall', -55, 30, { label: 'Syria' }], house: ['tent', 30, 14, { label: "Elisha's house", col: '8a7a5a' }], jordan: ['spot', 0, -45, { label: 'Jordan' }] },
    cast: { maid: ['syria', 'eve', '6a8a9a', { name: 'Little maid', size: 0.65, off: [2, 2] }], servant: ['syria', 'youth', '7a6a50', { name: 'Servant', off: [-3, 3], follow: true }], messenger: ['house', 'youth', '8a8a7a', { name: 'Messenger', off: [-2, 4] }], elisha: ['house', 'elder', '7a5a38', { name: 'Elisha', off: [2, -3], hidden: true }] },
    beasts: { h1: ['horse', 'syria', { off: [5, 6] }], h2: ['horse', 'syria', { off: [7, 6] }] },
    start: ['syria', 0, 9],
    goals: [{ to: 'house', off: [0, 6], do: [['follow', 'h1'], ['follow', 'h2']] }, { act: ['dip', 'jordan'], do: [['chime']] }, { to: 'house', off: [0, 5], do: [['show', 'elisha']] }],
    cues: { '5:2-3': [['say', 'maid', 'Would God my lord were with the prophet!']], '5:10': [['say', 'messenger', 'Wash in Jordan seven times']], '5:11': [['say', 'player', 'I thought he would come out to me!'], ['do', 'player', 'angry']], '5:13': [['say', 'servant', 'My father, it is such a small thing']], '5:14': [['pillar', 'jordan', false], ['say', 'player', 'I am clean!'], ['do', 'player', 'jump']], '5:19': [['say', 'elisha', 'Go in peace']] },
  },
  trivia: [
    ['Who told Naaman’s wife about the prophet?', 'A little maid', 'A soldier', 'The king', 'A merchant', '2 Kings 5:2-3'],
    ['How many times was Naaman to wash in Jordan?', 'Seven', 'Three', 'Once', 'Twelve', '2 Kings 5:10'],
    ['How did Naaman first feel about it?', 'Angry', 'Glad', 'Sleepy', 'Proud of Jordan', '2 Kings 5:11-12'],
    ['What was his flesh like afterwards?', 'Like the flesh of a little child', 'Like gold', 'Like before', 'White as snow', '2 Kings 5:14'],
  ],
});

chapter('dothan', {
  title: 'Horses of Fire & the Floating Axe', book: '2 Kings', ref: '2 Kings 6–7',
  intro: 'The sons of the prophets were building a bigger house, and the king of Syria was looking for Elisha.',
  look: { theme: 'moriah', player: 'youth', shirt: '6a5a40', hour: 8, set: { relief: 0.9 } },
  beats: [
    ['6:1-2'], ['6:5'],
    { goal: 'Go to the water where the axe head fell.' },
    ['6:6-7'], ['6:13-14'], ['6:15'], ['6:16', 'Elisha'], ['6:17'], ['6:18'], ['6:21'], ['6:22-23', 'Elisha'],
    ['7:3'],
    { goal: 'Creep into the camp of the Syrians at twilight.' },
    ['7:6-7'], ['7:8'], ['7:9'],
    { goal: 'Run and tell the good news at the city gate.' },
    ['7:16'],
  ],
  scene: {
    places: { river: ['spot', -35, -20, { label: 'Jordan' }], wood: ['tree', -48, -14], dothan: ['village', 0, 24, { label: 'Dothan', n: 6 }], army: ['camp', 45, -55, { label: 'Syrian camp', tents: 9, r: 16 }], gate: ['gate', -20, 45, { label: 'Samaria' }] },
    cast: { man: ['river', 'builder', '7a6a50', { name: 'A young man', off: [4, 3] }], elisha: ['dothan', 'elder', '7a5a38', { name: 'Elisha', off: [2, 2] }], foe: ['army', 'nimrod', '5a2a2a', { name: 'Syrians', off: [-10, 14], spear: true }], lep: ['gate', 'cain', '7a7a6a', { name: 'Four lepers', off: [8, -4] }] },
    crowds: [['gate', 90, 16, 7]],
    start: ['dothan', 0, -3],
    goals: [{ to: 'river', off: [3, 4] }, { to: 'army', off: [-6, 10] }, { to: 'gate', off: [0, -5], do: [['say', 'player', 'The camp is empty!'], ['chime']] }],
    cues: { '6:5': [['say', 'man', 'Alas, master! It was borrowed!']], '6:6-7': [['put', 'brick', 'river', 1], ['say', 'man', 'The iron swims!'], ['chime']], '6:15': [['walk', 'foe', 'dothan', 14, -8], ['say', 'player', 'Alas! How shall we do?']], '6:16': [['say', 'elisha', 'Fear not']], '6:17': [['chariot', 'dothan'], ['fire', 'dothan', 2.0], ['do', 'player', 'pray']], '6:18': [['lie', 'foe']], '6:22-23': [['rise', 'foe'], ['say', 'elisha', 'Set bread and water before them'], ['walk', 'foe', 'army', 0, 0]], '7:6-7': [['quake'], ['say', 'army', 'Chariots! Flee!'], ['hide', 'foe']], '7:16': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['What did Elisha make float?', 'An iron axe head', 'A stone', 'A boat', 'A basket', '2 Kings 6:6'],
    ['What was the mountain full of?', 'Horses and chariots of fire', 'Sheep', 'Snow', 'Trees', '2 Kings 6:17'],
    ['What did Elisha say to do for the captured army?', 'Set bread and water before them', 'Put them in prison', 'Send them to Egypt', 'Take their shoes', '2 Kings 6:22'],
    ['Who first found the enemy camp empty?', 'Four leprous men', 'The king', 'Elisha', 'Two spies', '2 Kings 7:3-8'],
  ],
});

chapter('joash', {
  title: 'The Boy King Joash', book: '2 Kings', ref: '2 Kings 11–12',
  intro: 'A wicked queen seized the throne. But one little prince was hidden away in the house of the Lord.',
  look: { theme: 'rebekah', player: 'kate', shirt: '3a6a5a', woman: true, hour: 8 },
  beats: [
    ['11:2'],
    { goal: 'Carry the baby prince to hide him in the house of the Lord.' },
    ['11:3'], ['11:4'], ['11:12'], ['11:14'], ['11:18'], ['11:21'], ['12:2'], ['12:9'],
    { goal: 'Bring silver to the chest to repair the house (0/6).' },
    ['12:11-12'],
  ],
  scene: {
    places: { palace: ['hall', -40, 20, { label: 'The palace' }], temple: ['temple', 8, -40, { label: 'House of the Lord', gap: 30 }], chest: ['spot', 14, -24, { label: 'The chest' }], purse: ['market', 34, 10] },
    cast: { priest: ['temple', 'elder', 'f2ecdc', { name: 'Jehoiada', off: [-3, 12] }], joash: ['temple', 'isaac', '7a2a6a', { name: 'Joash', size: 0.55, off: [0, 11], hidden: true, crown: true }], queen: ['palace', 'eve', '5a1a2a', { name: 'Athaliah', off: [0, 2] }] },
    crowds: [['temple', 160, 28, 14]],
    start: ['palace', 6, 8],
    goals: [{ to: 'temple', off: [0, 10], do: [['chime']] }, { get: ['purse', 6, 'gold', 7] }],
    cues: { '11:4': [['say', 'priest', 'Guard the king’s son']], '11:12': [['show', 'joash'], ['say', 'priest', 'God save the king!'], ['do', 'all', 'jump']], '11:14': [['walk', 'queen', 'temple', -8, 14], ['say', 'queen', 'Treason!']], '11:18': [['hide', 'queen']], '12:9': [['put', 'jar', 'chest', 1]], '12:11-12': [['chime']] },
  },
  trivia: [
    ['How long was Joash hidden in the house of the Lord?', 'Six years', 'One year', 'Forty days', 'Twelve years', '2 Kings 11:3'],
    ['Who was the priest that protected him?', 'Jehoiada', 'Eli', 'Aaron', 'Abiathar', '2 Kings 11:4'],
    ['How old was he when he began to reign?', 'Seven', 'Twenty', 'Thirty', 'Two', '2 Kings 11:21'],
    ['What was the chest with a hole in the lid for?', 'Money to repair the house of the Lord', 'Keeping bread', 'The ark', 'Toys', '2 Kings 12:9'],
  ],
});

chapter('hezekiah', {
  title: 'Hezekiah & the Shadow that Went Back', book: '2 Kings', ref: '2 Kings 18–20',
  intro: 'Hezekiah was a good king who trusted the Lord. Then the mighty army of Assyria came to his walls.',
  look: { theme: 'sodom', player: 'judah', shirt: '2a5a7a', hour: 9 },
  beats: [
    ['18:5-6'], ['18:28-30', 'Narrator'], ['18:36'], ['19:14'],
    { goal: 'Spread the letter before the Lord in His house.' },
    ['19:15', 'King'], ['19:19', 'King'], ['19:32', 'Narrator'], ['19:35'],
    { goal: 'Go out and look over the silent camp.' },
    ['19:36'], ['20:1'], ['20:2-3', 'King'], ['20:5', 'God'], ['20:9'], ['20:10-11', 'King'],
  ],
  scene: {
    places: { city: ['wall', -10, 20, { label: 'Jerusalem', r: 18, gap: 36, houses: 5 }], temple: ['temple', -10, -16, { label: 'House of the Lord', gap: 14 }], army: ['camp', 45, -60, { label: 'Assyrians', tents: 11, r: 19 }] },
    cast: { rab: ['city', 'nimrod', '6a2a2a', { name: 'Rabshakeh', off: [26, -14], spear: true }], isaiah: ['city', 'elder', 'd9d0b8', { name: 'Isaiah', off: [-3, 3] }] },
    crowds: [['army', 260, 30, 10], ['city', 80, 14, 4]],
    start: ['city', 2, 0],
    goals: [{ to: 'temple', off: [0, 9], do: [['do', 'player', 'pray']] }, { to: 'army', off: [-12, 18] }],
    cues: { '18:28-30': [['say', 'rab', 'Hearken not to Hezekiah!']], '19:35': [['hour', 2], ['angel', 'army', 8]], '19:36': [['hour', 7], ['hide', 'rab']], '20:1': [['lie', 'player'], ['say', 'isaiah', 'Set thine house in order']], '20:5': [['rise', 'player'], ['chime']], '20:10-11': [['hour', 16], ['hour', 11], ['chime'], ['do', 'all', 'pray']] },
  },
  trivia: [
    ['What did Hezekiah do with the letter?', 'Spread it before the Lord', 'Tore it up', 'Burned it', 'Sent it to Egypt', '2 Kings 19:14'],
    ['Who was the prophet in those days?', 'Isaiah', 'Elijah', 'Jonah', 'Nathan', '2 Kings 19:20'],
    ['Who smote the camp of the Assyrians?', 'The angel of the Lord', "Hezekiah's army", 'Egypt', 'A flood', '2 Kings 19:35'],
    ['What went back ten degrees as a sign?', 'The shadow', 'The river', 'The moon', 'The army', '2 Kings 20:11'],
  ],
});

chapter('josiah', {
  title: 'Josiah Finds the Book', book: '2 Kings', ref: '2 Kings 22–23',
  intro: 'Josiah was only eight years old when he became king. He did what was right in the sight of the Lord.',
  look: { theme: 'joseph', player: 'youth', shirt: '6a2a5a', hour: 10 },
  beats: [
    ['22:1-2'], ['22:5-6'],
    { goal: 'Bring timber and hewn stone to mend the house (0/6).' },
    ['22:8'],
    { goal: 'Search the house of the Lord for the book of the law.' },
    ['22:10-11'], ['22:13', 'King'], ['22:19', 'God'], ['23:2-3'],
    { goal: 'Stand by the pillar and make a covenant before the people.' },
    ['23:21-22'], ['23:25'],
  ],
  scene: {
    places: { temple: ['temple', 0, -38, { label: 'House of the Lord', gap: 30 }], yard: ['spot', 30, -6], town: ['village', -32, 34, { label: 'Jerusalem' }] },
    cast: { hilkiah: ['temple', 'elder', 'f2ecdc', { name: 'Hilkiah', off: [-4, 10] }], shaphan: ['temple', 'builder', '7a6a50', { name: 'Shaphan the scribe', off: [4, 10] }] },
    crowds: [['temple', 200, 30, 12]],
    start: ['town', 6, -8],
    goals: [{ get: ['yard', 6, 'brick', 8] }, { get: ['temple', 1, 'scroll', 6], off: [0, 8], do: [['chime']] }, { to: 'temple', off: [-2.5, 8], do: [['do', 'player', 'pray']] }],
    cues: { '22:8': [['say', 'hilkiah', 'I have found the book of the law!']], '22:10-11': [['say', 'shaphan', 'Hear the words of this book']], '23:2-3': [['do', 'all', 'pray']], '23:21-22': [['put', 'bread', 'yard', 8], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['How old was Josiah when he began to reign?', 'Eight', 'Twenty', 'Forty', 'Fifteen', '2 Kings 22:1'],
    ['What was found in the house of the Lord?', 'The book of the law', 'A golden calf', 'A sword', 'A map', '2 Kings 22:8'],
    ['Who found it?', 'Hilkiah the high priest', 'Josiah', 'Isaiah', 'A soldier', '2 Kings 22:8'],
    ['What feast did the king command them to keep?', 'The passover', 'Tabernacles', 'A wedding', 'Purim', '2 Kings 23:21'],
  ],
});

chapter('exile', {
  title: 'By the Rivers of Babylon', book: '2 Kings', ref: '2 Kings 24–25',
  intro: 'The people would not listen to God’s messengers. At last the king of Babylon came against Jerusalem.',
  look: { theme: 'sodom', player: 'youth', shirt: '6a5a4a', hour: 17 },
  beats: [
    ['24:10-11'], ['24:14'], ['25:9-10'],
    { goal: 'Carry what you can and leave the city (0/4).' },
    ['25:11'],
    { goal: 'Walk the long road to Babylon.' },
    ['25:12'], ['25:27'], ['25:28-30'],
  ],
  scene: {
    places: { city: ['wall', -10, 20, { label: 'Jerusalem', r: 17, gap: 36, houses: 6 }], babylon: ['palace', 55, -60, { label: 'Babylon', gap: 30 }], road: ['spot', 25, -18] },
    cast: { nebu: ['babylon', 'nimrod', '6a1a3a', { name: 'King of Babylon', crown: true, off: [0, 14] }], old: ['city', 'elder', '8a8a7a', { name: 'Grandfather', off: [2, 2], follow: true }], jehoi: ['babylon', 'judah', '5a5a5a', { name: 'Jehoiachin', off: [-5, 14] }] },
    crowds: [['city', 100, 14, 4], ['road', 90, 14, 4]],
    start: ['city', 0, 0],
    goals: [{ get: ['city', 4, 'scroll', 9] }, { to: 'babylon', off: [0, 18] }],
    cues: { '25:9-10': [['fire', 'city', 2.5], ['fall', 'city']], '25:11': [['weather', 'cloudy'], ['do', 'old', 'pray']], '25:27': [['weather', 'clear'], ['hour', 9], ['say', 'nebu', 'Lift up thine head']], '25:28-30': [['walk', 'jehoi', 'babylon', -1, 12], ['chime']] },
  },
  trivia: [
    ['Which king came against Jerusalem?', 'Nebuchadnezzar of Babylon', 'Pharaoh', 'Balak', 'Goliath', '2 Kings 24:10-11'],
    ['What happened to the walls of Jerusalem?', 'They were broken down', 'They grew higher', 'Nothing', 'They turned to gold', '2 Kings 25:10'],
    ['Whom did they leave to be vinedressers?', 'The poor of the land', 'The princes', 'The priests', 'The soldiers', '2 Kings 25:12'],
    ['Which captive king was later lifted out of prison?', 'Jehoiachin', 'Saul', 'David', 'Ahab', '2 Kings 25:27'],
  ],
});

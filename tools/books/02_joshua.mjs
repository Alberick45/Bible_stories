// Joshua.
import { chapter } from './lib.mjs';

const JOSHUA = { theme: 'joseph', player: 'youth', shirt: '6f7a92' };

chapter('rahab', {
  title: 'Rahab & the Scarlet Cord', book: 'Joshua', ref: 'Joshua 1–2',
  intro: 'Moses was gone, and Joshua now led the people. Across the Jordan stood the strong walls of Jericho.',
  look: { ...JOSHUA, player: 'israelite', shirt: 'b0985a', theme: 'sodom', hour: 16 },
  beats: [
    ['1:5-6', 'God'], ['1:9', 'God'], ['2:1'],
    { goal: 'Slip into Jericho and find the house of Rahab.' },
    ['2:3', 'King'], ['2:4'], ['2:6'],
    { goal: 'Hide under the stalks of flax on the roof.' },
    ['2:9', 'Woman'], ['2:11', 'Woman'], ['2:12-13', 'Woman'], ['2:15'], ['2:18'],
    { goal: 'Escape to the mountain and hide there.' },
    ['2:21'], ['2:23-24'],
  ],
  scene: {
    places: { city: ['wall', 0, -55, { label: 'Jericho', r: 18, houses: 6, gap: 34 }], flax: ['field', 6, -52, { n: 8 }], hill: ['rock', 75, -20, { label: 'The mountain' }], camp: ['camp', -50, 30, { label: 'Shittim' }] },
    cast: { rahab: ['city', 'eve', 'b83a2e', { name: 'Rahab', off: [-2, -2] }], soldier: ['city', 'nimrod', '6a3a2a', { name: "King's men", off: [0, 22], spear: true }], spy: ['camp', 'youth', '8a7a46', { name: 'The other spy', off: [3, 0], follow: true }] },
    start: ['camp', 6, -6],
    goals: [{ to: 'city', off: [0, 6] }, { to: 'flax' }, { to: 'hill', off: [0, 5] }],
    cues: { '2:3': [['say', 'soldier', 'Bring forth the men!'], ['walk', 'soldier', 'city', 0, 14]], '2:6': [['say', 'rahab', 'Up to the roof, quickly!']], '2:9': [['walk', 'soldier', 'camp', 20, 0]], '2:15': [['say', 'rahab', 'Down by the cord!']], '2:21': [['say', 'rahab', 'The scarlet line is in my window']] },
  },
  trivia: [
    ['What did God tell Joshua to be?', 'Strong and of a good courage', 'Rich and wise', 'Quiet and slow', 'A king', 'Joshua 1:9'],
    ['Who hid the two spies?', 'Rahab', 'Miriam', 'Deborah', 'Hannah', 'Joshua 2:4'],
    ['Where did she hide them?', 'On the roof under stalks of flax', 'In a well', 'In a cave', 'In a basket', 'Joshua 2:6'],
    ['What was she to bind in the window?', 'A line of scarlet thread', 'A palm branch', 'A lamp', 'A white robe', 'Joshua 2:18'],
  ],
});

chapter('jordan', {
  title: 'Crossing the Jordan', book: 'Joshua', ref: 'Joshua 3–4',
  intro: 'The river Jordan was full to the top of its banks, and all the people stood beside it.',
  look: { ...JOSHUA, theme: 'laban', hour: 8 },
  beats: [
    ['3:5', 'Narrator'], ['3:13', 'God'],
    { goal: 'Go before the priests who bear the ark, to the brink of the river.' },
    ['3:15-16'], ['3:17'], ['4:2-3', 'God'],
    { goal: 'Take up stones from the midst of Jordan, one for each tribe (0/12).' },
    ['4:6-7'],
    { goal: 'Set up the twelve stones at Gilgal.' },
    { goal: 'Build the stones into a memorial!' },
    ['4:18'], ['4:21-22'], ['4:24'],
  ],
  scene: {
    places: { camp: ['camp', -10, 40, { label: 'Camp' }], brink: ['spot', 0, -30, { label: 'Jordan' }], ark: ['ark', 6, -34], bed: ['spot', -6, -62], gilgal: ['spot', -40, -20, { label: 'Gilgal' }], memorial: ['stones', -40, -20, { hidden: true, gap: 0 }] },
    cast: { p1: ['ark', 'elder', 'f2ecdc', { name: 'Priest', off: [-2, 0] }], p2: ['ark', 'israelite', 'f2ecdc', { off: [2, 0] }] },
    crowds: [['camp', 280, 34, 8]],
    start: ['camp', 0, -12],
    goals: [{ to: 'brink', do: [['chime']] }, { get: ['bed', 12, 'stone', 9] }, { to: 'gilgal', off: [0, 6], do: [['chime']] }, { act: ['build', 'gilgal'], do: [['show', 'memorial'], ['chime']] }],
    cues: { '3:15-16': [['say', 'p1', 'The waters stand up!'], ['thunder']], '4:6-7': [['do', 'all', 'talk']], '4:24': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['What did the priests carry into the river?', 'The ark', 'A golden calf', 'A tent', 'A throne', 'Joshua 3:13-15'],
    ['What happened when their feet touched the water?', 'The waters stood and rose up on a heap', 'The river froze', 'A bridge appeared', 'Boats came', 'Joshua 3:15-16'],
    ['How many stones were taken from the Jordan?', 'Twelve', 'Seven', 'Forty', 'Three', 'Joshua 4:3'],
    ['Why were the stones set up?', 'As a memorial for the children', 'To build a wall', 'To sit upon', 'To mark a well', 'Joshua 4:6-7'],
  ],
});

chapter('jericho', {
  title: 'The Walls of Jericho', book: 'Joshua', ref: 'Joshua 5–6',
  intro: 'Jericho was shut up tight. None went out, and none came in. But God had a plan that no soldier would have thought of.',
  look: { ...JOSHUA, theme: 'sodom', hour: 7 },
  beats: [
    ['5:13'], ['5:14', 'Angel'], ['6:2', 'God'], ['6:3-5', 'God'],
    { goal: 'March round the city with the priests and their trumpets (0/8).' },
    ['6:10', 'Joshua'], ['6:11'], ['6:15'],
    { goal: 'On the seventh day, march round the city once more (0/8).' },
    ['6:16'],
    { goal: 'SHOUT, with all your might, till the walls come down!' },
    ['6:20'], ['6:22-23'],
    { goal: 'Bring Rahab and all her family out safely.' },
    ['6:25'], ['6:27'],
  ],
  scene: {
    places: { city: ['wall', 0, -50, { label: 'Jericho', r: 17, houses: 6, gap: 40 }], camp: ['camp', -10, 34, { label: 'Camp' }], safe: ['spot', 30, 10] },
    cast: { captain: ['camp', 'judah', 'e0d8c0', { name: 'Captain of the host', off: [8, -12], spear: true }], p1: ['camp', 'elder', 'f2ecdc', { name: 'Priest with trumpet', off: [-3, -8] }], p2: ['camp', 'israelite', 'f2ecdc', { off: [-5, -7] }], rahab: ['city', 'eve', 'b83a2e', { name: 'Rahab', off: [0, 0] }] },
    crowds: [['camp', 240, 30, 6]],
    start: ['camp', 2, -16],
    goals: [{ ring: ['city', 8, 25], each: [['chime']] }, { ring: ['city', 8, 25], each: [['chime']] }, { act: ['strike', 'city', 23], do: [['fall', 'city'], ['do', 'all', 'jump']] }, { to: 'city', off: [0, 14], do: [['walk', 'rahab', 'safe', 0, 0]] }],
    cues: { '6:3-5': [['follow', 'p1'], ['follow', 'p2']], '6:15': [['hour', 6]], '6:16': [['say', 'p1', 'SHOUT!'], ['do', 'all', 'jump']], '6:22-23': [['say', 'rahab', 'We are saved!']] },
  },
  trivia: [
    ['How many days did they go round the city?', 'Seven', 'Three', 'Forty', 'One', 'Joshua 6:3-4'],
    ['How many times did they go round on the seventh day?', 'Seven', 'Once', 'Twelve', 'Three', 'Joshua 6:15'],
    ['What did the priests blow?', "Trumpets of rams' horns", 'Silver flutes', 'Harps', 'Drums', 'Joshua 6:4'],
    ['What happened when the people shouted?', 'The wall fell down flat', 'The gate opened', 'It rained', 'The king came out', 'Joshua 6:20'],
  ],
});

chapter('ai', {
  title: "Achan's Secret & the City of Ai", book: 'Joshua', ref: 'Joshua 7–8',
  intro: 'After Jericho, one man took what God had said to leave alone, and hid it in his tent.',
  look: { ...JOSHUA, theme: 'moriah', hour: 10, set: { relief: 0.9 } },
  beats: [
    ['7:1'], ['7:5-6'], ['7:10-11', 'God'],
    { goal: 'Search the tents of Israel for what was hidden (0/3).' },
    ['7:19', 'Joshua'], ['7:20-21', 'Judah'], ['7:22-23'], ['8:1', 'God'], ['8:2', 'God'],
    { goal: 'Lead the army round to lie in wait behind the city of Ai.' },
    { goal: 'Stretch out the spear toward the city!' }, ['8:18'], ['8:19'],
    { goal: 'Build an altar of whole stones to the Lord on mount Ebal.' },
    { goal: 'Set the whole stones in place!' }, ['8:30-31'], ['8:34-35'],
  ],
  scene: {
    places: { camp: ['camp', -30, 30, { label: 'Camp', tents: 8, r: 15 }], city: ['wall', 55, -65, { label: 'Ai', r: 13, gap: 34 }], behind: ['rock', 90, -85, { label: 'Ambush' }], ebal: ['altar', -55, -40, { label: 'Mount Ebal' }] },
    cast: { achan: ['camp', 'nimrod', '8a4a6a', { name: 'Achan', off: [12, 4] }], elder1: ['camp', 'elder', 'd9d0b8', { name: 'Elder', off: [2, 3] }] },
    crowds: [['camp', 160, 30, 18]],
    start: ['camp', 0, 6],
    goals: [{ get: ['camp', 3, 'gold', 14], each: [['chime']] }, { to: 'behind', off: [0, 6] }, { act: ['raise', 'city'] }, { to: 'ebal', off: [0, 5] }, { act: ['build', 'ebal', 2.6] }],
    cues: { '7:5-6': [['do', 'player', 'pray']], '7:20-21': [['say', 'achan', 'I saw, I coveted, and took']], '8:18': [['say', 'elder1', 'Stretch out the spear!']], '8:19': [['fire', 'city', 3.0], ['quake']], '8:34-35': [['do', 'all', 'pray']] },
  },
  trivia: [
    ['Who took of the accursed thing?', 'Achan', 'Caleb', 'Joshua', 'Rahab', 'Joshua 7:1'],
    ['Where had he hidden it?', 'In the earth inside his tent', 'In a well', 'In a tree', 'In the river', 'Joshua 7:21'],
    ['What was the name of the city they could not take at first?', 'Ai', 'Jericho', 'Hazor', 'Gaza', 'Joshua 7:4-5'],
    ['What did Joshua build on mount Ebal?', 'An altar', 'A tower', 'A palace', 'A wall', 'Joshua 8:30'],
  ],
});

chapter('sunstill', {
  title: 'The Day the Sun Stood Still', book: 'Joshua', ref: 'Joshua 9–10',
  intro: 'The men of Gibeon were afraid, and they thought of a clever trick.',
  look: { ...JOSHUA, hour: 9 },
  beats: [
    ['9:3-5'], ['9:6'], ['9:14-15'], ['9:22', 'Joshua'],
    { goal: 'Draw water for the house of God with the Gibeonites (0/3).' },
    ['10:6'], ['10:8', 'God'],
    { goal: 'March all night to save Gibeon.' },
    ['10:11'], { goal: 'Lift your hands: Sun, stand thou still!' }, ['10:12', 'Joshua'], ['10:13'], ['10:14'],
  ],
  scene: {
    places: { camp: ['camp', -30, 34, { label: 'Gilgal' }], well: ['well', -4, 4], city: ['village', 60, -75, { label: 'Gibeon', gap: 34 }], field: ['spot', 30, -40] },
    cast: { gib: ['camp', 'israelite', '6a5a40', { name: 'Men of Gibeon', off: [8, -4] }], gib2: ['camp', 'builder', '5a4a34', { off: [10, -2] }], foe: ['city', 'nimrod', '5a2a2a', { name: 'Kings of the Amorites', crown: true, off: [-20, 14] }] },
    crowds: [['camp', 200, 30, 12], ['city', 140, 20, 34]],
    start: ['camp', 0, 0],
    goals: [{ get: ['well', 3, 'jar', 8] }, { to: 'city', off: [-18, 22] }, { act: ['raise', 'city'] }],
    cues: { '9:6': [['say', 'gib', 'We be come from a far country']], '9:22': [['say', 'gib', 'We did fear for our lives']], '10:11': [['weather', 'storm'], ['firefall', 'foe', 3.0], ['lie', 'foe']], '10:12': [['weather', 'clear'], ['hour', 12], ['say', 'player', 'Sun, stand thou still!']], '10:13': [['chime'], ['hour', 12]] },
  },
  trivia: [
    ['How did the Gibeonites trick Israel?', 'With old sacks, worn shoes and mouldy bread', 'With gold', 'With a letter', 'At night', 'Joshua 9:4-5'],
    ['What did Israel forget to do before making peace?', 'Ask counsel of the Lord', 'Count the men', 'Cross the river', 'Build a wall', 'Joshua 9:14'],
    ['What fell from heaven upon the enemy?', 'Great stones', 'Snow', 'Frogs', 'Sand', 'Joshua 10:11'],
    ['What stood still at Joshua’s word?', 'The sun and the moon', 'The river', 'The wind', 'The stars only', 'Joshua 10:12-13'],
  ],
});

chapter('caleb', {
  title: "Caleb's Mountain & Joshua's Choice", book: 'Joshua', ref: 'Joshua 14, 21, 24',
  intro: 'The land was being shared out. Old Caleb, still strong, came to Joshua with a request.',
  look: { ...JOSHUA, player: 'judah', shirt: 'a65a3a', hour: 15 },
  beats: [
    ['14:7', 'Judah'], ['14:10-11', 'Judah'], ['14:12', 'Judah'], ['14:13-14'],
    { goal: 'Climb up to take your mountain, Hebron.' },
    ['21:43-45'], ['24:1'],
    { goal: 'Gather with all the tribes at Shechem.' },
    ['24:14', 'Joshua'], ['24:15', 'Joshua'], ['24:16', 'People'], ['24:24', 'People'], ['24:26-27'], ['24:29'],
  ],
  scene: {
    places: { camp: ['camp', -30, 30, { label: 'Gilgal' }], shechem: ['tree', 40, 30, { label: 'Shechem', size: 1.8 }], stone: ['rock', 46, 34] },
    cast: { joshua: ['camp', 'elder', '6f7a92', { name: 'Joshua', off: [3, -3] }] },
    crowds: [['shechem', 260, 30, 9]],
    start: ['camp', 0, -6],
    goals: [{ to: 'peak', off: [0, 4] }, { to: 'shechem', off: [0, 8], do: [['walk', 'joshua', 'shechem', 2, 3]] }],
    cues: { '14:13-14': [['say', 'joshua', 'Hebron is yours, Caleb']], '24:15': [['say', 'joshua', 'As for me and my house...']], '24:16': [['do', 'all', 'jump']], '24:26-27': [['chime']] },
  },
  trivia: [
    ['How old was Caleb when he asked for his mountain?', 'Fourscore and five', 'Forty', 'One hundred and twenty', 'Sixty', 'Joshua 14:10'],
    ['What was Caleb given?', 'Hebron', 'Jericho', 'Egypt', 'Gaza', 'Joshua 14:13'],
    ['Whom did Joshua say he and his house would serve?', 'The Lord', 'Pharaoh', 'The gods of Egypt', 'Himself', 'Joshua 24:15'],
    ['Did any good thing God had spoken fail?', 'No, all came to pass', 'Yes, many', 'Only one', 'Nobody knows', 'Joshua 21:45'],
  ],
});

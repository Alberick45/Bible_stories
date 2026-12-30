// Judges and Ruth. (Judges 17-21 and Jephthah's daughter are left out: too harsh for a children's game.)
import { chapter } from './lib.mjs';

chapter('ehud', {
  title: 'Ehud & Shamgar', book: 'Judges', ref: 'Judges 1–3',
  intro: 'After Joshua died, the people forgot the Lord. When they cried for help, God raised up judges to save them.',
  look: { theme: 'moriah', player: 'youth', shirt: '7a6a46', hour: 10, set: { relief: 1.1 } },
  beats: [
    ['2:8'], ['2:10'], ['2:16'], ['3:9'], ['3:12'], ['3:15'],
    { goal: 'Carry the present to Eglon king of Moab.' },
    ['3:17'], ['3:19', 'Joshua'], ['3:20-21'], ['3:26'],
    { goal: 'Escape to mount Ephraim and blow the trumpet.' },
    ['3:27-28'], ['3:30'], ['3:31'],
    { goal: 'Pick up the ox goad and help Shamgar drive the Philistines away (0/4).' },
  ],
  scene: {
    places: { home: ['village', -40, 30, { label: 'Benjamin' }], palace: ['hall', 30, -40, { label: "Eglon's parlour", gap: 24 }], hill: ['rock', -35, -55, { label: 'Mount Ephraim' }], field: ['field', 40, 35] },
    cast: { eglon: ['palace', 'nimrod', '7a2a5a', { name: 'King Eglon', crown: true, size: 1.2, off: [0, -2] }], shamgar: ['field', 'builder', '6a5a30', { name: 'Shamgar', off: [0, 0] }] },
    crowds: [['hill', 90, 18, 7]],
    start: ['home', 0, 0],
    goals: [{ to: 'palace', off: [0, 3] }, { to: 'hill', off: [0, 5], do: [['chime'], ['say', 'player', 'Follow after me!']] }, { get: ['field', 4, 'wood', 10] }],
    cues: { '3:19': [['say', 'eglon', 'Keep silence!']], '3:20-21': [['quake'], ['lie', 'eglon']], '3:27-28': [['chime'], ['do', 'all', 'jump']], '3:31': [['say', 'shamgar', 'I have an ox goad!']] },
  },
  trivia: [
    ['Whom did God raise up to deliver Israel?', 'Judges', 'Pharaohs', 'Angels only', 'Merchants', 'Judges 2:16'],
    ['What was special about Ehud?', 'He was lefthanded', 'He was a giant', 'He was blind', 'He was a king', 'Judges 3:15'],
    ['What did Ehud blow on mount Ephraim?', 'A trumpet', 'A flute', 'A shell', 'A whistle', 'Judges 3:27'],
    ['What did Shamgar use against the Philistines?', 'An ox goad', 'A sling', 'A sword of gold', 'A net', 'Judges 3:31'],
  ],
});

chapter('deborah', {
  title: 'Deborah, Barak & Jael', book: 'Judges', ref: 'Judges 4–5',
  intro: 'A woman named Deborah judged Israel. She sat under a palm tree, and the people came to her.',
  look: { theme: 'laban', player: 'judah', shirt: '8a4a3a', hour: 9 },
  beats: [
    ['4:2-3'], ['4:4-5'], ['4:6', 'Deborah'],
    { goal: 'Go to Deborah under her palm tree.' },
    ['4:8', 'Judah'], ['4:9', 'Deborah'],
    { goal: 'Climb mount Tabor with your ten thousand men.' },
    ['4:14', 'Deborah'], ['4:15'], ['5:21'],
    { goal: 'Chase Sisera to the tent of Jael.' },
    ['4:17'], ['4:18', 'Woman'], ['4:19'], ['4:21'], ['4:22'],
    ['5:1-3', 'Deborah'], ['5:31', 'Deborah'],
  ],
  scene: {
    places: { palm: ['tree', -28, 14, { label: "Deborah's palm", col: '4a8a3a' }], army: ['camp', -10, 40, { label: 'Kedesh' }], tent: ['tent', 55, 20, { label: "Jael's tent", col: '8a6a46' }], river: ['spot', 35, -45] },
    cast: { deborah: ['palm', 'eve', '2e6a8a', { name: 'Deborah', off: [2, 2] }], sisera: ['river', 'nimrod', '5a2a2a', { name: 'Sisera', off: [0, 0], spear: true }], jael: ['tent', 'eve', 'b86a2a', { name: 'Jael', off: [-2, 3] }] },
    crowds: [['army', 180, 26, 8], ['river', 160, 22, 5]],
    start: ['army', 0, -10],
    goals: [{ who: 'deborah', off: [0, 2], do: [['follow', 'deborah']] }, { to: 'peak', off: [0, 4] }, { to: 'tent', off: [-4, 5] }],
    cues: { '4:14': [['say', 'deborah', 'Up! For this is the day!']], '5:21': [['weather', 'storm'], ['say', 'sisera', 'My chariots are stuck!']], '4:17': [['walk', 'sisera', 'tent', 1, 3]], '4:18': [['say', 'jael', 'Turn in, my lord; fear not']], '4:19': [['lie', 'sisera']], '5:1-3': [['weather', 'clear'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['Where did Deborah sit to judge Israel?', 'Under a palm tree', 'In a palace', 'By the sea', 'In a cave', 'Judges 4:5'],
    ['Whom did Deborah call to lead the army?', 'Barak', 'Gideon', 'Samson', 'Ehud', 'Judges 4:6'],
    ['What did Sisera have nine hundred of?', 'Chariots of iron', 'Camels', 'Ships', 'Towers', 'Judges 4:3'],
    ['What did Jael give Sisera to drink?', 'Milk', 'Water from a well', 'Wine', 'Oil', 'Judges 4:19'],
  ],
});

chapter('gideon', {
  title: "Gideon's Three Hundred", book: 'Judges', ref: 'Judges 6–7',
  intro: 'The Midianites came like grasshoppers and took away the food. Gideon was threshing wheat in secret, so that they would not find it.',
  look: { theme: 'rebekah', player: 'youth', shirt: 'a8863a', hour: 9 },
  beats: [
    ['6:2-4'], ['6:11'], ['6:12', 'Angel'], ['6:15', 'Gideon'], ['6:16', 'God'], ['6:21'],
    { goal: 'Throw down the altar of Baal by night.' },
    ['6:27'], ['6:36-37', 'Gideon'], ['6:38'], ['6:39-40'], ['7:2', 'God'], ['7:4-5'],
    { goal: 'Lead the men down to the water to drink.' },
    ['7:6-7'], ['7:16'],
    { goal: 'Take up the lamps, pitchers and trumpets (0/6).' },
    ['7:17', 'Gideon'],
    { goal: 'Surround the camp of Midian by night (0/6).' },
    { goal: 'Blow your trumpet and break your pitcher!' },
    ['7:20'], ['7:21'], ['7:22'], ['8:23', 'Gideon'],
  ],
  scene: {
    places: { farm: ['field', -35, 30, { label: "Gideon's threshing", n: 16 }], oak: ['tree', -50, 16, { size: 1.5 }], baal: ['idol', -12, -14, { label: 'Altar of Baal', col: '8a6a4a' }], fleece: ['spot', -30, 40], water: ['spot', 16, -18, { label: 'Well of Harod' }], midian: ['camp', 40, -80, { label: 'Camp of Midian', tents: 10, r: 18, gap: 34 }], store: ['spot', 0, 6] },
    cast: { purah: ['farm', 'israelite', '6a5a40', { name: 'Purah', off: [3, 0], follow: true }] },
    beasts: { sheep: ['sheep', 'fleece'] },
    crowds: [['water', 130, 16, 4], ['midian', 320, 26, 8]],
    start: ['farm', 0, 8],
    goals: [{ to: 'baal', off: [0, 4], do: [['fall', 'baal']] }, { to: 'water', off: [0, 4] }, { get: ['store', 6, 'lamp', 8] }, { ring: ['midian', 6, 28], each: [['chime']] }, { act: ['strike', 'midian', 24], do: [['chime']] }],
    cues: { '6:12': [['angel', 'oak'], ['say', 'angel', 'Thou mighty man of valour']], '6:21': [['fire', 'oak', 1.4]], '6:27': [['hour', 22]], '6:38': [['hour', 6]], '7:16': [['hour', 22]], '7:17': [['say', 'player', 'As I do, so shall ye do']], '7:20': [['fire', 'midian', 2.0], ['firefall', 'midian', 1.0], ['quake'], ['say', 'player', 'The sword of the Lord, and of Gideon!']], '7:21': [['thunder']], '7:22': [['fall', 'midian']], '8:23': [['hour', 9], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['What did Gideon lay on the floor to ask for a sign?', 'A fleece of wool', 'A cloak', 'A stone', 'A basket', 'Judges 6:37'],
    ['How many men were left to fight?', 'Three hundred', 'Ten thousand', 'Twelve', 'Forty', 'Judges 7:6-7'],
    ['What did each man carry?', 'A trumpet, and a lamp inside an empty pitcher', 'A sling and stones', 'A spear and shield', 'A bow', 'Judges 7:16'],
    ['Who did Gideon say should rule over the people?', 'The Lord', 'Himself', 'His son', 'The Midianites', 'Judges 8:23'],
  ],
});

chapter('jotham', {
  title: 'The Trees Who Wanted a King', book: 'Judges', ref: 'Judges 9',
  intro: 'After Gideon, a cruel man made himself king. His young brother Jotham escaped, and told the people a story.',
  look: { theme: 'joseph', player: 'youth', shirt: '4a7a46', hour: 11 },
  beats: [
    ['9:6'], ['9:7', 'Narrator'],
    { goal: 'Climb to the top of mount Gerizim and call to the men of Shechem.' },
    ['9:8-9'], ['9:10-11'], ['9:12-13'],
    { goal: 'Visit the olive, the fig and the vine of your story (0/3).' },
    ['9:14-15'], ['9:21'], ['9:56'],
  ],
  scene: {
    places: { shechem: ['village', -30, 30, { label: 'Shechem' }], olive: ['tree', 30, 25, { col: '6a7a4a', label: 'Olive tree' }], fig: ['tree', 45, -5, { col: '3f7a2e', label: 'Fig tree' }], vine: ['vineyard', 20, -30, { label: 'Vine' }] },
    cast: { abi: ['shechem', 'nimrod', '6a2a5a', { name: 'Abimelech', crown: true, off: [0, 0] }] },
    crowds: [['shechem', 120, 16, 4]],
    start: ['shechem', 0, 20],
    goals: [{ to: 'peak', off: [0, 4] }, { visit: ['olive', 'fig', 'vine'], off: [0, 5], each: [['chime']] }],
    cues: { '9:8-9': [['say', 'player', 'Listen to the trees!']], '9:56': [['weather', 'clear']] },
  },
  trivia: [
    ['Who told the story of the trees?', 'Jotham', 'Gideon', 'Abimelech', 'Samson', 'Judges 9:7'],
    ['What did the trees want?', 'A king over them', 'More rain', 'To move away', 'A wall', 'Judges 9:8'],
    ['Which tree would not leave its fatness to be king?', 'The olive tree', 'The oak', 'The cedar', 'The palm', 'Judges 9:9'],
    ['Which one finally said yes?', 'The bramble', 'The fig', 'The vine', 'The olive', 'Judges 9:14-15'],
  ],
});

chapter('samson1', {
  title: "Samson's Riddle", book: 'Judges', ref: 'Judges 13–14',
  intro: 'An angel told a man and his wife that they would have a son, and that no razor should ever touch his head.',
  look: { theme: 'joseph', player: 'nimrod', shirt: 'a8522a', hour: 10 },
  beats: [
    ['13:2-3'], ['13:5', 'Angel'], ['13:20'], ['13:24'], ['14:5'],
    { goal: 'Walk down through the vineyards of Timnath.' },
    { goal: 'A young lion roars at you! Wrestle it with your bare hands.' },
    ['14:6'], ['14:8-9'],
    { goal: 'Gather honey from the lion for your father and mother (0/3).' },
    ['14:12', 'Samson'], ['14:14', 'Samson'],
    { goal: 'Go to the wedding feast.' },
    ['14:18'],
  ],
  scene: {
    places: { home: ['village', -40, 30, { label: 'Zorah' }], altar: ['altar', -30, 6], vines: ['vineyard', 8, -20, { label: 'Timnath' }], lion: ['spot', 30, -45], feast: ['feast', 55, 10, { label: 'The feast' }] },
    cast: { manoah: ['altar', 'elder', '8a7a5a', { name: 'Manoah', off: [3, 3] }], guest: ['feast', 'cain', '5a4a7a', { name: 'Guest', off: [3, 0] }] },
    beasts: { lion: ['lion', 'lion', { radius: 3 }] },
    crowds: [['feast', 40, 9, 4]],
    start: ['home', 0, 0],
    goals: [{ to: 'vines', off: [0, 8] }, { act: ['wrestle', 'lion'], do: [['lie', 'lion'], ['quake']] }, { get: ['lion', 3, 'gold', 4] }, { to: 'feast', off: [0, 5] }],
    cues: { '13:5': [['angel', 'altar']], '13:20': [['fire', 'altar', 2.0, 1.8]], '14:14': [['say', 'player', 'Guess my riddle!']], '14:18': [['say', 'guest', 'What is sweeter than honey?'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['What was never to come on Samson’s head?', 'A razor', 'A crown', 'Water', 'Oil', 'Judges 13:5'],
    ['What animal did Samson overcome with his bare hands?', 'A young lion', 'A bear', 'A wolf', 'A bull', 'Judges 14:5-6'],
    ['What did he later find inside it?', 'A swarm of bees and honey', 'Gold', 'A scroll', 'Water', 'Judges 14:8'],
    ['Finish the riddle: Out of the strong came forth...', 'sweetness', 'silver', 'sorrow', 'a song', 'Judges 14:14'],
  ],
});

chapter('samson2', {
  title: 'Samson & the Great Pillars', book: 'Judges', ref: 'Judges 15–16',
  intro: 'Samson judged Israel twenty years. The Philistines feared his great strength, and looked for the secret of it.',
  look: { theme: 'sodom', player: 'nimrod', shirt: 'a8522a', hour: 17 },
  beats: [
    ['15:14-15'],
    { goal: 'Carry the gates of Gaza up to the top of the hill.' },
    ['16:3'], ['16:4-5'], ['16:6', 'Woman'], ['16:15', 'Woman'], ['16:17', 'Samson'], ['16:19-20'], ['16:21'],
    { goal: 'Turn the millstone in the prison house (0/4).' },
    ['16:22'], ['16:23'], ['16:25'],
    { goal: 'Go to the two middle pillars of the house.' },
    ['16:28', 'Samson'],
    { goal: 'Push the two pillars with all your strength!' },
    ['16:29-30'], ['16:31'],
  ],
  scene: {
    places: { gaza: ['gate', -20, -20, { label: 'Gaza' }], hill: ['rock', -55, -50], delilah: ['tent', -30, 25, { label: "Delilah's house", col: '8a3a6a' }], mill: ['well', 10, 30, { label: 'Prison house' }], house: ['pillars', 35, -35, { label: 'House of Dagon', gap: 26 }] },
    cast: { delilah: ['delilah', 'eve', '8a2a5a', { name: 'Delilah', off: [2, 3] }], lord: ['house', 'nimrod', '7a2a2a', { name: 'Lords of the Philistines', off: [-4, -2.5] }], lad: ['house', 'youth', '8a7a5a', { name: 'A lad', size: 0.75, off: [2.4, 0.4] }] },
    crowds: [['house', 110, 16, 9]],
    start: ['gaza', 0, 8],
    goals: [{ to: 'hill', off: [0, 5] }, { ring: ['mill', 4, 4.5] }, { to: 'house', off: [0, 1], do: [['say', 'player', 'Strengthen me, only this once']] }, { act: ['push', 'house'], do: [['fall', 'house'], ['lie', 'lord']] }],
    cues: { '16:3': [['hour', 0.5]], '16:6': [['hour', 17], ['say', 'delilah', 'Tell me your secret']], '16:15': [['say', 'delilah', 'Thou hast mocked me!']], '16:19-20': [['lie', 'delilah']], '16:25': [['say', 'lord', 'Make us sport!'], ['rise', 'delilah']], '16:29-30': [['quake']] },
  },
  trivia: [
    ['What did Samson carry to the top of a hill?', 'The gates of the city', 'A millstone', 'A tower', 'A well', 'Judges 16:3'],
    ['Who coaxed his secret from him?', 'Delilah', 'Jael', 'Deborah', 'Ruth', 'Judges 16:4-17'],
    ['What happened to his hair in prison?', 'It began to grow again', 'It turned white', 'It fell out', 'Nothing', 'Judges 16:22'],
    ['What did Samson take hold of at the end?', 'The two middle pillars', 'A sword', 'The king', 'The gates', 'Judges 16:29'],
  ],
});

chapter('ruth', {
  title: 'Ruth & Naomi', book: 'Ruth', ref: 'Ruth 1–2',
  intro: 'In the days of the judges there was a famine, and a family from Bethlehem went to live in Moab.',
  look: { theme: 'rebekah', player: 'kate', shirt: '3a6a8a', woman: true, hour: 8 },
  beats: [
    ['1:1-3'], ['1:5'], ['1:8', 'Naomi'], ['1:14'], ['1:16', 'Ruth'], ['1:19'],
    { goal: 'Walk with Naomi all the way to Bethlehem.' },
    ['1:22'], ['2:2', 'Ruth'], ['2:3'],
    { goal: 'Glean ears of barley after the reapers (0/8).' },
    ['2:4'], ['2:5'], ['2:8-9'], ['2:11-12'], ['2:17'], ['2:20', 'Naomi'],
    { goal: 'Carry the barley home to Naomi.' },
    ['2:23'],
  ],
  scene: {
    places: { moab: ['camp', -60, 40, { label: 'Moab', tents: 3, r: 7 }], town: ['village', 30, -40, { label: 'Bethlehem' }], field: ['field', 40, 30, { label: "Boaz's field" }] },
    cast: { naomi: ['moab', 'eve', '5a4a5a', { name: 'Naomi', off: [2, -4], follow: true }], orpah: ['moab', 'eve', '8a5a3a', { name: 'Orpah', off: [-3, -3] }], boaz: ['field', 'judah', 'a8823a', { name: 'Boaz', off: [-6, -4] }] },
    crowds: [['field', 30, 16, 9]],
    start: ['moab', 0, -7],
    goals: [{ to: 'town', off: [0, 0] }, { get: ['field', 8, 'grain', 11] }, { to: 'town', off: [3, 3], do: [['say', 'naomi', 'Blessed be he!']] }],
    cues: { '1:8': [['say', 'naomi', 'Go, return to your mother’s house']], '1:16': [['say', 'player', 'Whither thou goest, I will go']], '2:4': [['say', 'boaz', 'The Lord be with you']], '2:8-9': [['walk', 'boaz', 'field', 2, 2]] },
  },
  trivia: [
    ['Who said, Whither thou goest, I will go?', 'Ruth', 'Naomi', 'Orpah', 'Rahab', 'Ruth 1:16'],
    ['To which town did Ruth and Naomi go?', 'Bethlehem', 'Jericho', 'Shechem', 'Hebron', 'Ruth 1:19'],
    ['What was Ruth gathering in the fields?', 'Ears of barley', 'Grapes', 'Olives', 'Figs', 'Ruth 1:22'],
    ['Whose field did she come to?', "Boaz's", "Elimelech's", "Jesse's", "Saul's", 'Ruth 2:3'],
  ],
});

chapter('boaz', {
  title: 'Boaz the Kinsman', book: 'Ruth', ref: 'Ruth 3–4',
  intro: 'The harvest was ending. Naomi wished her daughter a home and a family of her own.',
  look: { theme: 'rebekah', player: 'kate', shirt: '3a6a8a', woman: true, hour: 19 },
  beats: [
    ['3:1-2', 'Naomi'], ['3:5', 'Ruth'],
    { goal: 'Go down to the threshingfloor.' },
    ['3:8-9'], ['3:10-11'], ['3:15'],
    { goal: 'Carry six measures of barley back to Naomi (0/6).' },
    ['4:1'], ['4:9-10'], ['4:11', 'People'], ['4:13'], ['4:14', 'Woman'], ['4:17'], ['4:22'],
  ],
  scene: {
    places: { town: ['village', -30, 30, { label: 'Bethlehem' }], floor: ['field', 30, -30, { label: 'Threshingfloor', n: 14 }], gate: ['gate', -5, -10, { label: 'City gate' }] },
    cast: { naomi: ['town', 'eve', '5a4a5a', { name: 'Naomi', off: [2, 2] }], boaz: ['floor', 'judah', 'a8823a', { name: 'Boaz', off: [0, 0] }], elder1: ['gate', 'elder', 'd9d0b8', { name: 'Elders', off: [3, 3] }] },
    crowds: [['gate', 60, 12, 5]],
    start: ['town', 0, 0],
    goals: [{ to: 'floor', off: [0, 3] }, { get: ['floor', 6, 'grain', 8] }],
    cues: { '3:10-11': [['say', 'boaz', 'Fear not, my daughter']], '3:15': [['hour', 5.5]], '4:1': [['hour', 9], ['walk', 'boaz', 'gate', 0, 3]], '4:11': [['say', 'elder1', 'We are witnesses'], ['do', 'all', 'jump']], '4:13': [['chime']] },
  },
  trivia: [
    ['What relation was Boaz to the family?', 'A near kinsman', 'A brother', 'A stranger', 'A servant', 'Ruth 3:2'],
    ['How many measures of barley did Boaz give Ruth?', 'Six', 'Two', 'Ten', 'Twelve', 'Ruth 3:15'],
    ['What was Ruth’s son called?', 'Obed', 'Jesse', 'David', 'Samuel', 'Ruth 4:17'],
    ['Obed was the grandfather of which king?', 'David', 'Saul', 'Solomon', 'Ahab', 'Ruth 4:17'],
  ],
});

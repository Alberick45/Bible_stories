// Leviticus, Numbers and Deuteronomy.
import { chapter } from './lib.mjs';

const MOSES = { theme: 'sinai', player: 'moses', shirt: 'd8cdb0' };
const moses = { name: 'Moses', off: [3, 2] };

chapter('priests', {
  title: 'The First Priests', book: 'Leviticus', ref: 'Leviticus 8–10',
  intro: 'The tabernacle stood in the midst of the camp. Now Aaron and his sons must be made ready to serve in it.',
  look: { ...MOSES, hour: 9 },
  beats: [
    ['8:1-3', 'God'], ['8:6-9'], ['8:12-13'],
    { goal: 'Bring the offering of unleavened bread to the door of the tabernacle (0/3).' },
    ['9:1-4', 'Moses'], ['9:5-7'], ['9:22-23'],
    { goal: 'Stand before the altar, where the whole congregation waits.' },
    ['9:24'], ['10:1-2'], ['10:3'], ['10:8-11', 'God'],
  ],
  scene: {
    places: { tent: ['tabernacle', 10, -40, { label: 'Tabernacle', gap: 26 }], camp: ['camp', -34, 22, { label: 'Camp' }], table: ['spot', -10, -8] },
    cast: { aaron: ['tent', 'elder', 'e8e0cc', { name: 'Aaron', off: [-3, 12] }], nadab: ['tent', 'youth', 'e8e0cc', { name: 'Nadab', off: [3, 9] }], abihu: ['tent', 'youth', 'e8e0cc', { name: 'Abihu', off: [5, 9] }] },
    crowds: [['tent', 180, 30, 16]],
    start: ['tent', 0, 24],
    goals: [{ get: ['table', 3, 'bread', 7] }, { to: 'tent', off: [0, 9] }],
    cues: { '8:6-9': [['say', 'aaron', 'Holiness to the Lord']], '9:24': [['firefall', 'tent', 1.5], ['do', 'all', 'pray']], '10:1-2': [['fire', 'nadab', 1.2], ['lie', 'nadab'], ['lie', 'abihu']] },
  },
  trivia: [
    ['Who were set apart as the first priests?', 'Aaron and his sons', 'Joshua and Caleb', 'The elders', 'The Egyptians', 'Leviticus 8:1-13'],
    ['What came out from before the Lord and consumed the offering?', 'Fire', 'Water', 'Wind', 'Smoke only', 'Leviticus 9:24'],
    ['What did the people do when they saw it?', 'They shouted and fell on their faces', 'They ran home', 'They laughed', 'They fell asleep', 'Leviticus 9:24'],
    ['What did Nadab and Abihu offer?', 'Strange fire', 'A lamb', 'Fine flour', 'Gold', 'Leviticus 10:1'],
  ],
});

chapter('atonement', {
  title: 'The Scapegoat & the Jubilee', book: 'Leviticus', ref: 'Leviticus 16, 19, 25',
  intro: 'God taught His people how their sins could be carried away, and how to be kind to one another.',
  look: { ...MOSES, player: 'elder', shirt: 'f2ecdc', hour: 8 },
  beats: [
    ['16:2', 'God'], ['16:5'], ['16:7-10'],
    { goal: 'Go to the two goats at the door of the tabernacle.' },
    ['16:15'], ['16:21', 'God'],
    { goal: 'Lead the scapegoat far away into the wilderness.' },
    ['16:22'], ['16:30'],
    ['19:9-10', 'God'],
    { goal: 'Leave gleanings in the corners of the field for the poor (0/4).' },
    ['19:18', 'God'], ['19:32', 'God'], ['25:10', 'God'], ['26:12', 'God'],
  ],
  scene: {
    places: { tent: ['tabernacle', -6, -30, { label: 'Tabernacle', gap: 24 }], wild: ['rock', 70, -80, { label: 'Wilderness' }], field: ['field', -50, 30, { label: 'Harvest field' }] },
    cast: { priest2: ['tent', 'israelite', 'c9b27a', { off: [6, 12] }] },
    beasts: { goat: ['goat', 'tent', { off: [-2, 12] }], goat2: ['goat', 'tent', { off: [2, 12] }] },
    crowds: [['tent', 120, 30, 17]],
    start: ['tent', 0, 24],
    goals: [{ to: 'tent', off: [0, 12], do: [['chime']] }, { to: 'wild', off: [0, 6] }, { get: ['field', 4, 'grain', 9] }],
    cues: { '16:7-10': [['say', 'goat', 'Baa!']], '16:21': [['follow', 'goat']], '16:22': [['walk', 'goat', 'wild', 6, -30]], '25:10': [['chime'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['How many goats were brought on the day of atonement?', 'Two', 'One', 'Seven', 'Twelve', 'Leviticus 16:7'],
    ['Where was the scapegoat sent?', 'Into the wilderness', 'Into the river', 'Back to Egypt', 'Into the city', 'Leviticus 16:21-22'],
    ['Whom did God say to love as thyself?', 'Thy neighbour', 'Only thy family', 'The king', 'The rich', 'Leviticus 19:18'],
    ['What was the fiftieth year called?', 'A jubile', 'A sabbath', 'A passover', 'A harvest', 'Leviticus 25:10'],
  ],
});

chapter('spies', {
  title: 'Twelve Spies', book: 'Numbers', ref: 'Numbers 13–14',
  intro: 'The land God promised lay just ahead. Moses chose one man from every tribe to go and look at it.',
  look: { theme: 'joseph', player: 'israelite', shirt: 'c9b27a', hour: 8 },
  beats: [
    ['13:1-2', 'God'], ['13:17-20', 'Moses'],
    { goal: 'Go up into Canaan and reach the brook of Eshcol.' },
    ['13:23'],
    { goal: 'Gather the grapes, figs and pomegranates of the land (0/5).' },
    ['13:26-28'], ['13:30'], ['13:31-33'], ['14:2,6-9'], ['14:10'], ['14:30', 'God'], ['14:31', 'God'],
  ],
  scene: {
    places: { camp: ['camp', -20, 40, { label: 'Kadesh' }], vines: ['vineyard', 60, -70, { label: 'Eshcol' }], city: ['wall', 95, -130, { label: 'Walled city', r: 16, gap: 30 }] },
    cast: { moses: ['camp', 'moses', 'd8cdb0', moses], caleb: ['camp', 'judah', 'a65a3a', { name: 'Caleb', off: [-3, 3] }], joshua: ['camp', 'youth', '6f7a92', { name: 'Joshua', off: [-5, 1] }], giant: ['city', 'nimrod', '6a2a2a', { name: 'Son of Anak', size: 2.1, off: [0, 20], spear: true }] },
    crowds: [['camp', 160, 30, 13]],
    start: ['camp', 0, 14],
    goals: [{ to: 'vines', off: [0, 9], do: [['follow', 'caleb'], ['follow', 'joshua']] }, { get: ['vines', 5, 'grapes', 7] }],
    cues: { '13:17-20': [['say', 'moses', 'Be ye of good courage']], '13:26-28': [['walk', 'caleb', 'camp', -3, 4], ['walk', 'joshua', 'camp', -5, 2]], '13:30': [['say', 'caleb', 'We are well able!']], '13:31-33': [['say', 'giant', 'Ho! Ho!']], '14:2,6-9': [['say', 'joshua', 'Fear them not!']] },
  },
  trivia: [
    ['How many men were sent to search the land?', 'Twelve', 'Two', 'Seven', 'Seventy', 'Numbers 13:2-16'],
    ['How was the great cluster of grapes carried?', 'Between two men on a staff', 'In a cart', 'On a camel', 'In a sack', 'Numbers 13:23'],
    ['Who said, Let us go up at once, for we are well able?', 'Caleb', 'Aaron', 'Korah', 'Balak', 'Numbers 13:30'],
    ['What did ten spies say they looked like beside the giants?', 'Grasshoppers', 'Ants', 'Sheep', 'Children', 'Numbers 13:33'],
  ],
});

chapter('quail', {
  title: 'Murmuring, Quails & Miriam', book: 'Numbers', ref: 'Numbers 11–12',
  intro: 'The people were tired of manna, and began to complain. Even Moses felt the load was too heavy to carry alone.',
  look: { ...MOSES, hour: 10 },
  beats: [
    ['11:4-6'], ['11:11,14', 'Moses'], ['11:16-17', 'God'],
    { goal: 'Gather the seventy elders at the tabernacle (0/5).' },
    ['11:24-25'], ['11:26-27'], ['11:28-29', 'Moses'], ['11:31'],
    { goal: 'Gather the quails that the wind has brought (0/6).' },
    ['12:1-2'], ['12:5-6'], ['12:10'], ['12:13', 'Moses'], ['12:15'],
  ],
  scene: {
    places: { tent: ['tabernacle', 0, -38, { label: 'Tabernacle', gap: 24 }], camp: ['camp', -30, 24, { label: 'Camp' }], plain: ['spot', 40, 20] },
    cast: { aaron: ['tent', 'elder', 'e8e0cc', { name: 'Aaron', off: [-5, 12] }], miriam: ['tent', 'eve', 'b8654a', { name: 'Miriam', off: [5, 12] }], joshua: ['tent', 'youth', '6f7a92', { name: 'Joshua', off: [3, 16] }] },
    crowds: [['camp', 200, 30, 13]],
    start: ['tent', 0, 22],
    goals: [{ get: ['tent', 5, 'light', 18] }, { get: ['plain', 6, 'bread', 11] }],
    cues: { '11:28-29': [['say', 'joshua', 'My lord Moses, forbid them!']], '11:31': [['weather', 'cloudy']], '12:1-2': [['say', 'miriam', 'Hath he not spoken also by us?']], '12:5-6': [['pillar', 'tent', false]], '12:13': [['do', 'player', 'pray']], '12:15': [['chime'], ['weather', 'clear']] },
  },
  trivia: [
    ['How many elders did God tell Moses to gather?', 'Seventy', 'Twelve', 'Three hundred', 'Forty', 'Numbers 11:16'],
    ['What did the wind bring from the sea?', 'Quails', 'Doves', 'Fish', 'Locusts', 'Numbers 11:31'],
    ['Who were Moses brother and sister who spoke against him?', 'Aaron and Miriam', 'Caleb and Joshua', 'Korah and Dathan', 'Nadab and Abihu', 'Numbers 12:1'],
    ['What did Moses cry to the Lord for Miriam?', 'Heal her now, O God', 'Send her away', 'Let her sleep', 'Give her manna', 'Numbers 12:13'],
  ],
});

chapter('rod', {
  title: 'Korah & the Budding Rod', book: 'Numbers', ref: 'Numbers 16–17',
  intro: 'Some men were jealous of Moses and Aaron, and wanted their place.',
  look: { ...MOSES, hour: 7 },
  beats: [
    ['16:1-3'], ['16:5', 'Moses'], ['16:23-26'],
    { goal: 'Warn the people to step away from the tents of the rebels.' },
    ['16:31-33'], ['17:1-2,5', 'God'],
    { goal: 'Gather the twelve rods of the tribes (0/6).' },
    ['17:7'], ['17:8'], ['17:10', 'God'],
  ],
  scene: {
    places: { tent: ['tabernacle', 0, -42, { label: 'Tabernacle', gap: 24 }], rebels: ['camp', 34, 0, { label: 'Tents of Korah', tents: 4, r: 8 }], camp: ['camp', -34, 26, { label: 'Camp' }] },
    cast: { korah: ['rebels', 'nimrod', '6a2a4a', { name: 'Korah', off: [0, 3] }], aaron: ['tent', 'elder', 'e8e0cc', { name: 'Aaron', off: [-3, 12] }] },
    crowds: [['camp', 150, 28, 13]],
    start: ['tent', 0, 20],
    goals: [{ to: 'rebels', off: [-13, 6] }, { get: ['camp', 6, 'wood', 14] }],
    cues: { '16:1-3': [['say', 'korah', 'Ye take too much upon you!']], '16:31-33': [['quake'], ['fall', 'rebels'], ['hide', 'korah']], '17:8': [['chime'], ['put', 'fruit', 'aaron', 3], ['say', 'aaron', 'Buds, blossoms and almonds!']] },
  },
  trivia: [
    ['Who led the rebellion against Moses?', 'Korah', 'Caleb', 'Balaam', 'Aaron', 'Numbers 16:1-3'],
    ['What happened to the ground under the rebels?', 'It opened', 'It froze', 'It bloomed', 'It turned to water', 'Numbers 16:31-32'],
    ["Whose rod budded?", "Aaron's", "Moses'", "Korah's", "Joshua's", 'Numbers 17:8'],
    ['What fruit did the rod bear?', 'Almonds', 'Figs', 'Grapes', 'Olives', 'Numbers 17:8'],
  ],
});

chapter('brass', {
  title: 'The Rock & the Brazen Serpent', book: 'Numbers', ref: 'Numbers 20–21',
  intro: 'Forty years were nearly over. There was no water, and the people grumbled once again.',
  look: { ...MOSES, hour: 9 },
  beats: [
    ['20:2'], ['20:7-8', 'God'],
    { goal: 'Take the rod and go to the rock before all the people.' },
    ['20:10', 'Moses'], { goal: 'Strike the rock with your rod!' }, ['20:11'], ['20:12', 'God'], ['20:28'],
    ['21:4-6'], ['21:7', 'People'], ['21:8', 'God'],
    { goal: 'Go and lift up the serpent of brass upon a pole.' },
    { goal: 'Lift up the serpent for all to see!' }, ['21:9'], ['21:16-17'],
  ],
  scene: {
    places: { rock: ['rock', 30, -40, { label: 'Meribah' }], pole: ['pole', -36, -20, { hidden: true }], camp: ['camp', -20, 34, { label: 'Camp' }] },
    cast: { aaron: ['rock', 'elder', 'e8e0cc', { name: 'Aaron', off: [-5, 5] }] },
    beasts: {},
    crowds: [['rock', 120, 22, 9]],
    start: ['camp', 6, -8],
    goals: [{ to: 'rock', off: [0, 5] }, { act: ['smite', 'rock', 3.4] }, { to: 'pole', off: [0, 3], do: [['show', 'pole'], ['chime']] }, { act: ['raise', 'pole', 4] }],
    cues: { '20:10': [['do', 'player', 'angry']], '20:11': [['thunder'], ['put', 'jar', 'rock', 4]], '20:28': [['hide', 'aaron']], '21:4-6': [['weather', 'cloudy']], '21:9': [['weather', 'clear'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['What did God tell Moses to do to the rock?', 'Speak to it', 'Strike it twice', 'Pour oil on it', 'Climb it', 'Numbers 20:8'],
    ['What did Moses do instead?', 'He smote the rock twice', 'He walked away', 'He sang', 'He dug a well', 'Numbers 20:11'],
    ['What did Moses make and put upon a pole?', 'A serpent of brass', 'A golden calf', 'A lamp', 'A banner', 'Numbers 21:9'],
    ['What happened when a bitten man looked at it?', 'He lived', 'He slept', 'He ran', 'He forgot', 'Numbers 21:9'],
  ],
});

chapter('balaam', {
  title: "Balaam's Talking Donkey", book: 'Numbers', ref: 'Numbers 22–24',
  intro: 'Balak king of Moab was afraid of Israel, and sent for a man named Balaam to curse them.',
  look: { theme: 'rebekah', player: 'elder', shirt: '8a6aa0', hour: 7 },
  beats: [
    ['22:5-6', 'King'], ['22:12', 'God'], ['22:21'],
    { goal: 'Ride with your donkey along the road to Moab.' },
    ['22:22-23'],
    { goal: 'Press on, between the walls of the vineyards.' },
    ['22:24-25'],
    { goal: 'Go on to the narrow place.' },
    ['22:26-27'], ['22:28'], ['22:29', 'Balaam'], ['22:30'], ['22:31'], ['22:32', 'Angel'], ['22:34', 'Balaam'],
    { goal: 'Go up to the high places and look upon the tents of Israel.' },
    ['23:8', 'Balaam'], ['23:11-12', 'King'], ['24:5', 'Balaam'], ['24:17', 'Balaam'],
  ],
  scene: {
    places: { home: ['tent', -40, 30, { label: "Balaam's house" }], vines: ['vineyard', -6, -6], wallway: ['vineyard', 22, -30], narrow: ['rock', 46, -52, { label: 'Narrow place' }], high: ['altar', 80, -90, { label: 'High places of Baal' }], camp: ['camp', 130, -40, { label: 'Israel', tents: 10, r: 18 }] },
    cast: { balak: ['high', 'nimrod', '7a2a2a', { name: 'King Balak', crown: true, off: [4, 2] }] },
    beasts: { donkey: ['donkey', 'home', { off: [3, 3] }] },
    crowds: [['camp', 320, 30, 6]],
    start: ['home', 0, 8],
    goals: [{ to: 'vines', off: [0, 7] }, { to: 'wallway', off: [0, 7] }, { to: 'narrow', off: [-4, 5] }, { to: 'high', off: [-5, 4] }],
    cues: { '22:5-6': [['say', 'balak', 'Come, curse me this people!']], '22:21': [['follow', 'donkey']], '22:22-23': [['angel', 'vines'], ['say', 'donkey', '...!']], '22:24-25': [['say', 'donkey', 'Eee-aww!']], '22:28': [['say', 'donkey', 'What have I done unto thee?']], '22:31': [['angel', 'narrow'], ['lie', 'donkey']], '23:8': [['rise', 'donkey'], ['say', 'balak', 'What hast thou done?']] },
  },
  trivia: [
    ['Who wanted Balaam to curse Israel?', 'Balak king of Moab', 'Pharaoh', 'Og', 'Moses', 'Numbers 22:5-6'],
    ['Who saw the angel first?', 'The donkey', 'Balaam', 'Balak', 'A shepherd', 'Numbers 22:23'],
    ['Who opened the mouth of the donkey?', 'The Lord', 'Balaam', 'A magician', 'Balak', 'Numbers 22:28'],
    ['Instead of cursing Israel, what did Balaam do?', 'He blessed them', 'He fought them', 'He hid', 'He went to Egypt', 'Numbers 23:11'],
  ],
});

chapter('nebo', {
  title: "Moses' Farewell on Mount Nebo", book: 'Deuteronomy', ref: 'Deuteronomy 6, 31, 34',
  intro: 'Moses was a hundred and twenty years old. Before he died, he gave his people words to remember for ever.',
  look: { ...MOSES, hour: 16 },
  beats: [
    ['6:4-5', 'Moses'], ['6:6-7', 'Moses'],
    { goal: 'Write the words of the Lord upon the doorposts of the houses (0/3).' },
    ['31:2', 'Moses'], ['31:6', 'Moses'], ['31:7-8', 'Moses'],
    { goal: 'Lay your hand upon Joshua in the sight of all Israel.' },
    ['31:23'],
    { goal: 'Climb Mount Nebo to see the promised land.' },
    ['34:1-3'], ['34:4', 'God'], ['34:5-6'], ['34:7-8'], ['34:9'], ['34:10'],
  ],
  scene: {
    places: { camp: ['camp', -30, 28, { label: 'Plains of Moab' }], h1: ['tent', -4, 24], h2: ['tent', 12, 36], h3: ['tent', 22, 18] },
    cast: { joshua: ['camp', 'youth', '6f7a92', { name: 'Joshua', off: [4, 1] }] },
    crowds: [['camp', 220, 30, 13]],
    start: ['camp', 0, 14],
    goals: [{ visit: ['h1', 'h2', 'h3'], off: [0, 4], each: [['chime']] }, { who: 'joshua', off: [0, 2], do: [['say', 'joshua', 'I will be strong and of good courage']] }, { to: 'peak', off: [-5, 4] }],
    cues: { '31:23': [['do', 'joshua', 'pray']], '34:5-6': [['hour', 19.4]], '34:9': [['hour', 8.0]] },
  },
  trivia: [
    ['How shalt thou love the Lord thy God?', 'With all thine heart, soul and might', 'Only on the sabbath', 'When it is easy', 'With gold', 'Deuteronomy 6:5'],
    ['Who led Israel after Moses?', 'Joshua', 'Caleb', 'Aaron', 'Eleazar', 'Deuteronomy 31:7'],
    ['From which mountain did Moses see the land?', 'Nebo', 'Sinai', 'Ararat', 'Carmel', 'Deuteronomy 34:1'],
    ['How old was Moses when he died?', 'An hundred and twenty', 'Eighty', 'Forty', 'Two hundred', 'Deuteronomy 34:7'],
  ],
});

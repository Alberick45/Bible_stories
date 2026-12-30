// 1-2 Chronicles (the stories Kings does not tell), Ezra and Nehemiah.
import { chapter } from './lib.mjs';

chapter('jabez', {
  title: "Jabez's Prayer & David's Gifts", book: '1 Chronicles', ref: '1 Chronicles 4, 12, 16, 29',
  intro: 'Hidden among long lists of names are small treasures: a prayer, brave helpers, and a song.',
  look: { theme: 'rebekah', player: 'judah', shirt: '2a5a7a', hour: 9 },
  beats: [
    ['4:9'], ['4:10'],
    { goal: 'Pray as Jabez prayed, on the hill of your inheritance.' },
    ['12:8'], ['12:32'],
    { goal: 'Welcome the mighty men who come to help David (0/4).' },
    ['16:8-9', 'David'], ['16:12', 'David'], ['28:9', 'David'], ['29:5', 'David'],
    { goal: 'Bring your own willing gift for the house of the Lord (0/5).' },
    ['29:9'], ['29:11', 'David'], ['29:14', 'David'],
  ],
  scene: {
    places: { home: ['village', -34, 30, { label: 'Bethlehem', n: 5 }], hill: ['altar', 30, -34, { label: 'Hill of prayer' }], camp: ['camp', 28, 30, { label: "David's camp" }], store: ['market', -20, -30, { label: 'Gifts' }] },
    cast: { mother: ['home', 'eve', '8a5a3a', { name: 'Mother of Jabez', off: [2, 2] }], gad: ['camp', 'nimrod', '6a4a2a', { name: 'Man of Gad', off: [-3, 0], spear: true }], iss: ['camp', 'elder', '8a7a5a', { name: 'Man of Issachar', off: [3, 1] }] },
    beasts: { l: ['lion', 'camp', { off: [-6, -6] }], r: ['deer', 'camp', { off: [7, -5] }] },
    crowds: [['store', 110, 20, 9]],
    start: ['home', 0, -4],
    goals: [{ to: 'hill', off: [0, 4], do: [['do', 'player', 'pray'], ['pillar', 'hill', false]] }, { visit: ['camp'], off: [0, 4], each: [['chime'], ['do', 'gad', 'jump']] }, { get: ['store', 5, 'gold', 7] }],
    cues: { '4:10': [['say', 'player', 'Oh that thou wouldest bless me indeed!']], '12:8': [['say', 'gad', 'Faces like lions!']], '12:32': [['say', 'iss', 'We understand the times']], '16:8-9': [['chime'], ['do', 'all', 'jump']], '29:9': [['do', 'all', 'jump']], '29:11': [['do', 'player', 'pray']] },
  },
  trivia: [
    ['What did Jabez ask God to do?', 'Bless him and enlarge his coast', 'Make him king', 'Give him gold', 'Send him away', '1 Chronicles 4:10'],
    ['Did God grant his request?', 'Yes', 'No', 'Only half', 'It does not say', '1 Chronicles 4:10'],
    ['The men of Gad had faces like...', 'lions', 'eagles', 'oxen', 'lambs', '1 Chronicles 12:8'],
    ['David said all things come from God, and of His own have we...', 'given Him', 'hidden', 'taken', 'sold', '1 Chronicles 29:14'],
  ],
});

chapter('jehoshaphat', {
  title: 'The Singers Who Won the Battle', book: '2 Chronicles', ref: '2 Chronicles 17–20',
  intro: 'Good King Jehoshaphat sent teachers all through Judah. Then a great multitude came against him.',
  look: { theme: 'moriah', player: 'judah', shirt: '2a4a7a', hour: 8, set: { relief: 0.9 } },
  beats: [
    ['17:9'], ['20:2'], ['20:3'], ['20:12', 'King'], ['20:13'], ['20:15', 'Narrator'], ['20:17', 'Narrator'],
    { goal: 'Set the singers in front of the army (0/6).' },
    ['20:21'],
    { goal: 'March toward the watch tower in the wilderness, singing.' },
    ['20:22'], ['20:24'], ['20:25'],
    { goal: 'Gather the riches left behind (0/6).' },
    ['20:26'], ['20:27'], ['20:30'],
  ],
  scene: {
    places: { city: ['town', -20, 34, { label: 'Jerusalem', n: 9 }], tower: ['gate', 12, -40, { label: 'Watch tower' }], field: ['camp', 40, -75, { label: 'The enemy', tents: 9, r: 16 }], singers: ['spot', -10, 6] },
    cast: { jahaziel: ['city', 'elder', 'f2ecdc', { name: 'Jahaziel', off: [5, -10] }], s1: ['singers', 'youth', 'f2ecdc', { name: 'Singers', off: [-2, -2] }], s2: ['singers', 'israelite', 'f2ecdc', { off: [2, -2] }] },
    crowds: [['city', 180, 30, 14]],
    start: ['city', 0, -14],
    goals: [{ ring: ['singers', 6, 6], each: [['chime']] }, { to: 'tower', off: [0, 4], do: [['follow', 's1'], ['follow', 's2']] }, { get: ['field', 6, 'gold', 9] }],
    cues: { '20:12': [['do', 'player', 'pray']], '20:15': [['say', 'jahaziel', 'The battle is not yours, but God’s']], '20:21': [['say', 's1', 'Praise the Lord!'], ['chime']], '20:22': [['firefall', 'field', 2.0], ['thunder']], '20:24': [['hide', 'field']], '20:25': [['show', 'field']], '20:27': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Who did Jehoshaphat send through Judah with the book?', 'Teachers', 'Soldiers only', 'Traders', 'Hunters', '2 Chronicles 17:9'],
    ['The battle is not yours, but...', "God's", "the king's", "the captain's", "the priests'", '2 Chronicles 20:15'],
    ['Who went out before the army?', 'Singers praising the Lord', 'Horsemen', 'Archers', 'Elephants', '2 Chronicles 20:21'],
    ['What was the valley called afterwards?', 'The valley of Berachah', 'The valley of Elah', 'The valley of bones', 'Eshcol', '2 Chronicles 20:26'],
  ],
});

chapter('uzziah', {
  title: 'Two Kings who Learned Humility', book: '2 Chronicles', ref: '2 Chronicles 26, 32–33',
  intro: 'Uzziah loved farming and building. Manasseh did much evil. Both had to learn that God is greater than any king.',
  look: { theme: 'joseph', player: 'judah', shirt: '6a2a5a', hour: 10 },
  beats: [
    ['26:3'], ['26:5'], ['26:10'],
    { goal: 'Dig wells and tend the vines, for Uzziah loved husbandry (0/4).' },
    ['26:15'], ['26:16'], ['26:19'], ['32:30'],
    { goal: 'Follow Hezekiah’s water down to the city.' },
    ['33:1'], ['33:11'], ['33:12-13'], ['33:15'],
    { goal: 'Take the strange idols out of the house of the Lord.' },
    ['33:16'],
  ],
  scene: {
    places: { city: ['town', -25, 30, { label: 'Jerusalem', n: 10 }], vines: ['vineyard', 30, 20, { label: "The king's vineyards" }], well: ['well', 40, -8], pool: ['well', -40, -12, { label: "Hezekiah's pool" }], temple: ['temple', 4, -44, { label: 'House of the Lord', gap: 26 }], idol: ['idol', 4, -20] },
    cast: { priest: ['temple', 'elder', 'f2ecdc', { name: 'Azariah the priest', off: [-4, 10] }] },
    start: ['city', 6, -6],
    goals: [{ get: ['well', 4, 'jar', 9] }, { to: 'pool', off: [0, 4], do: [['chime']] }, { to: 'idol', off: [0, 4], do: [['fall', 'idol']] }],
    cues: { '26:5': [['chime']], '26:16': [['say', 'player', 'I will burn the incense myself!']], '26:19': [['say', 'priest', 'It is not for thee, Uzziah'], ['thunder']], '33:11': [['weather', 'cloudy']], '33:12-13': [['do', 'player', 'pray'], ['weather', 'clear']], '33:16': [['fire', 'temple', 1.0], ['do', 'priest', 'jump']] },
  },
  trivia: [
    ['As long as Uzziah sought the Lord, God...', 'made him to prosper', 'sent him away', 'gave him no rain', 'made him poor', '2 Chronicles 26:5'],
    ['What did Uzziah love?', 'Husbandry: farming and vines', 'Sailing', 'Sleeping', 'Hunting lions', '2 Chronicles 26:10'],
    ['What made his heart lifted up?', 'He was strong', 'He was hungry', 'He was sick', 'He was young', '2 Chronicles 26:16'],
    ['What did Manasseh do when he was in affliction?', 'He humbled himself and prayed', 'He fought', 'He hid', 'He did nothing', '2 Chronicles 33:12'],
  ],
});

chapter('rebuild', {
  title: 'Home Again: the Temple Rebuilt', book: 'Ezra', ref: 'Ezra 1–6',
  intro: 'Seventy years passed in Babylon. Then God stirred up the spirit of Cyrus, king of Persia.',
  look: { theme: 'joseph', player: 'youth', shirt: '6a5a40', hour: 8 },
  beats: [
    ['1:1-2', 'Narrator'], ['1:3', 'King'], ['1:7'],
    { goal: 'Collect the holy vessels to carry home (0/6).' },
    ['1:11'],
    { goal: 'Journey home to Jerusalem.' },
    ['3:2'], ['3:10-11'], ['3:12-13'], ['4:4'], ['5:1-2'],
    { goal: 'Bring stones so the builders can finish the house (0/6).' },
    { goal: 'Set the last stones of the house!' }, ['6:15'], ['6:16'],
  ],
  scene: {
    places: { babylon: ['palace', -55, 35, { label: 'Babylon' }], temple: ['temple', 20, -38, { label: 'House of the Lord', gap: 32, hidden: true }], altar: ['altar', 20, -18, { size: 1.5 }], quarry: ['rock', 55, -5, { label: 'Stones' }], ruins: ['stones', -5, -30, { n: 9 }] },
    cast: { cyrus: ['babylon', 'nimrod', '6a2a6a', { name: 'King Cyrus', crown: true, off: [0, 14] }], jeshua: ['altar', 'elder', 'f2ecdc', { name: 'Jeshua', off: [-3, 3] }], zerub: ['altar', 'judah', '2a5a7a', { name: 'Zerubbabel', off: [3, 3] }], haggai: ['altar', 'builder', '8a7a5a', { name: 'Haggai', off: [8, 6], hidden: true }] },
    crowds: [['altar', 220, 30, 10]],
    start: ['babylon', 0, 22],
    goals: [{ get: ['babylon', 6, 'gold', 17] }, { to: 'altar', off: [0, 6] }, { get: ['quarry', 6, 'brick', 6] }, { act: ['build', 'altar', 4], do: [['show', 'temple'], ['hide', 'ruins'], ['chime']] }],
    cues: { '1:3': [['say', 'cyrus', 'Go up to Jerusalem and build!']], '3:2': [['fire', 'altar', 1.0]], '3:10-11': [['say', 'jeshua', 'For he is good!'], ['do', 'all', 'jump']], '3:12-13': [['say', 'zerub', 'Shouting and weeping together']], '4:4': [['weather', 'cloudy']], '5:1-2': [['show', 'haggai'], ['say', 'haggai', 'Rise up and build!'], ['weather', 'clear']], '6:16': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Which king let the people go home to build?', 'Cyrus king of Persia', 'Nebuchadnezzar', 'Pharaoh', 'Ahab', 'Ezra 1:1-3'],
    ['What did they build first, before the foundation?', 'The altar', 'The throne', 'The walls', 'A palace', 'Ezra 3:2-6'],
    ['What did the old men do when the foundation was laid?', 'Wept with a loud voice', 'Slept', 'Went away', 'Laughed at it', 'Ezra 3:12'],
    ['Which prophets encouraged the builders?', 'Haggai and Zechariah', 'Elijah and Elisha', 'Nathan and Gad', 'Isaiah and Jonah', 'Ezra 5:1'],
  ],
});

chapter('ezra', {
  title: "Ezra's Journey", book: 'Ezra', ref: 'Ezra 7–8', year: 3546,
  intro: 'Ezra was a ready scribe. He set his heart to study God’s law, to do it, and to teach it.',
  look: { theme: 'hagar', player: 'elder', shirt: 'd9d0b8', hour: 7 },
  beats: [
    ['7:6'], ['7:10'], ['8:21', 'Ezra'], ['8:22', 'Ezra'],
    { goal: 'Proclaim a fast and pray by the river Ahava.' },
    ['8:23'],
    { goal: 'Count the silver, the gold and the vessels (0/6).' },
    ['8:28-29', 'Ezra'], ['8:31'],
    { goal: 'Lead the people safely to Jerusalem.' },
    ['8:32'], ['8:33'],
  ],
  scene: {
    places: { camp: ['camp', -35, 30, { label: 'River Ahava' }], pray: ['altar', -20, -4], load: ['market', 4, 30], city: ['town', 45, -55, { label: 'Jerusalem', gap: 34 }] },
    cast: { levite: ['camp', 'israelite', 'f2ecdc', { name: 'Levite', off: [3, 2], follow: true }] },
    beasts: { d1: ['donkey', 'camp', { off: [6, 4] }], d2: ['donkey', 'camp', { off: [8, 0] }] },
    crowds: [['camp', 170, 28, 10]],
    start: ['camp', 0, -6],
    goals: [{ to: 'pray', off: [0, 3], do: [['do', 'player', 'pray']] }, { get: ['load', 6, 'gold', 7] }, { to: 'city', off: [0, 20], do: [['follow', 'd1'], ['follow', 'd2']] }],
    cues: { '8:23': [['chime']], '8:31': [['hour', 9], ['say', 'levite', 'The hand of our God is upon us']], '8:33': [['chime'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['What had Ezra set his heart to do?', 'Seek, do and teach the law of the Lord', 'Become rich', 'Be a king', 'Build ships', 'Ezra 7:10'],
    ['Why was Ezra ashamed to ask for soldiers?', 'He had said God’s hand was upon those who seek Him', 'They cost too much', 'There were none', 'He was shy', 'Ezra 8:22'],
    ['What did they do before setting out?', 'Fasted and prayed', 'Feasted', 'Slept a week', 'Sold their goods', 'Ezra 8:23'],
    ['Did God protect them on the way?', 'Yes, He delivered them from the enemy', 'No', 'Only at night', 'It does not say', 'Ezra 8:31'],
  ],
});

chapter('walls', {
  title: 'Nehemiah Builds the Wall', book: 'Nehemiah', ref: 'Nehemiah 1–6',
  intro: 'Nehemiah served wine to the king of Persia. Then he heard that the walls of Jerusalem were still broken down.',
  look: { theme: 'sodom', player: 'judah', shirt: '7a4a2a', hour: 9 },
  beats: [
    ['1:3'], ['1:4', 'Nehemiah'], ['2:2', 'King'], ['2:4-5'], ['2:8'],
    { goal: 'Ride out by night and view the broken walls (0/4).' },
    ['2:13', 'Nehemiah'], ['2:17', 'Nehemiah'], ['2:18'], ['3:1'], ['4:1'], ['4:3'],
    { goal: 'Gather stones and build every part of the wall (0/8).' },
    ['4:6'], ['4:9'], ['4:17'], ['6:3', 'Nehemiah'], ['6:9', 'Nehemiah'],
    { goal: 'Set up the doors of the gate.' },
    { goal: 'Nail the gate doors fast!' }, ['6:15-16'],
  ],
  scene: {
    places: { court: ['hall', -60, 35, { label: 'Shushan' }], wall: ['wall', 5, -35, { label: 'Jerusalem', r: 18, gap: 40, hidden: true }], rubble: ['spot', 5, -35], gatework: ['spot', 5, -13], foe: ['camp', 55, 10, { label: 'Sanballat', tents: 3 }] },
    cast: { king: ['court', 'nimrod', '6a2a6a', { name: 'King Artaxerxes', crown: true, off: [0, -2] }], sanballat: ['foe', 'cain', '6a2a2a', { name: 'Sanballat', off: [-4, 3] }], tobiah: ['foe', 'builder', '6a4a2a', { name: 'Tobiah', off: [-6, -1] }], builder1: ['rubble', 'builder', '8a7a5a', { name: 'Builders', off: [-6, 20], spear: true }] },
    beasts: { fox: ['fox', 'rubble', { off: [12, 22] }] },
    crowds: [['rubble', 130, 30, 22]],
    start: ['court', 0, 9],
    goals: [{ ring: ['rubble', 4, 22] }, { ring: ['rubble', 8, 20], each: [['chime']] }, { to: 'rubble', off: [0, 19], do: [['show', 'wall'], ['thunder']] }, { act: ['hammer', 'gatework'] }],
    cues: { '2:2': [['say', 'king', 'Why is thy countenance sad?']], '2:4-5': [['do', 'player', 'pray']], '2:13': [['hour', 7]], '2:18': [['say', 'builder1', 'Let us rise up and build!']], '4:3': [['say', 'tobiah', 'A fox could break their wall!'], ['say', 'fox', '?']], '4:9': [['do', 'all', 'pray']], '6:3': [['say', 'player', 'I am doing a great work!']], '6:15-16': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['What was Nehemiah’s work at the palace?', "The king's cupbearer", 'A soldier', 'A shepherd', 'A baker', 'Nehemiah 1:11 - 2:1'],
    ['What did Tobiah say could break the wall?', 'A fox', 'A child', 'The wind', 'A sheep', 'Nehemiah 4:3'],
    ['How did the builders work and watch?', 'One hand wrought, the other held a weapon', 'They worked at night only', 'They hired others', 'They slept in turns all day', 'Nehemiah 4:17'],
    ['How many days did it take to finish the wall?', 'Fifty and two', 'Seven', 'Forty', 'Three hundred', 'Nehemiah 6:15'],
  ],
});

chapter('joy', {
  title: 'The Joy of the Lord', book: 'Nehemiah', ref: 'Nehemiah 8, 12', year: 3561,
  intro: 'When the wall was finished, all the people gathered as one man before the water gate.',
  look: { theme: 'joseph', player: 'youth', shirt: '3a6a5a', hour: 7 },
  beats: [
    ['8:1'], ['8:3'], ['8:5-6'], ['8:8'], ['8:9'], ['8:10'],
    { goal: 'Send portions to those who have nothing prepared (0/5).' },
    ['8:14-15'],
    { goal: 'Gather olive, pine, myrtle and palm branches (0/6).' },
    ['8:16'], ['8:17'], ['12:43'],
  ],
  scene: {
    places: { gate: ['gate', 0, -30, { label: 'Water gate', gap: 22 }], town: ['town', 0, 36, { label: 'Jerusalem', n: 12 }], wood: ['tree', 44, -4, { label: 'The mount', col: '6a7a4a', size: 1.4 }], booth: ['tent', -34, 6, { col: '4d7a2a', label: 'Booths' }] },
    cast: { ezra: ['gate', 'elder', 'f2ecdc', { name: 'Ezra', off: [0, 5] }], neh: ['gate', 'judah', '7a4a2a', { name: 'Nehemiah', off: [4, 6] }] },
    crowds: [['gate', 260, 34, 9]],
    start: ['town', 0, -8],
    goals: [{ get: ['town', 5, 'bread', 15] }, { get: ['wood', 6, 'wood', 8] }],
    cues: { '8:5-6': [['say', 'ezra', 'Blessed be the Lord'], ['bow', 'ezra', ['ezra', 'player']]], '8:10': [['stand'], ['say', 'neh', 'The joy of the Lord is your strength'], ['do', 'all', 'jump']], '8:16': [['chime']], '12:43': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Who read the book of the law to the people?', 'Ezra', 'Moses', 'Joshua', 'Haman', 'Nehemiah 8:1-3'],
    ['What is your strength?', 'The joy of the Lord', 'A strong wall', 'Much gold', 'A great army', 'Nehemiah 8:10'],
    ['What did they make from the branches?', 'Booths', 'Boats', 'Baskets', 'Bows', 'Nehemiah 8:15-16'],
    ['How far off was the joy of Jerusalem heard?', 'Even afar off', 'Only in one street', 'Not at all', 'Only in the temple', 'Nehemiah 12:43'],
  ],
});

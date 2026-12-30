// Esther and Job. (The violence at the end of Esther and Job's losses are told gently: the harshest verses are left out.)
import { chapter } from './lib.mjs';

chapter('esther', {
  title: 'Esther Becomes Queen', book: 'Esther', ref: 'Esther 1–4',
  intro: 'King Ahasuerus ruled from India to Ethiopia. In his city lived Mordecai, who had brought up his cousin Esther.',
  look: { theme: 'rebekah', player: 'kate', shirt: '8a2a6a', woman: true, hour: 10 },
  beats: [
    ['1:3'], ['1:12'], ['2:7'], ['2:15'],
    { goal: 'Walk into the king’s house.' },
    ['2:17'], ['2:21-22'],
    { goal: 'Carry Mordecai’s warning to the king.' },
    ['3:1-2'], ['3:5-6'], ['3:8', 'Narrator'], ['4:1'],
    { goal: 'Go to the palace gate and hear what Mordecai says.' },
    ['4:11', 'Esther'], ['4:13-14', 'Narrator'], ['4:16', 'Esther'],
    { goal: 'Gather your maidens to fast and pray (0/4).' },
    ['4:17'],
  ],
  scene: {
    places: { home: ['village', -40, 34, { label: 'Shushan', n: 8 }], palace: ['palace', 10, -48, { label: "The king's house", gap: 30 }], throne: ['hall', 10, -22, { gap: 12 }], gate: ['gate', -18, -8, { label: "The king's gate" }], house: ['tent', 36, 14, { label: "The queen's house", col: '8a3a6a' }] },
    cast: { mordecai: ['gate', 'elder', '3a5a6a', { name: 'Mordecai', off: [2, 3] }], king: ['throne', 'judah', '6a2a7a', { name: 'King Ahasuerus', crown: true, off: [0, -2] }], haman: ['throne', 'cain', '7a2a2a', { name: 'Haman', off: [6, 2] }], maid: ['house', 'eve', '5a7a9a', { name: 'Maidens', off: [2, 3] }] },
    crowds: [['home', 80, 20, 8]],
    start: ['home', 6, -6],
    goals: [{ to: 'throne', off: [0, 4] }, { who: 'king', off: [0, 3] }, { who: 'mordecai', off: [0, 2] }, { get: ['house', 4, 'lamp', 6], do: [['do', 'player', 'pray']] }],
    cues: { '2:7': [['say', 'mordecai', 'My own daughter']], '2:17': [['say', 'king', 'Thou shalt be queen'], ['chime']], '3:1-2': [['say', 'haman', 'Bow down to me!']], '3:5-6': [['do', 'haman', 'angry']], '4:1': [['weather', 'cloudy'], ['do', 'mordecai', 'pray']], '4:13-14': [['say', 'mordecai', 'For such a time as this!']], '4:16': [['say', 'player', 'I will go in unto the king']] },
  },
  trivia: [
    ['Who brought up Esther?', 'Mordecai', 'Haman', 'Ezra', 'Nehemiah', 'Esther 2:7'],
    ['Who would not bow to Haman?', 'Mordecai', 'The king', 'Esther', 'The guards', 'Esther 3:2'],
    ['Who knoweth whether thou art come to the kingdom...', 'for such a time as this?', 'to be rich?', 'to rest?', 'for a season of joy?', 'Esther 4:14'],
    ['What did Esther ask the Jews to do for her?', 'Fast three days', 'Sing', 'Build a house', 'Fight', 'Esther 4:16'],
  ],
});

chapter('purim', {
  title: 'For Such a Time as This', book: 'Esther', ref: 'Esther 5–10',
  intro: 'On the third day Esther put on her royal apparel, and stood in the inner court. Would the king welcome her?',
  look: { theme: 'rebekah', player: 'kate', shirt: 'b8721e', woman: true, hour: 11 },
  beats: [
    { goal: 'Put on your royal robes and stand in the inner court.' },
    ['5:2'], ['5:3', 'King'], ['5:4', 'Esther'],
    { goal: 'Prepare the banquet for the king and Haman (0/6).' },
    ['5:9'], ['6:1'], ['6:2-3'], ['6:6'], ['6:8', 'Narrator'], ['6:10', 'King'],
    { goal: 'Lead Mordecai on the king’s horse through the city.' },
    ['6:11'], ['7:3', 'Esther'], ['7:5-6'], ['8:2'], ['8:16-17'],
    { goal: 'Send gifts to friends and to the poor (0/6).' },
    ['9:22'], ['10:3'],
  ],
  scene: {
    places: { palace: ['palace', 10, -52, { label: "The king's house", gap: 30 }], throne: ['hall', 10, -26, { label: 'Inner court', gap: 12 }], table: ['feast', 32, -6, { label: 'Banquet' }], town: ['town', -34, 24, { label: 'Shushan', n: 14 }], square: ['market', -34, 24], gifts: ['market', 20, 36, { label: 'Portions' }] },
    cast: { king: ['throne', 'judah', '6a2a7a', { name: 'King Ahasuerus', crown: true, off: [0, -2] }], haman: ['table', 'cain', '7a2a2a', { name: 'Haman', off: [3, 1] }], mordecai: ['throne', 'elder', '3a5a6a', { name: 'Mordecai', off: [-10, 10] }] },
    beasts: { horse: ['horse', 'throne', { off: [-13, 11] }] },
    crowds: [['square', 180, 22, 9]],
    start: ['throne', -12, 22],
    goals: [{ to: 'throne', off: [0, 4] }, { get: ['table', 6, 'fruit', 5] }, { to: 'square', off: [0, 4], do: [['walk', 'mordecai', 'square', 2, 2], ['walk', 'horse', 'square', -1, 2]] }, { get: ['gifts', 6, 'bread', 8] }],
    cues: { '5:2': [['say', 'king', 'I hold out the golden sceptre'], ['chime']], '5:9': [['do', 'haman', 'angry']], '6:1': [['hour', 2], ['say', 'king', 'I cannot sleep...']], '6:2-3': [['hour', 8]], '6:6': [['say', 'haman', 'He must mean me!']], '6:10': [['say', 'haman', '...Mordecai?!']], '6:11': [['say', 'haman', 'Thus shall it be done...'], ['do', 'all', 'jump']], '7:5-6': [['say', 'player', 'This wicked Haman!'], ['walk', 'haman', 'town', -10, 0]], '8:2': [['hide', 'haman'], ['say', 'mordecai', 'The king’s own ring!']], '8:16-17': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['What did the king hold out to Esther?', 'The golden sceptre', 'His crown', 'A sword', 'A scroll', 'Esther 5:2'],
    ['What happened the night the king could not sleep?', 'The records were read to him', 'He went riding', 'He made a feast', 'He sang', 'Esther 6:1'],
    ['Who had to lead Mordecai through the city?', 'Haman', 'The king', 'Esther', 'A servant girl', 'Esther 6:11'],
    ['What did the Jews do in the days of Purim?', 'Feasted and sent gifts', 'Fasted', 'Built walls', 'Stayed silent', 'Esther 9:22'],
  ],
});

const JOB = { theme: 'hagar', player: 'elder', shirt: '8a6a3a' };

chapter('job1', {
  title: 'Job: the Trial', book: 'Job', ref: 'Job 1–2',
  intro: 'There was a man in the land of Uz, whose name was Job. He was perfect and upright, and feared God.',
  look: { ...JOB, hour: 8 },
  beats: [
    ['1:1'], ['1:2'], ['1:3'],
    { goal: 'Look over your sheep, camels, oxen and asses (0/4).' },
    ['1:5'],
    { goal: 'Offer an offering for your children at the altar.' },
    ['1:8', 'God'], ['1:9', 'Narrator'], ['1:12'], ['1:14-15'], ['1:17'],
    { goal: 'Go home and hear the news.' },
    ['1:20'], ['1:21', 'Job'], ['1:22'], ['2:7'], ['2:9', 'Woman'], ['2:10', 'Job'], ['2:11'], ['2:13'],
  ],
  scene: {
    places: { house: ['village', -24, 30, { label: "Job's house", n: 5 }], altar: ['altar', -28, -2], sheep: ['spot', 36, 30, { label: 'Sheep' }], camels: ['spot', 48, -8, { label: 'Camels' }], oxen: ['field', 20, -40, { label: 'Oxen' }], asses: ['spot', -52, -28, { label: 'Asses' }], ash: ['spot', -6, 14] },
    cast: { wife: ['house', 'eve', '6a4a5a', { name: "Job's wife", off: [2, -2] }], eliphaz: ['house', 'judah', '5a5a6a', { name: 'Eliphaz', off: [20, -14], hidden: true }], bildad: ['house', 'builder', '6a5a3a', { name: 'Bildad', off: [23, -12], hidden: true }], zophar: ['house', 'nimrod', '4a5a4a', { name: 'Zophar', off: [21, -9], hidden: true }] },
    beasts: { s1: ['sheep', 'sheep'], s2: ['sheep', 'sheep', { off: [-3, 3] }], c1: ['camel', 'camels'], c2: ['camel', 'camels', { off: [-4, -3] }], o1: ['cow', 'oxen'], d1: ['donkey', 'asses'] },
    start: ['house', 0, -6],
    goals: [{ visit: ['sheep', 'camels', 'oxen', 'asses'], off: [0, 4], each: [['chime']] }, { to: 'altar', off: [0, 3], do: [['fire', 'altar', 0.8, 1.2]] }, { to: 'ash' }],
    cues: { '1:14-15': [['hide', 'o1'], ['hide', 'd1'], ['weather', 'cloudy']], '1:17': [['hide', 'c1'], ['hide', 'c2']], '1:21': [['do', 'player', 'pray']], '2:9': [['say', 'wife', 'Dost thou still hold on?']], '2:11': [['show', 'eliphaz'], ['show', 'bildad'], ['show', 'zophar'], ['walk', 'eliphaz', 'ash', 3, 2], ['walk', 'bildad', 'ash', -3, 2], ['walk', 'zophar', 'ash', 1, 4]], '2:13': [['say', 'eliphaz', '...']] },
  },
  trivia: [
    ['Where did Job live?', 'In the land of Uz', 'In Egypt', 'In Babylon', 'In Jericho', 'Job 1:1'],
    ['The Lord gave, and the Lord hath taken away...', 'blessed be the name of the Lord', 'and I am angry', 'and I will leave', 'so be quiet', 'Job 1:21'],
    ['How many friends came to comfort Job at first?', 'Three', 'One', 'Twelve', 'Seven', 'Job 2:11'],
    ['How long did they sit with him in silence?', 'Seven days and seven nights', 'One hour', 'Forty days', 'Three weeks', 'Job 2:13'],
  ],
});

chapter('job2', {
  title: 'Job and His Friends', book: 'Job', ref: 'Job 3–37',
  intro: 'Then they began to speak. Job asked why; his friends thought they knew. Listen well: not everything they said was right.',
  look: { ...JOB, hour: 17 },
  beats: [
    ['3:1'], ['4:7', 'Eliphaz'], ['6:14', 'Job'], ['8:2', 'Bildad'], ['9:33', 'Job'], ['11:7', 'Zophar'], ['13:15', 'Job'], ['16:2', 'Job'],
    { goal: 'Walk apart from your friends and pray.' },
    ['19:25', 'Job'], ['23:10', 'Job'], ['28:12', 'Job'],
    { goal: 'Search for wisdom as for gold in the earth (0/5).' },
    ['28:28', 'Job'], ['32:4'], ['32:9', 'Elihu'], ['37:14', 'Elihu'],
    { goal: 'Stand still and consider the wondrous works of God.' },
    ['37:21-22', 'Elihu'],
  ],
  scene: {
    places: { ash: ['spot', 0, 6, { label: 'Among the ashes' }], quiet: ['rock', 34, -28, { label: 'A quiet place' }], mine: ['cave', -40, -24, { label: 'Mines of the earth' }], hill: ['spot', 10, -55], house: ['village', -30, 34, { n: 4 }] },
    cast: { eliphaz: ['ash', 'judah', '5a5a6a', { name: 'Eliphaz', off: [3, 1] }], bildad: ['ash', 'builder', '6a5a3a', { name: 'Bildad', off: [-3, 1] }], zophar: ['ash', 'nimrod', '4a5a4a', { name: 'Zophar', off: [1, 4] }], elihu: ['ash', 'youth', '3a6a7a', { name: 'Elihu', off: [-6, 6], hidden: true }] },
    start: ['ash', 0, -2],
    goals: [{ to: 'quiet', off: [0, 5], do: [['do', 'player', 'pray']] }, { get: ['mine', 5, 'gold', 7] }, { to: 'hill' }],
    cues: { '4:7': [['say', 'eliphaz', 'Think, who ever perished being innocent?']], '8:2': [['say', 'bildad', 'How long wilt thou speak?']], '11:7': [['say', 'zophar', 'Canst thou find out God?']], '16:2': [['say', 'player', 'Miserable comforters are ye all!']], '19:25': [['chime'], ['say', 'player', 'I know that my redeemer liveth!']], '32:4': [['show', 'elihu']], '32:9': [['say', 'elihu', 'Great men are not always wise']], '37:14': [['weather', 'storm'], ['thunder']], '37:21-22': [['weather', 'cloudy'], ['hour', 18]] },
  },
  trivia: [
    ['Though he slay me, yet will I...', 'trust in him', 'run from him', 'forget him', 'be silent', 'Job 13:15'],
    ['Finish: I know that my...', 'redeemer liveth', 'house standeth', 'sheep return', 'friends are right', 'Job 19:25'],
    ['What is wisdom?', 'The fear of the Lord', 'Much gold', 'Many words', 'Great age', 'Job 28:28'],
    ['Who was the young man who spoke last?', 'Elihu', 'Elisha', 'Eliphaz', 'Eli', 'Job 32:4-6'],
  ],
});

chapter('job3', {
  title: 'God Answers Out of the Whirlwind', book: 'Job', ref: 'Job 38–42',
  intro: 'At last the Lord himself answered Job, and asked him about the stars, the sea and the wild creatures.',
  look: { ...JOB, theme: 'abram', hour: 22 },
  beats: [
    ['38:1'], ['38:4', 'God'], ['38:7', 'God'], ['38:11', 'God'], ['38:22', 'God'], ['38:31-32', 'God'],
    { goal: 'Gaze at the Pleiades, Orion and Arcturus (0/3).' },
    ['38:41', 'God'], ['39:1', 'God'], ['39:13', 'God'], ['39:19', 'God'], ['39:26-27', 'God'],
    { goal: 'Find the raven, the wild goat, the horse, the eagle and the ostrich (0/5).' },
    ['40:15', 'God'], ['41:1', 'God'], ['40:4', 'Job'], ['42:2', 'Job'], ['42:5', 'Job'], ['42:7'], ['42:10'],
    { goal: 'Pray for your friends.' },
    ['42:12'], ['42:13-14'], ['42:16-17'],
  ],
  scene: {
    places: { ash: ['spot', 0, 6, { label: 'Uz' }], north: ['rock', 0, -48], east: ['rock', 46, -8], west: ['rock', -46, -8], wild: ['tree', 30, 34, { label: 'Wild places', col: '6a7a4a' }], river: ['spot', -30, 34, { label: 'The river' }], home: ['village', -8, 46, { label: 'Home', n: 6, hidden: true }] },
    cast: { eliphaz: ['ash', 'judah', '5a5a6a', { name: 'Eliphaz', off: [7, 4] }], bildad: ['ash', 'builder', '6a5a3a', { name: 'Bildad', off: [-7, 4] }], zophar: ['ash', 'nimrod', '4a5a4a', { name: 'Zophar', off: [2, 9] }], d1: ['ash', 'eve', 'b83a6a', { name: 'Jemima', off: [-4, 14], hidden: true, size: 0.8 }], d2: ['ash', 'eve', '3a8a6a', { name: 'Kezia', off: [0, 15], hidden: true, size: 0.8 }], d3: ['ash', 'eve', '6a5ab8', { name: 'Kerenhappuch', off: [4, 14], hidden: true, size: 0.8 }] },
    beasts: { raven: ['raven', 'wild', { off: [-6, 0] }], goat: ['goat', 'north', { off: [5, 5] }], horse: ['horse', 'east', { off: [-6, 6] }], eagle: ['eagle', 'west', { off: [6, 4] }], ostrich: ['ostrich', 'wild', { off: [8, 4] }], behemoth: ['elephant', 'river', { off: [0, 6], size: 1.6, hidden: true }], s1: ['sheep', 'home', { off: [8, -6], hidden: true }], c1: ['camel', 'home', { off: [-9, -4], hidden: true }] },
    start: ['ash', 0, 0],
    goals: [{ visit: ['north', 'east', 'west'], off: [0, 6], each: [['chime']] }, { visit: ['wild', 'north', 'east', 'west', 'river'], off: [2, 8], each: [['chime']] }, { to: 'ash', do: [['do', 'player', 'pray'], ['do', 'all', 'pray']] }],
    cues: { '38:1': [['weather', 'storm'], ['pillar', 'ash', false], ['quake']], '38:4': [['weather', 'clear']], '38:7': [['chime'], ['angel', 'north', 10]], '38:22': [['snow', 12]], '38:31-32': [['weather', 'clear']], '39:1': [['hour', 7]], '40:15': [['show', 'behemoth'], ['say', 'behemoth', 'Behold now behemoth!']], '41:1': [['say', 'river', 'SPLASH! Leviathan!'], ['quake']], '42:2': [['do', 'player', 'pray']], '42:10': [['chime']], '42:12': [['show', 'home'], ['show', 's1'], ['show', 'c1'], ['pillar', 'home', false]], '42:13-14': [['show', 'd1'], ['show', 'd2'], ['show', 'd3'], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['Out of what did the Lord answer Job?', 'The whirlwind', 'A bush', 'A cloud of locusts', 'A well', 'Job 38:1'],
    ['Which great creature ate grass as an ox?', 'Behemoth', 'Leviathan', 'A lion', 'A raven', 'Job 40:15'],
    ['When did the Lord turn the captivity of Job?', 'When he prayed for his friends', 'When he slept', 'When he fought', 'When he left Uz', 'Job 42:10'],
    ['How much did the Lord give Job?', 'Twice as much as before', 'The same as before', 'Half', 'Nothing', 'Job 42:10'],
  ],
});

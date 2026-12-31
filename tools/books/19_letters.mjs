// The letters: Romans to Jude. A letter has little story of its own, so each chapter acts out its lesson: you carry the
// letter, and do the thing it asks. Every book has at least one chapter.
import { chapter } from './lib.mjs';

const LOOK = { theme: 'rebekah', player: 'youth', shirt: '2a6a7a', hour: 10 };
const writer = (name, place, off, hex = '7a3a2a') => [place, 'judah', hex, { name, off }];
const elder = (name, place, off, hex = '6a5a7a') => [place, 'elder', hex, { name, off }];

chapter('romans', {
  title: 'Nothing Can Part Us', book: 'Romans', ref: 'Romans 1, 5, 8, 12',
  intro: 'Paul wrote a long letter to the believers in Rome, a city he longed to visit.',
  look: { ...LOOK, hour: 9 },
  beats: [
    ['1:7'], ['1:16', 'Paul'],
    { goal: 'Carry the letter to the church in Rome.' },
    ['5:8', 'Paul'], ['8:28', 'Paul'], ['8:31', 'Paul'],
    { goal: 'Visit the homes and share the good news (0/3).' },
    ['8:38-39', 'Paul'], ['12:10', 'Paul'], ['12:21', 'Paul'],
  ],
  scene: {
    places: { inn: ['camp', -32, 28, { label: 'The road', tents: 2 }], rome: ['town', 10, -30, { n: 12, label: 'Rome', gap: 30 }], h1: ['tent', 30, 6, { col: 'b8a078' }], h2: ['tent', -26, -20, { col: 'a87a5a' }], h3: ['tent', 4, 26, { col: '8a9a7a' }] },
    cast: { elder: elder('The church in Rome', 'rome', [0, 12]), child: ['rome', 'isaac', 'b0603a', { name: 'A child', off: [4, 13], size: 0.65 }] },
    start: ['inn', 6, -4],
    goals: [{ to: 'rome', off: [0, 14] }, { visit: ['h1', 'h2', 'h3'], off: [0, 4], each: [['chime']] }],
    cues: { '5:8': [['say', 'elder', 'Read it to us!']], '8:31': [['do', 'all', 'jump']], '8:38-39': [['chime']], '12:10': [['say', 'child', 'Be kind!']] },
  },
  trivia: [
    ['I am not ashamed of the...', 'gospel of Christ', 'city of Rome', 'sea', 'king', 'Romans 1:16'],
    ['If God be for us, who can be...?', 'against us', 'with us', 'behind us', 'above us', 'Romans 8:31'],
    ['What can separate us from the love of God?', 'Nothing at all', 'A high wall', 'The deep sea', 'A long journey', 'Romans 8:38-39'],
    ['Overcome evil with...', 'good', 'swords', 'shouting', 'gold', 'Romans 12:21'],
  ],
});

chapter('corinth_body', {
  title: 'One Body, Many Parts', book: '1 Corinthians', ref: '1 Corinthians 12–13',
  intro: 'The church at Corinth argued about who was the most important. Paul gave them a picture to think about.',
  look: { ...LOOK, player: 'builder', hour: 11 },
  beats: [
    ['12:12', 'Paul'], ['12:14', 'Paul'], ['12:17', 'Paul'],
    { goal: 'Every part helps: visit each helper (0/4).' },
    ['12:21', 'Paul'], ['12:26', 'Paul'], ['12:27', 'Paul'],
    { goal: 'Build the table together.' },
    ['13:1', 'Paul'], ['13:4', 'Paul'], ['13:7', 'Paul'], ['13:13', 'Paul'],
  ],
  scene: {
    places: { town: ['village', -28, 26, { n: 8, label: 'Corinth' }], baker: ['tent', 22, 12, { col: 'c4a878' }], carpenter: ['tent', 26, -20, { col: 'a87a5a' }], weaver: ['tent', -22, -22, { col: '8a6a9a' }], well: ['well', 4, -30], feast: ['feast', -2, -4, { label: 'The shared table' }] },
    cast: { baker: ['baker', 'eve', '8a6a3a', { name: 'The baker', off: [0, 3] }], carpenter: ['carpenter', 'builder', '6a5a40', { name: 'The carpenter', off: [0, 3] }], weaver: ['weaver', 'eve', '6a3a7a', { name: 'The weaver', off: [0, 3] }], drawer: ['well', 'youth', '3a6a8a', { name: 'The water carrier', off: [0, 3] }] },
    start: ['town', 14, -10],
    goals: [{ visit: ['baker', 'carpenter', 'weaver', 'well'], off: [0, 5], each: [['chime']] }, { act: ['hammer', 'feast'], do: [['chime']] }],
    cues: { '12:21': [['say', 'baker', 'We need you!']], '12:26': [['do', 'all', 'jump']], '13:4': [['say', 'weaver', 'Be patient and kind']], '13:13': [['chime']] },
  },
  trivia: [
    ['The body is one, and hath many...', 'members', 'houses', 'names', 'colours', '1 Corinthians 12:12'],
    ['Can the eye say to the hand, I have no need of thee?', 'No', 'Yes', 'Only at night', 'Only in winter', '1 Corinthians 12:21'],
    ['Charity suffereth long, and is...', 'kind', 'loud', 'proud', 'quick', '1 Corinthians 13:4'],
    ['Faith, hope, charity: which is the greatest?', 'Charity', 'Faith', 'Hope', 'None', '1 Corinthians 13:13'],
  ],
});

chapter('corinth_giver', {
  title: 'A Cheerful Giver', book: '2 Corinthians', ref: '2 Corinthians 4–12',
  intro: 'Paul asked the churches to help hungry believers far away.',
  look: { ...LOOK, player: 'cain', hour: 14 },
  beats: [
    ['4:6', 'Paul'], ['4:7', 'Paul'], ['8:9', 'Paul'],
    { goal: 'Gather a gift for the poor (0/6).' },
    ['9:6', 'Paul'], ['9:7', 'Paul'], ['9:8', 'Paul'],
    { goal: 'Carry the gift to those in need.' },
    ['12:9', 'Jesus'], ['13:11', 'Paul'],
  ],
  scene: {
    places: { town: ['village', -28, 24, { n: 8, label: 'Macedonia' }], store: ['market', 22, 12, { label: 'The market' }], poor: ['village', 22, -30, { n: 6, label: 'The poor saints' }] },
    cast: { mother: ['poor', 'eve', '6a5a4a', { name: 'A mother', off: [-2, 8] }], little: ['poor', 'isaac', '8a7a5a', { name: 'Her child', off: [1, 9], size: 0.65 }] },
    start: ['town', 12, -8],
    goals: [{ get: ['store', 6, 'bread', 8], each: [['chime']] }, { who: 'mother', off: [0, 2], do: [['put', 'grain', 'mother', 4], ['do', 'little', 'jump']] }],
    cues: { '4:6': [['hour', 15], ['chime']], '9:7': [['do', 'player', 'jump']], '9:8': [['say', 'mother', 'God bless you!']], '13:11': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['God loveth a cheerful...', 'giver', 'singer', 'runner', 'sleeper', '2 Corinthians 9:7'],
    ['We have this treasure in...', 'earthen vessels', 'golden boxes', 'deep caves', 'a great ship', '2 Corinthians 4:7'],
    ['He which soweth bountifully shall reap also...', 'bountifully', 'nothing', 'sparingly', 'stones', '2 Corinthians 9:6'],
    ['My grace is sufficient for...', 'thee', 'them', 'kings', 'soldiers', '2 Corinthians 12:9'],
  ],
});

chapter('galatians', {
  title: 'The Fruit of the Spirit', book: 'Galatians', ref: 'Galatians 3–6',
  intro: 'Paul told the churches of Galatia what kind of fruit God’s Spirit grows in a person.',
  look: { ...LOOK, theme: 'eden', player: 'youth', hour: 8 },
  beats: [
    ['3:26', 'Paul'], ['3:28', 'Paul'], ['5:13', 'Paul'],
    { goal: 'Pick the fruit of the Spirit (0/9).' },
    ['5:22-23', 'Paul'], ['5:25', 'Paul'],
    { goal: 'Carry a friend’s heavy load.' },
    ['6:2', 'Paul'], ['6:7', 'Paul'], ['6:9', 'Paul'], ['6:10', 'Paul'],
  ],
  scene: {
    places: { home: ['village', -30, 24, { n: 6 }], orchard: ['vineyard', 14, -16, { label: 'The orchard' }], tree: ['tree', 22, -22, { size: 1.8 }], far: ['spot', -20, -28] },
    cast: { friend: ['far', 'builder', '8a5a3a', { name: 'A tired friend', off: [0, 0] }], little: ['home', 'isaac', 'b0603a', { name: 'A child', off: [12, -6], size: 0.65 }] },
    start: ['home', 12, -10],
    goals: [{ get: ['orchard', 9, 'fruit', 10], each: [['chime']] }, { who: 'friend', off: [0, 2], do: [['follow', 'friend']] }],
    cues: { '3:28': [['do', 'all', 'jump']], '5:22-23': [['say', 'little', 'Love, joy, peace!']], '6:2': [['say', 'friend', 'Thank you!']], '6:9': [['chime']] },
  },
  trivia: [
    ['The fruit of the Spirit is love, joy, ...', 'peace', 'gold', 'speed', 'pride', 'Galatians 5:22'],
    ['Bear ye one another\'s...', 'burdens', 'coats', 'names', 'houses', 'Galatians 6:2'],
    ['Whatsoever a man soweth, that shall he also...', 'reap', 'lose', 'sell', 'forget', 'Galatians 6:7'],
    ['Let us not be weary in...', 'well doing', 'sleeping', 'sailing', 'eating', 'Galatians 6:9'],
  ],
});

chapter('ephesians', {
  title: 'The Armour of God', book: 'Ephesians', ref: 'Ephesians 2, 4, 6',
  intro: 'Paul was chained to a Roman soldier. Looking at the armour, he had an idea.',
  look: { ...LOOK, player: 'youth', hour: 9 },
  beats: [
    ['2:8', 'Paul'], ['4:32', 'Paul'], ['6:1', 'Paul'],
    { goal: 'Forgive and hug your friend.' },
    ['6:10-11', 'Paul'], ['6:13', 'Paul'],
    { goal: 'Put on the whole armour of God (0/6).' },
    ['6:14', 'Paul'], ['6:15', 'Paul'], ['6:16', 'Paul'], ['6:17', 'Paul'], ['6:18', 'Paul'],
  ],
  scene: {
    places: { town: ['village', -28, 26, { n: 7, label: 'Ephesus' }], house: ['tent', 20, 14, { col: 'b8a078' }], armoury: ['camp', 4, -26, { label: 'The soldiers’ camp', tents: 5 }] },
    cast: { friend: ['house', 'isaac', 'b0603a', { name: 'Your friend', off: [0, 3], size: 0.85 }], soldier: ['armoury', 'nimrod', '8a2a1a', { name: 'A soldier', spear: true, off: [0, 6] }] },
    start: ['town', 14, -8],
    goals: [{ who: 'friend', off: [0, 1.5], do: [['do', 'friend', 'jump'], ['chime']] }, { get: ['armoury', 6, 'gold', 9], each: [['chime']] }],
    cues: { '4:32': [['say', 'friend', 'I am sorry']], '6:10-11': [['say', 'soldier', 'Stand firm!']], '6:16': [['firefall', 'armoury', 2.0]], '6:17': [['chime']], '6:18': [['do', 'player', 'pray']] },
  },
  trivia: [
    ['Be ye kind one to another, ...', 'tenderhearted', 'very loud', 'half asleep', 'proud', 'Ephesians 4:32'],
    ['Put on the whole... of God', 'armour', 'crown', 'house', 'garden', 'Ephesians 6:11'],
    ['What can quench the fiery darts?', 'The shield of faith', 'A bucket', 'A high wall', 'A horse', 'Ephesians 6:16'],
    ['What is the sword of the Spirit?', 'The word of God', 'An iron blade', 'A long spear', 'A sharp stone', 'Ephesians 6:17'],
  ],
});

chapter('philippians', {
  title: 'Rejoice Always', book: 'Philippians', ref: 'Philippians 2–4',
  intro: 'Paul wrote from prison, and yet his letter is full of joy.',
  look: { ...LOOK, player: 'judah', shirt: '7a3a2a', hour: 12 },
  beats: [
    ['2:3', 'Paul'], ['2:14-15', 'Paul'], ['3:14', 'Paul'],
    { goal: 'Sing for joy, even in the prison!' },
    ['4:4', 'Paul'], ['4:6', 'Paul'], ['4:7', 'Paul'], ['4:8', 'Paul'],
    { goal: 'Run toward the prize.' },
    ['4:11', 'Paul'], ['4:13', 'Paul'], ['4:19', 'Paul'],
  ],
  scene: {
    places: { prison: ['prison', 0, -12, { label: 'Paul’s room' }], path: ['spot', -10, 18], prize: ['star', 24, -34] },
    cast: { guard: ['prison', 'nimrod', '8a2a1a', { name: 'The guard', spear: true, off: [3.5, 3] }], timothy: ['path', 'youth', '3a6a5a', { name: 'Timothy', off: [3, 0] }] },
    start: ['path', 0, 0],
    goals: [{ act: ['raise', 'prison'], do: [['chime']] }, { to: 'prize', off: [0, 2], do: [['chime']] }],
    cues: { '2:14-15': [['hour', 20]], '4:4': [['do', 'all', 'jump'], ['say', 'guard', 'He is still singing?']], '4:7': [['hour', 7]], '4:13': [['say', 'timothy', 'You can do it!']] },
  },
  trivia: [
    ['Rejoice in the Lord...', 'alway', 'never', 'on Sundays only', 'when it rains', 'Philippians 4:4'],
    ['I press toward the mark for the...', 'prize', 'house', 'river', 'mountain', 'Philippians 3:14'],
    ['I can do all things through Christ which...', 'strengtheneth me', 'follows me', 'sees me', 'pays me', 'Philippians 4:13'],
    ['Where was Paul when he wrote this?', 'In bonds, a prisoner', 'On a ship', 'In a palace', 'On a mountain', 'Philippians 1:13'],
  ],
});

chapter('colossians', {
  title: 'Do It Heartily', book: 'Colossians', ref: 'Colossians 1–4',
  intro: 'To the believers at Colosse, Paul wrote about Jesus, and about how to work and speak.',
  look: { ...LOOK, player: 'builder', hour: 8 },
  beats: [
    ['1:16', 'Paul'], ['1:17', 'Paul'], ['3:2', 'Paul'],
    { goal: 'Help your family: fetch the water (0/4).' },
    ['3:12', 'Paul'], ['3:13', 'Paul'], ['3:17', 'Paul'],
    { goal: 'Finish building the wall with all your heart.' },
    ['3:20', 'Paul'], ['3:23', 'Paul'], ['4:6', 'Paul'],
  ],
  scene: {
    places: { home: ['village', -28, 24, { n: 6, label: 'Colosse' }], well: ['well', 18, 8], work: ['spot', 8, -20] },
    cast: { mother: ['home', 'eve', '4a6a5a', { name: 'Mother', off: [12, -8] }], father: ['work', 'builder', '6a5a40', { name: 'Father', off: [-4, 2] }] },
    start: ['home', 12, -10],
    goals: [{ get: ['well', 4, 'jar', 7], each: [['chime']] }, { act: ['build', 'work'], do: [['chime']] }],
    cues: { '3:13': [['say', 'mother', 'I forgive you']], '3:17': [['do', 'player', 'pray']], '3:20': [['say', 'father', 'Well done!']], '3:23': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Set your affection on things...', 'above', 'under the sea', 'in the market', 'far behind', 'Colossians 3:2'],
    ['Whatsoever ye do, do it...', 'heartily', 'slowly', 'secretly', 'angrily', 'Colossians 3:23'],
    ['Children, obey your...', 'parents', 'toys', 'dreams', 'animals', 'Colossians 3:20'],
    ['Let your speech be alway with grace, seasoned with...', 'salt', 'honey', 'pepper', 'oil', 'Colossians 4:6'],
  ],
});

chapter('thessalonians_hope', {
  title: 'Comfort One Another', book: '1 Thessalonians', ref: '1 Thessalonians 4–5',
  intro: 'Some friends in Thessalonica were sad. Paul wrote to give them hope.',
  look: { ...LOOK, player: 'youth', hour: 17 },
  beats: [
    ['4:13', 'Paul'], ['4:14', 'Paul'], ['4:16-17', 'Paul'],
    { goal: 'Go and comfort your sad friends (0/3).' },
    ['4:18', 'Paul'], ['5:5', 'Paul'], ['5:11', 'Paul'],
    { goal: 'Light the lamps: we are children of light (0/6).' },
    ['5:15', 'Paul'], ['5:16-18', 'Paul'],
  ],
  scene: {
    places: { town: ['village', -26, 24, { n: 7, label: 'Thessalonica' }], h1: ['tent', 22, 10, { col: 'b8a078' }], h2: ['tent', 14, -28, { col: 'a87a5a' }], h3: ['tent', -26, -16, { col: '8a9a7a' }], square: ['spot', 0, -8] },
    cast: { a: ['h1', 'eve', '5a4a5a', { name: 'A sad friend', off: [0, 3] }], b: ['h2', 'elder', '5a5a5a', { name: 'An old friend', off: [0, 3] }], c: ['h3', 'isaac', '6a5a4a', { name: 'A child', off: [0, 3], size: 0.65 }] },
    start: ['town', 12, -10],
    goals: [{ visit: ['h1', 'h2', 'h3'], off: [0, 4.5], each: [['chime']] }, { get: ['square', 6, 'lamp', 8], each: [['chime']] }],
    cues: { '4:14': [['weather', 'cloudy']], '4:16-17': [['weather', 'clear'], ['angel', 'square', 8], ['thunder']], '5:5': [['hour', 21]], '5:16-18': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Comfort yourselves together, and... one another', 'edify', 'ignore', 'chase', 'race', '1 Thessalonians 5:11'],
    ['Ye are all the children of...', 'light', 'the night', 'the sea', 'the desert', '1 Thessalonians 5:5'],
    ['Pray without...', 'ceasing', 'speaking', 'kneeling', 'friends', '1 Thessalonians 5:17'],
    ['In every thing give...', 'thanks', 'up', 'orders', 'away nothing', '1 Thessalonians 5:18'],
  ],
});

chapter('thessalonians_work', {
  title: 'Be Not Weary', book: '2 Thessalonians', ref: '2 Thessalonians 1–3',
  intro: 'Some had stopped working and only waited. Paul reminded them to keep busy doing good.',
  look: { ...LOOK, player: 'builder', hour: 7 },
  beats: [
    ['1:3', 'Paul'], ['2:15', 'Paul'], ['3:8', 'Paul'],
    { goal: 'Gather the harvest (0/6).' },
    ['3:10', 'Paul'], ['3:12', 'Paul'], ['3:13', 'Paul'],
    { goal: 'Build the storehouse.' },
    ['3:16', 'Paul'],
  ],
  scene: {
    places: { town: ['village', -28, 24, { n: 6 }], field: ['field', 20, 4, { label: 'The fields', n: 24 }], store: ['spot', -6, -26] },
    cast: { idle: ['town', 'youth', '7a6a50', { name: 'A man sitting', off: [14, -6] }], farmer: ['field', 'elder', '6a6a3a', { name: 'The farmer', off: [-6, 4] }] },
    start: ['town', 12, -10],
    goals: [{ get: ['field', 6, 'grain', 9], each: [['chime']] }, { act: ['build', 'store'], do: [['chime']] }],
    cues: { '3:10': [['say', 'farmer', 'Come and help!']], '3:12': [['walk', 'idle', 'field', -2, 2]], '3:13': [['say', 'idle', 'I will work too!']], '3:16': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Be not weary in...', 'well doing', 'sleeping', 'walking', 'counting', '2 Thessalonians 3:13'],
    ['If any would not work, neither should he...', 'eat', 'sing', 'sleep', 'travel', '2 Thessalonians 3:10'],
    ['Stand fast, and hold the... which ye have been taught', 'traditions', 'ropes', 'coins', 'lamps', '2 Thessalonians 2:15'],
    ['Now the Lord of peace himself give you...', 'peace', 'gold', 'land', 'fame', '2 Thessalonians 3:16'],
  ],
});

chapter('timothy_young', {
  title: 'Young Timothy', book: '1 Timothy', ref: '1 Timothy 2–6',
  intro: 'Timothy was young, and led a church. Paul wrote to him like a father to a son.',
  look: { ...LOOK, player: 'youth', shirt: '3a6a5a', hour: 9 },
  beats: [
    ['1:2'], ['2:1', 'Paul'], ['2:5', 'Paul'],
    { goal: 'Kneel and pray for all people.' },
    ['4:12', 'Paul'], ['4:13', 'Paul'],
    { goal: 'Set a good example: help the old and young (0/3).' },
    ['6:6', 'Paul'], ['6:11', 'Paul'], ['6:12', 'Paul'], ['6:18', 'Paul'],
  ],
  scene: {
    places: { town: ['village', -28, 24, { n: 7, label: 'Ephesus' }], house: ['hall', 6, -30, { label: 'The church', gap: 22 }], h1: ['tent', 24, 12, { col: 'b8a078' }], h2: ['well', -20, -18], h3: ['tent', 26, -18, { col: 'a87a5a' }] },
    cast: { gran: ['h1', 'eve', '5a4a5a', { name: 'A widow', off: [0, 3] }], old: ['h2', 'elder', '6a6a6a', { name: 'An old man', off: [2, 2] }], child: ['h3', 'isaac', 'b0603a', { name: 'A child', off: [0, 3], size: 0.65 }] },
    start: ['town', 12, -10],
    goals: [{ to: 'house', off: [0, 10], do: [['do', 'player', 'pray']] }, { visit: ['h1', 'h2', 'h3'], off: [0, 4.5], each: [['chime']] }],
    cues: { '2:1': [['do', 'player', 'pray']], '4:12': [['say', 'old', 'God can use the young!']], '6:12': [['chime']], '6:18': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Let no man despise thy...', 'youth', 'coat', 'house', 'voice', '1 Timothy 4:12'],
    ['There is one God, and one mediator, the man...', 'Christ Jesus', 'Moses', 'Elias', 'Abraham', '1 Timothy 2:5'],
    ['Godliness with contentment is great...', 'gain', 'noise', 'trouble', 'work', '1 Timothy 6:6'],
    ['Fight the good fight of...', 'faith', 'the king', 'the army', 'the market', '1 Timothy 6:12'],
  ],
});

chapter('timothy_race', {
  title: 'I Have Finished My Course', book: '2 Timothy', ref: '2 Timothy 1–4',
  intro: 'Paul was old now, and in prison again. He wrote one last letter to Timothy.',
  look: { ...LOOK, player: 'youth', shirt: '3a6a5a', hour: 18 },
  beats: [
    ['1:5'], ['1:7', 'Paul'], ['2:15', 'Paul'],
    { goal: 'Run your race: reach the finish!' },
    ['3:15', 'Paul'], ['3:16', 'Paul'], ['4:7', 'Paul'], ['4:8', 'Paul'],
    { goal: 'Take Paul his cloak and his books (0/4).' },
    ['4:11', 'Paul'], ['4:13', 'Paul'], ['4:17', 'Paul'], ['4:22', 'Paul'],
  ],
  scene: {
    places: { home: ['village', -30, 26, { n: 6, label: 'Lystra' }], finish: ['star', 22, -30], troas: ['tent', 26, 14, { label: 'The house of Carpus', col: '8a7a5a' }], prison: ['prison', -10, -26, { label: 'Paul’s prison' }] },
    cast: { lois: ['home', 'eve', '5a4a5a', { name: 'Grandmother Lois', off: [12, -8] }], paul: writer('Paul', 'prison', [0, 0]) },
    start: ['home', 14, -10],
    goals: [{ to: 'finish', off: [0, 2], do: [['chime']] }, { get: ['troas', 4, 'scroll', 6], each: [['chime']] }],
    cues: { '1:5': [['say', 'lois', 'I taught you the scriptures']], '1:7': [['say', 'paul', 'Do not be afraid!']], '4:7': [['do', 'paul', 'pray']], '4:17': [['angel', 'prison']], '4:22': [['walk', 'player', 'prison', 0, 3], ['go', 'prison']] },
  },
  trivia: [
    ['God hath not given us the spirit of...', 'fear', 'love', 'power', 'a sound mind', '2 Timothy 1:7'],
    ['What was Timothy\'s grandmother\'s name?', 'Lois', 'Eunice', 'Lydia', 'Sarah', '2 Timothy 1:5'],
    ['I have fought a good fight, I have finished my...', 'course', 'house', 'meal', 'nets', '2 Timothy 4:7'],
    ['All scripture is given by inspiration of...', 'God', 'kings', 'Rome', 'scholars', '2 Timothy 3:16'],
  ],
});

chapter('titus', {
  title: 'A Pattern of Good Works', book: 'Titus', ref: 'Titus 1–3',
  intro: 'Titus was left on the island of Crete to help the new churches there.',
  look: { ...LOOK, theme: 'laban', player: 'cain', hour: 13 },
  beats: [
    ['1:4'], ['1:5', 'Paul'], ['2:7', 'Paul'],
    { goal: 'Visit each town of Crete (0/3).' },
    ['2:11', 'Paul'], ['3:1', 'Paul'], ['3:2', 'Paul'], ['3:5', 'Paul'],
    { goal: 'Do a good work: mend the broken wall.' },
    ['3:14', 'Paul'],
  ],
  scene: {
    places: { port: ['spot', 30, 24, { label: 'The harbour' }], t1: ['village', -28, 20, { n: 5, label: 'Gortyna' }], t2: ['village', 10, -34, { n: 5, label: 'Cnossus' }], t3: ['village', -26, -24, { n: 5, label: 'Lasea' }], wall: ['spot', 16, 2] },
    cast: { elder: elder('An elder', 't1', [0, 6]), neighbour: ['wall', 'builder', '6a5a40', { name: 'A neighbour', off: [-3, 3] }] },
    start: ['port', -6, -4],
    goals: [{ visit: ['t1', 't2', 't3'], off: [0, 6], each: [['chime']] }, { act: ['build', 'wall'], do: [['chime']] }],
    cues: { '1:5': [['say', 'elder', 'Welcome, Titus!']], '2:7': [['chime']], '3:2': [['say', 'neighbour', 'Be gentle']], '3:14': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Where did Paul leave Titus?', 'Crete', 'Rome', 'Athens', 'Cyprus', 'Titus 1:5'],
    ['Shew thyself a pattern of good...', 'works', 'clothes', 'songs', 'bread', 'Titus 2:7'],
    ['Speak evil of...', 'no man', 'enemies only', 'strangers', 'the old', 'Titus 3:2'],
    ['According to what did he save us?', 'His mercy', 'Our riches', 'Our strength', 'Our names', 'Titus 3:5'],
  ],
});

chapter('philemon', {
  title: 'Onesimus Comes Home', book: 'Philemon', ref: 'Philemon',
  intro: 'Onesimus had run away from his master. Then he met Paul, and everything changed.',
  look: { ...LOOK, player: 'youth', shirt: '8a7a5a', hour: 11 },
  beats: [
    ['1:1'], ['1:9'], ['1:10', 'Paul'],
    { goal: 'You are Onesimus. Take the letter home.' },
    ['1:12', 'Paul'], ['1:15', 'Paul'], ['1:16', 'Paul'], ['1:17', 'Paul'],
    { goal: 'Stand before Philemon and give him the letter.' },
    ['1:18', 'Paul'], ['1:21', 'Paul'],
  ],
  scene: {
    places: { rome: ['prison', -28, 22, { label: 'Paul in Rome' }], house: ['hall', 14, -28, { label: 'The house of Philemon', gap: 22 }], road: ['spot', 8, 4, { label: 'The long road' }] },
    cast: { paul: writer('Paul', 'rome', [0, 0]), philemon: ['house', 'elder', '4a5a7a', { name: 'Philemon', off: [0, 10] }] },
    start: ['rome', 3, 6],
    goals: [{ to: 'road', off: [0, 0] }, { who: 'philemon', off: [0, 2] }],
    cues: { '1:10': [['say', 'paul', 'My son Onesimus']], '1:12': [['do', 'player', 'pray']], '1:16': [['say', 'philemon', 'Not a servant, but a brother']], '1:17': [['chime']], '1:21': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Who wrote to Philemon?', 'Paul', 'Peter', 'James', 'Jude', 'Philemon 1:1'],
    ['What was the runaway\'s name?', 'Onesimus', 'Tychicus', 'Demas', 'Luke', 'Philemon 1:10'],
    ['Receive him not as a servant, but as a...', 'brother beloved', 'stranger', 'soldier', 'king', 'Philemon 1:16'],
    ['Paul said: if he oweth thee ought, put that on...', 'mine account', 'his back', 'the king', 'the church door', 'Philemon 1:18'],
  ],
});

chapter('hebrews', {
  title: 'Heroes of Faith', book: 'Hebrews', ref: 'Hebrews 11–13',
  intro: 'This letter remembers people of long ago who trusted God, even when they could not see.',
  look: { ...LOOK, theme: 'moriah', hour: 16 },
  beats: [
    ['11:1'], ['11:6'], ['11:7'],
    { goal: 'Like Noah, nail the timber of the ark.' },
    ['11:8'], ['11:23'], ['11:29'], ['11:30'],
    { goal: 'Like Joshua’s people, shout at the walls!' },
    ['12:1'], ['12:2'], ['13:5'], ['13:8'],
  ],
  scene: {
    places: { camp: ['camp', -30, 28, { label: 'Those who trusted', tents: 4 }], yard: ['spot', 16, 10], city: ['wall', 24, -40, { label: 'Jericho', r: 13, gap: 34 }], goal: ['star', -16, -30] },
    cast: { abraham: elder('Abraham', 'camp', [8, -6], '7a5a38'), moses: elder('Moses', 'camp', [11, -4], '8a3a2a'), noah: elder('Noah', 'yard', [-4, 2], '5a6a4a') },
    start: ['camp', 8, -12],
    goals: [{ act: ['hammer', 'yard'], do: [['chime']] }, { act: ['strike', 'city', 23], do: [['fall', 'city'], ['quake']] }],
    cues: { '11:8': [['walk', 'abraham', 'goal', 0, 0]], '11:23': [['say', 'moses', 'By faith!']], '11:29': [['weather', 'cloudy']], '12:1': [['weather', 'clear'], ['do', 'all', 'jump']], '13:8': [['chime']] },
  },
  trivia: [
    ['Faith is the substance of things...', 'hoped for', 'bought', 'forgotten', 'broken', 'Hebrews 11:1'],
    ['By faith Noah prepared an...', 'ark', 'altar', 'army', 'orchard', 'Hebrews 11:7'],
    ['By faith the walls of Jericho...', 'fell down', 'grew higher', 'were painted', 'stood still', 'Hebrews 11:30'],
    ['Jesus Christ the same yesterday, and to day, and...', 'for ever', 'next week', 'sometimes', 'until night', 'Hebrews 13:8'],
  ],
});

chapter('james', {
  title: 'Be Doers of the Word', book: 'James', ref: 'James 1–5',
  intro: 'James wrote plainly: do not only listen. Do what God says.',
  look: { ...LOOK, player: 'builder', hour: 9 },
  beats: [
    ['1:17'], ['1:19'], ['1:22', 'James'],
    { goal: 'Do it! Give bread to the hungry (0/5).' },
    ['2:15-16', 'James'], ['2:17', 'James'], ['3:4'], ['3:5'],
    { goal: 'Haul the ship round with its little helm.' },
    ['4:8', 'James'], ['5:7', 'James'], ['5:16', 'James'],
  ],
  scene: {
    places: { town: ['village', -28, 24, { n: 7 }], oven: ['market', 20, 14, { label: 'The bakery' }], poor: ['tent', 6, -20, { col: '8a7a5a' }], ship: ['ship', 48, -10] },
    cast: { james: writer('James', 'town', [13, -6], '4a5a3a'), poor: ['poor', 'israelite', '6a5a4a', { name: 'A hungry man', off: [0, 3] }] },
    start: ['town', 14, -10],
    goals: [{ get: ['oven', 5, 'bread', 7], each: [['chime']], do: [['walk', 'james', 'poor', 3, 3]] }, { act: ['haul', 'ship'], do: [['chime']] }],
    cues: { '1:19': [['say', 'james', 'Swift to hear, slow to speak']], '2:15-16': [['say', 'poor', 'I am hungry']], '3:4': [['weather', 'storm']], '5:7': [['weather', 'rain']], '5:16': [['weather', 'clear'], ['do', 'all', 'pray']] },
  },
  trivia: [
    ['Be ye doers of the word, and not... only', 'hearers', 'readers', 'singers', 'writers', 'James 1:22'],
    ['Faith, if it hath not works, is...', 'dead', 'strong', 'loud', 'new', 'James 2:17'],
    ['What small thing turns a great ship?', 'A very small helm', 'A coin', 'A rope ladder', 'A lamp', 'James 3:4'],
    ['Draw nigh to God, and he will draw nigh to...', 'you', 'the sea', 'the city', 'the hills', 'James 4:8'],
  ],
});

chapter('peter_stones', {
  title: 'Living Stones', book: '1 Peter', ref: '1 Peter 1–5',
  intro: 'Peter, once a fisherman, wrote to believers scattered far and wide.',
  look: { ...LOOK, theme: 'joseph', player: 'cain', hour: 8 },
  beats: [
    ['1:1'], ['1:3'], ['2:5', 'Peter'],
    { goal: 'Build a house of living stones.' },
    ['2:9', 'Peter'], ['2:17', 'Peter'], ['3:8', 'Peter'],
    { goal: 'Feed the flock: gather the sheep (0/5).' },
    ['5:2', 'Peter'], ['5:7', 'Peter'], ['5:8', 'Peter'], ['5:10', 'Peter'],
  ],
  scene: {
    places: { camp: ['camp', -30, 28, { label: 'Strangers scattered', tents: 3 }], site: ['spot', 6, -16], meadow: ['fold', 24, 12, { label: 'The flock' }] },
    cast: { peter: ['site', 'cain', '8a5a2a', { name: 'Peter', off: [-5, 3] }], friend: ['camp', 'eve', '4a6a8a', { name: 'A believer', off: [8, -4] }] },
    start: ['camp', 10, -8],
    goals: [{ act: ['build', 'site'], do: [['chime']] }, { get: ['meadow', 5, 'wood', 7], each: [['chime']] }],
    cues: { '2:5': [['say', 'peter', 'You are living stones!']], '2:9': [['do', 'all', 'jump']], '5:7': [['do', 'player', 'pray']], '5:10': [['chime']] },
  },
  trivia: [
    ['Ye also, as lively..., are built up a spiritual house', 'stones', 'trees', 'lamps', 'ships', '1 Peter 2:5'],
    ['Casting all your care upon him, for he careth for...', 'you', 'the rich', 'the strong', 'the old only', '1 Peter 5:7'],
    ['Feed the... of God', 'flock', 'army', 'city', 'fire', '1 Peter 5:2'],
    ['What was Peter before he followed Jesus?', 'A fisherman', 'A king', 'A potter', 'A scribe', 'Matthew 4:18'],
  ],
});

chapter('peter_grow', {
  title: 'Grow in Grace', book: '2 Peter', ref: '2 Peter 1–3',
  intro: 'Peter’s second letter asks us to keep growing, and to remember that God keeps his promises.',
  look: { ...LOOK, theme: 'eden', player: 'cain', hour: 5 },
  beats: [
    ['1:5-7', 'Peter'], ['1:16', 'Peter'], ['1:19', 'Peter'],
    { goal: 'Follow the day star.' },
    ['3:8', 'Peter'], ['3:9', 'Peter'], ['3:13', 'Peter'],
    { goal: 'Plant the seeds so they grow (0/7).' },
    ['3:18', 'Peter'],
  ],
  scene: {
    places: { dark: ['spot', -20, 26], star: ['star', 10, -26], garden: ['field', 20, 6, { label: 'The garden', n: 14 }] },
    cast: { peter: ['dark', 'cain', '8a5a2a', { name: 'Peter', off: [3, -3] }] },
    start: ['dark', 0, 0],
    goals: [{ to: 'star', off: [0, 2], do: [['hour', 8], ['chime']] }, { get: ['garden', 7, 'grain', 8], each: [['chime']] }],
    cues: { '1:5-7': [['say', 'peter', 'Add to your faith!']], '3:13': [['weather', 'clear'], ['chime']], '3:18': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['One day is with the Lord as a... years', 'thousand', 'hundred', 'dozen', 'million', '2 Peter 3:8'],
    ['Grow in grace, and in the... of our Lord', 'knowledge', 'garden', 'house', 'army', '2 Peter 3:18'],
    ['What arises in your hearts?', 'The day star', 'The moon', 'A cloud', 'A fire', '2 Peter 1:19'],
    ['We look for new heavens and a new...', 'earth', 'ship', 'king', 'road', '2 Peter 3:13'],
  ],
});

chapter('john_love', {
  title: 'God Is Love', book: '1 John', ref: '1 John 1–5',
  intro: 'John, who walked with Jesus, was now very old. He still spoke of one thing: love.',
  look: { ...LOOK, player: 'youth', hour: 16 },
  beats: [
    ['1:5'], ['1:7'], ['1:9'],
    { goal: 'Walk in the light.' },
    ['3:1'], ['3:18', 'John'], ['4:7', 'John'], ['4:8'],
    { goal: 'Love in deed: help your neighbours (0/3).' },
    ['4:10'], ['4:19'], ['5:14'],
  ],
  scene: {
    places: { dark: ['spot', -22, 26], light: ['star', 4, -10], h1: ['tent', 24, 8, { col: 'b8a078' }], h2: ['tent', 12, -30, { col: 'a87a5a' }], h3: ['well', -24, -16] },
    cast: { john: ['light', 'elder', 'e8e0cc', { name: 'John', off: [-4, 3] }], a: ['h1', 'eve', '6a5a4a', { name: 'A neighbour', off: [0, 3] }], b: ['h2', 'builder', '4a6a5a', { name: 'A traveller', off: [0, 3] }], c: ['h3', 'isaac', 'b0603a', { name: 'A child', off: [2, 2], size: 0.65 }] },
    start: ['dark', 0, 0],
    goals: [{ to: 'light', off: [0, 3], do: [['chime']] }, { visit: ['h1', 'h2', 'h3'], off: [0, 4.5], each: [['chime']] }],
    cues: { '1:7': [['hour', 17]], '3:18': [['say', 'john', 'Little children, love!']], '4:8': [['chime']], '4:19': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['God is...', 'love', 'far away', 'asleep', 'a king of Rome', '1 John 4:8'],
    ['God is light, and in him is no... at all', 'darkness', 'joy', 'water', 'sound', '1 John 1:5'],
    ['We love him, because he first...', 'loved us', 'asked us', 'paid us', 'saw us run', '1 John 4:19'],
    ['Let us not love in word, but in...', 'deed and in truth', 'songs only', 'secret', 'letters', '1 John 3:18'],
  ],
});

chapter('john_truth', {
  title: 'Walking in Truth', book: '2 John', ref: '2 John & 3 John',
  intro: 'John’s two shortest letters are about walking in the truth, and welcoming travellers.',
  look: { ...LOOK, player: 'youth', hour: 18 },
  beats: [
    ['1:4'], ['1:5'], ['1:6'],
    { goal: 'Walk the path of truth.' },
    ['1:4', 'John', '3 John'], ['1:5', 'John', '3 John'],
    { goal: 'Welcome the travellers with bread (0/4).' },
    ['1:11', 'John', '3 John'], ['1:14', 'John', '3 John'],
  ],
  scene: {
    places: { home: ['village', -28, 24, { n: 6 }], path: ['star', 16, -24], gaius: ['tent', 20, 16, { label: 'The house of Gaius', col: 'b8a078' }] },
    cast: { gaius: ['gaius', 'elder', '5a6a7a', { name: 'Gaius', off: [-3, 3] }], t1: ['gaius', 'builder', '6a5a40', { name: 'A traveller', off: [3, 4] }], t2: ['gaius', 'youth', '7a6a50', { name: 'A traveller', off: [5, 2] }] },
    start: ['home', 12, -10],
    goals: [{ to: 'path', off: [0, 2], do: [['chime']] }, { get: ['gaius', 4, 'bread', 7], each: [['chime']] }],
    cues: { '1:6': [['say', 'player', 'Walk in love']], '1:14': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['What made John glad about the lady\'s children?', 'They walked in truth', 'They were rich', 'They ran fast', 'They built houses', '2 John 1:4'],
    ['This is love, that we walk after his...', 'commandments', 'shadow', 'horses', 'riches', '2 John 1:6'],
    ['To whom did John write his third letter?', 'Gaius', 'Herod', 'Pilate', 'Silas', '3 John 1:1'],
    ['Follow not that which is evil, but that which is...', 'good', 'easy', 'loud', 'new', '3 John 1:11'],
  ],
});

chapter('jude', {
  title: 'Keep Yourselves in God’s Love', book: 'Jude', ref: 'Jude',
  intro: 'Jude’s short letter asks us to stand firm, and to help friends who are wavering.',
  look: { ...LOOK, player: 'builder', hour: 17 },
  beats: [
    ['1:1'], ['1:2'], ['1:3'],
    { goal: 'Stand firm: build your house on the faith.' },
    ['1:20', 'Jude'], ['1:21', 'Jude'], ['1:22', 'Jude'],
    { goal: 'Bring your friend back to safety.' },
    ['1:23', 'Jude'], ['1:24'], ['1:25'],
  ],
  scene: {
    places: { home: ['village', -28, 24, { n: 6 }], site: ['spot', 8, -10], edge: ['rock', 30, -30] },
    cast: { friend: ['edge', 'youth', '7a6a50', { name: 'A friend who wandered', off: [-4, 4] }], jude: writer('Jude', 'site', [-5, 3], '5a5a3a') },
    start: ['home', 12, -10],
    goals: [{ act: ['build', 'site'], do: [['chime']] }, { who: 'friend', off: [0, 2], do: [['follow', 'friend'], ['chime']] }],
    cues: { '1:20': [['say', 'jude', 'Build up your faith!']], '1:22': [['weather', 'storm']], '1:24': [['weather', 'clear']], '1:25': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Keep yourselves in the... of God', 'love', 'shadow', 'house', 'garden', 'Jude 1:21'],
    ['Him that is able to keep you from...', 'falling', 'eating', 'growing', 'singing', 'Jude 1:24'],
    ['Whose brother was Jude?', 'James', 'Paul', 'Luke', 'Timothy', 'Jude 1:1'],
    ['And of some have...', 'compassion', 'anger', 'fear', 'envy', 'Jude 1:22'],
  ],
});

// Revelation: John's vision, told as wonder and hope for children. The frightening pictures are left out, and God on
// the throne is shown only as light and a rainbow, never as a figure.
import { chapter } from './lib.mjs';

const LOOK = { theme: 'moriah', player: 'elder', shirt: 'e8e0cc', hour: 6 };
// Heaven: clear and bright, with no dirt, weeds or night. The gold and the gardens are built by the set pieces.
const HEAVEN = { theme: 'eden', player: 'elder', shirt: 'e8e0cc', hour: 11, set: { heaven: true, relief: 0.02, water: false, grass: 0, trees: 0, flowers: 0, fauna: [], stars: 0, moon: 0, clouds: 0.3, fog: 0.0016,
  top: '4f9ae8', horizon: 'f6dfae', ga: '5f9a48', gb: '7fb85c', dirt: 'c8b478', sun_col: 'fff0cc', sun_e: 0.85, amb_col: 'e8dcc8', amb_e: 0.6 } };

chapter('rev_patmos', {
  title: 'The Seven Candlesticks', book: 'Revelation', ref: 'Revelation 1–3',
  intro: 'John was sent away to a lonely island called Patmos. There he saw something wonderful.',
  look: { ...LOOK, theme: 'laban' },
  beats: [
    ['1:1'], ['1:9'], ['1:10'], ['1:11', 'Jesus'],
    { goal: 'You are John. Turn and see the voice.' },
    ['1:12'], ['1:13'], ['1:17', 'Jesus'], ['1:18', 'Jesus'], ['1:20', 'Jesus'],
    { goal: 'Light the seven candlesticks (0/7).' },
    ['2:4', 'Jesus'], ['2:10', 'Jesus'], ['3:20', 'Jesus'],
    { goal: 'Open the door when you hear the knock.' },
    ['3:21', 'Jesus'], ['3:22', 'Jesus'],
  ],
  scene: {
    places: { shore: ['spot', 26, 22, { label: 'The isle of Patmos' }], stands: ['lampstands', 0, -20], door: ['gate', -24, -6, { label: 'I stand at the door' }] },
    cast: { jesus: ['stands', 'abel', 'fdfaf0', { name: 'Jesus', off: [0, 0], hidden: true }], guest: ['door', 'abel', 'f4efe2', { name: 'Jesus', off: [0, 2.5], hidden: true }] },
    start: ['shore', -4, -2],
    goals: [{ to: 'stands', off: [0, 8], do: [['show', 'jesus'], ['chime']] }, { get: ['stands', 7, 'lamp', 4.5], each: [['chime']] }, { to: 'door', off: [0, -2], do: [['show', 'guest'], ['chime']] }],
    cues: { '1:11': [['thunder']], '1:17': [['lie', 'player'], ['say', 'jesus', 'Fear not!']], '1:18': [['rise', 'player']], '3:20': [['say', 'guest', 'Knock, knock!']] },
  },
  trivia: [
    ['On which island was John?', 'Patmos', 'Melita', 'Crete', 'Cyprus', 'Revelation 1:9'],
    ['How many golden candlesticks did he see?', 'Seven', 'Three', 'Twelve', 'Ten', 'Revelation 1:12'],
    ['Behold, I stand at the door, and...', 'knock', 'sleep', 'count', 'leave', 'Revelation 3:20'],
    ['What did the seven candlesticks stand for?', 'The seven churches', 'Seven days', 'Seven kings', 'Seven hills', 'Revelation 1:20'],
  ],
});

chapter('rev_throne', {
  title: 'A Rainbow Round the Throne', book: 'Revelation', ref: 'Revelation 4',
  intro: 'A door was opened in heaven, and John heard a voice like a trumpet: Come up here.',
  look: { ...HEAVEN },
  beats: [
    ['4:1'], ['4:2'], ['4:3'],
    { goal: 'Come up and look through the open door.' },
    ['4:4'], ['4:5'], ['4:6'], ['4:8'],
    { goal: 'Lay your crown before the throne.' },
    ['4:9'], ['4:10'], ['4:11'],
  ],
  scene: {
    places: { way: ['goldstreet', 0, 8, { long: 52 }], door: ['gate', 0, 30], throne: ['throne', 0, -30, { label: 'The throne', gap: 30 }] },
    cast: { e1: ['throne', 'elder', 'fdfaf0', { name: 'Elder', crown: true, off: [-8, 8] }], e2: ['throne', 'elder', 'fdfaf0', { name: 'Elder', crown: true, off: [8, 8] }], e3: ['throne', 'elder', 'fdfaf0', { name: 'Elder', crown: true, off: [-10, 3] }], e4: ['throne', 'elder', 'fdfaf0', { name: 'Elder', crown: true, off: [10, 3] }] },
    start: ['door', 0, 6],
    goals: [{ to: 'throne', off: [0, 14], do: [['chime']] }, { to: 'throne', off: [0, 8], do: [['put', 'gold', 'throne', 5], ['chime']] }],
    cues: { '4:5': [['thunder'], ['chime']], '4:8': [['angel', 'throne', 6], ['say', 'e1', 'Holy, holy, holy!']], '4:10': [['lie', 'e1'], ['lie', 'e2'], ['lie', 'e3'], ['lie', 'e4']], '4:11': [['chime']] },
  },
  trivia: [
    ['What was round about the throne?', 'A rainbow', 'A wall of iron', 'A river of sand', 'A thick hedge', 'Revelation 4:3'],
    ['How many elders sat round the throne?', 'Four and twenty', 'Seven', 'Twelve', 'One hundred', 'Revelation 4:4'],
    ['Holy, holy, ..., Lord God Almighty', 'holy', 'happy', 'mighty', 'great', 'Revelation 4:8'],
    ['Thou hast created all...', 'things', 'kings', 'walls', 'wars', 'Revelation 4:11'],
  ],
});

chapter('rev_lamb', {
  title: 'Worthy Is the Lamb', book: 'Revelation', ref: 'Revelation 5 & 7',
  intro: 'John saw a book sealed with seven seals, and no one was able to open it.',
  look: { ...HEAVEN },
  beats: [
    ['5:1'], ['5:2', 'Angel'], ['5:4'], ['5:5'],
    { goal: 'Go nearer and see who can open the book.' },
    ['5:6'], ['5:9'], ['5:12'], ['5:13'], ['7:9'], ['7:10'],
    { goal: 'Wave the palm branches with the great crowd!' },
    ['7:16'], ['7:17'],
  ],
  scene: {
    places: { way: ['goldstreet', 0, 8, { long: 52 }], plain: ['spot', 0, 26], throne: ['throne', 0, -30, { label: 'The throne', gap: 30 }] },
    cast: { lamb: ['throne', 'elder', 'e8e0cc', { name: 'An elder', off: [-4, 9] }] },
    beasts: { theLamb: ['lamb', 'throne', { off: [0, 6] }] },
    crowds: [['plain', 420, 34, 8]],
    start: ['plain', 0, 0],
    goals: [{ to: 'throne', off: [0, 12] }, { act: ['raise', 'throne'], do: [['do', 'all', 'jump'], ['chime']] }],
    cues: { '5:2': [['angel', 'throne', 4], ['thunder']], '5:4': [['say', 'player', 'Who can open it?']], '5:5': [['say', 'lamb', 'Weep not!']], '5:6': [['chime']], '5:12': [['say', 'lamb', 'Worthy is the Lamb!']], '7:10': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['How many seals were on the book?', 'Seven', 'Two', 'Ten', 'Forty', 'Revelation 5:1'],
    ['Worthy is the...', 'Lamb', 'lion tamer', 'king of Rome', 'sailor', 'Revelation 5:12'],
    ['What did the great multitude hold in their hands?', 'Palms', 'Swords', 'Fishing nets', 'Lamps', 'Revelation 7:9'],
    ['God shall wipe away all... from their eyes', 'tears', 'dust', 'sleep', 'sand', 'Revelation 7:17'],
  ],
});

chapter('rev_rider', {
  title: 'Faithful and True', book: 'Revelation', ref: 'Revelation 12, 19–20',
  intro: 'John saw that good is stronger than evil. God will win in the end.',
  look: { ...LOOK, hour: 12 },
  beats: [
    ['12:7'], ['12:9'], ['12:10'],
    { goal: 'Sound the trumpet of victory!' },
    ['19:6'], ['19:11'], ['19:12'], ['19:13'], ['19:14'], ['19:16'],
    { goal: 'Follow the rider on the white horse.' },
    ['20:11'], ['20:12'],
  ],
  scene: {
    places: { hill: ['rock', -26, 14], sky: ['star', 6, -34], white: ['spot', 14, -16] },
    cast: { rider: ['white', 'abel', 'fdfaf0', { name: 'Faithful and True', crown: true, off: [0, -3] }], michael: ['hill', 'youth', 'fdfaf0', { name: 'Michael', off: [5, -3] }] },
    beasts: { horse: ['horse', 'white', { off: [0, 0] }] },
    start: ['hill', 8, 4],
    goals: [{ act: ['strike', 'hill', 4], do: [['thunder'], ['chime']] }, { to: 'sky', off: [0, 4], do: [['chime']] }],
    cues: { '12:7': [['angel', 'sky', 10], ['angel', 'hill', 8], ['weather', 'storm']], '12:10': [['weather', 'clear']], '19:6': [['thunder']], '19:11': [['chime'], ['walk', 'rider', 'white', 2, -1], ['walk', 'horse', 'white', 4, -1]], '19:14': [['angel', 'white', 12]] },
  },
  trivia: [
    ['Who fought against the dragon?', 'Michael and his angels', 'The king of Rome', 'Twelve fishermen', 'The sailors', 'Revelation 12:7'],
    ['What colour was the horse of Faithful and True?', 'White', 'Red', 'Black', 'Brown', 'Revelation 19:11'],
    ['What was his name called?', 'The Word of God', 'The Great Captain', 'The Wise Man', 'The Shepherd of Rome', 'Revelation 19:13'],
    ['KING OF KINGS, AND... OF LORDS', 'LORD', 'FRIEND', 'JUDGE', 'PRINCE', 'Revelation 19:16'],
  ],
});

chapter('rev_newearth', {
  title: 'All Things New', book: 'Revelation', ref: 'Revelation 21',
  intro: 'Then John saw a new heaven and a new earth, where nothing sad could ever come again.',
  look: { ...HEAVEN },
  beats: [
    ['21:1'], ['21:2'], ['21:3'], ['21:4'], ['21:5'],
    { goal: 'Walk toward the holy city.' },
    ['21:10'], ['21:11'], ['21:12'], ['21:14'], ['21:18'], ['21:19'],
    { goal: 'Go to the twelve gates of pearl (0/4).' },
    ['21:21'], ['21:23'], ['21:25'],
  ],
  scene: {
    places: { way: ['goldstreet', 0, 6, { long: 44 }], hill: ['spot', 0, 32], city: ['newcity', 0, -36, { label: 'New Jerusalem', gap: 44 }], n: ['spot', 0, -57], e: ['spot', 21, -36], s: ['spot', 0, -16], w: ['spot', -21, -36] },
    cast: { angel: ['hill', 'youth', 'fdfaf0', { name: 'Angel', off: [4, -3] }] },
    start: ['hill', 0, -5],
    goals: [{ to: 's', off: [0, 5], do: [['chime']] }, { visit: ['s', 'e', 'n', 'w'], off: [0, 0], each: [['chime']] }],
    cues: { '21:1': [['chime']], '21:3': [['thunder']], '21:4': [['say', 'angel', 'No more tears!']], '21:10': [['walk', 'angel', 's', 3, 2]], '21:23': [['hour', 12]] },
  },
  trivia: [
    ['John saw a new heaven and a new...', 'earth', 'ship', 'river only', 'king', 'Revelation 21:1'],
    ['God shall wipe away all tears, and there shall be no more...', 'death', 'bread', 'trees', 'songs', 'Revelation 21:4'],
    ['What were the twelve gates made of?', 'Pearls', 'Wood', 'Iron', 'Clay', 'Revelation 21:21'],
    ['Behold, I make all things...', 'new', 'small', 'quiet', 'old', 'Revelation 21:5'],
  ],
});

chapter('rev_come', {
  title: 'Even So, Come', book: 'Revelation', ref: 'Revelation 22',
  intro: 'At the end of the Bible there is a river, a tree of life, and an invitation for everyone.',
  look: { ...HEAVEN },
  beats: [
    ['22:1'], ['22:2'],
    { goal: 'Pick fruit from the tree of life (0/12).' },
    ['22:3'], ['22:5'], ['22:12', 'Jesus'], ['22:13', 'Jesus'],
    { goal: 'Drink the water of life.' },
    ['22:17'], ['22:20', 'Jesus'], ['22:21'],
  ],
  scene: {
    places: { way: ['goldstreet', 0, -10, { long: 70 }], river: ['spot', 4.8, -6, { label: 'The river of life' }], tree: ['tree', -9, -18, { size: 2.6, col: '5fc06a', label: 'The tree of life' }], city: ['newcity', 0, -64, { gap: 0 }], start: ['spot', 0, 22] },
    cast: { jesus: ['tree', 'abel', 'fdfaf0', { name: 'Jesus', off: [5, 6] }], child: ['river', 'isaac', 'f4efe2', { name: 'A child', off: [-3, 3], size: 0.65 }] },
    start: ['start', 0, 0],
    goals: [{ get: ['tree', 12, 'fruit', 7], each: [['chime']] }, { act: ['dip', 'river'], do: [['chime']] }],
    cues: { '22:12': [['say', 'jesus', 'I come quickly!']], '22:17': [['say', 'child', 'Come!'], ['do', 'all', 'jump']], '22:20': [['say', 'player', 'Amen! Come, Lord Jesus!']], '22:21': [['angel', 'tree', 6], ['chime']] },
  },
  trivia: [
    ['What flowed from the throne of God?', 'A pure river of water of life', 'Sand', 'Fire', 'Snow', 'Revelation 22:1'],
    ['How many kinds of fruit did the tree of life bear?', 'Twelve', 'One', 'Seven', 'Forty', 'Revelation 22:2'],
    ['I am Alpha and...', 'Omega', 'Beta', 'Amen', 'Selah', 'Revelation 22:13'],
    ['Whosoever will, let him take the water of life...', 'freely', 'for gold', 'at night', 'only once', 'Revelation 22:17'],
  ],
});

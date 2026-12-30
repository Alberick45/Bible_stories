// John: signs Jesus did, what he said about himself, and the story of the cross and the empty tomb, told gently: the
// crosses are shown empty and nobody is shown being hurt.
import { chapter } from './lib.mjs';

const LOOK = { theme: 'rebekah', player: 'youth', shirt: '5a3a7a', hour: 10 };
const jesus = (place, off) => [place, 'abel', 'f4efe2', { name: 'Jesus', off }];

chapter('john_word', {
  title: 'In the Beginning Was the Word', book: 'John', ref: 'John 1',
  intro: 'John begins before the world was made, and tells how God’s own light came to live among us.',
  look: { ...LOOK, theme: 'eden', hour: 5 },
  beats: [
    ['1:1'], ['1:3'], ['1:4'], ['1:5'],
    { goal: 'Walk toward the light.' },
    ['1:9'], ['1:14'],
    { goal: 'Go with Andrew to see where Jesus stays.' },
    ['1:36', 'John'], ['1:39', 'Jesus'], ['1:41'], ['1:46'],
  ],
  scene: {
    places: { dark: ['spot', -18, 24], light: ['star', 4, -14], river: ['spot', 14, -26, { label: 'Beyond Jordan' }], stay: ['tent', -18, -30, { label: 'Where Jesus stayed', col: '8a6a4a' }] },
    cast: { john: ['river', 'builder', '6a4a2a', { name: 'John', off: [0, 0] }], jesus: jesus('river', [5, -3]), andrew: ['river', 'cain', '8a5a2a', { name: 'Andrew', off: [-4, 2] }] },
    start: ['dark', 0, 0],
    goals: [{ to: 'light', off: [0, 2] }, { to: 'stay', off: [0, 4], do: [['walk', 'jesus', 'stay', 0, 1], ['walk', 'andrew', 'stay', -3, 4]] }],
    cues: { '1:4': [['hour', 7], ['chime']], '1:14': [['chime']], '1:36': [['say', 'john', 'Behold the Lamb of God!']], '1:39': [['say', 'jesus', 'Come and see.']], '1:41': [['say', 'andrew', 'We have found him!']] },
  },
  trivia: [
    ['In the beginning was the...', 'Word', 'river', 'mountain', 'king', 'John 1:1'],
    ['The light shineth in...', 'darkness', 'the market', 'a jar', 'the sea only', 'John 1:5'],
    ['The Word was made flesh, and dwelt...', 'among us', 'far away', 'in a cloud', 'under the sea', 'John 1:14'],
    ['Who did Andrew go and find?', 'His own brother Simon', 'The king', 'A soldier', 'A merchant', 'John 1:41'],
  ],
});

chapter('john_cana', {
  title: 'Water into Wine', book: 'John', ref: 'John 2',
  intro: 'There was a wedding at Cana. In the middle of the feast, the wine ran out.',
  look: { ...LOOK, player: 'builder', hour: 17 },
  beats: [
    ['2:1'], ['2:2'], ['2:3'], ['2:5', 'Mary'], ['2:6'], ['2:7', 'Jesus'],
    { goal: 'You are a servant. Fill the waterpots (0/6).' },
    ['2:8', 'Jesus'],
    { goal: 'Take a cup to the ruler of the feast.' },
    ['2:9'], ['2:10'], ['2:11'],
  ],
  scene: {
    places: { town: ['village', -28, 26, { n: 8, label: 'Cana' }], feast: ['feast', 6, -16, { label: 'The wedding' }], well: ['well', 26, -4] },
    cast: { jesus: jesus('feast', [-4, 2]), mary: ['feast', 'eve', '2a5a9a', { name: 'Mary', off: [-6, 0] }], ruler: ['feast', 'elder', '7a2a6a', { name: 'Ruler of the feast', off: [6, 1] }], groom: ['feast', 'judah', 'e0d8c0', { name: 'Bridegroom', off: [2, -3] }] },
    crowds: [['feast', 50, 14, 7]],
    start: ['town', 12, -10],
    goals: [{ get: ['well', 6, 'jar', 6] }, { who: 'ruler', off: [0, 2] }],
    cues: { '2:3': [['say', 'mary', 'They have no wine']], '2:7': [['say', 'jesus', 'Fill the waterpots']], '2:9': [['chime']], '2:10': [['say', 'ruler', 'The best, saved till now!']], '2:11': [['do', 'all', 'jump']] },
  },
  trivia: [
    ['Where was the wedding?', 'Cana of Galilee', 'Bethlehem', 'Jericho', 'Rome', 'John 2:1'],
    ['Mary said, Whatsoever he saith unto you...', 'do it', 'forget it', 'ask why', 'wait a year', 'John 2:5'],
    ['How many waterpots of stone were there?', 'Six', 'Two', 'Twelve', 'One', 'John 2:6'],
    ['What did the water become?', 'Wine', 'Milk', 'Oil', 'Honey', 'John 2:9'],
  ],
});

chapter('john_nicodemus', {
  title: 'God So Loved the World', book: 'John', ref: 'John 3',
  intro: 'A teacher named Nicodemus came to Jesus quietly, at night, with his questions.',
  look: { ...LOOK, player: 'elder', shirt: '3a3a6a', hour: 22 },
  beats: [
    ['3:1'], ['3:2'],
    { goal: 'You are Nicodemus. Find Jesus in the night.' },
    ['3:3', 'Jesus'], ['3:4'], ['3:8', 'Jesus'], ['3:16', 'Jesus'], ['3:17', 'Jesus'],
    { goal: 'Light the lamps on your way home (0/5).' },
    ['3:21', 'Jesus'],
  ],
  scene: {
    places: { city: ['town', -28, 26, { n: 9, label: 'Jerusalem', gap: 34 }], garden: ['vineyard', 20, -24, { label: 'A quiet garden' }], way: ['spot', -6, -10] },
    cast: { jesus: jesus('garden', [0, 3]) },
    start: ['city', 14, -12],
    goals: [{ to: 'garden', off: [0, 6] }, { get: ['way', 5, 'lamp', 6] }],
    cues: { '3:3': [['hour', 22]], '3:8': [['chime']], '3:16': [['say', 'jesus', 'God so loved the world'], ['chime']], '3:21': [['hour', 6]] },
  },
  trivia: [
    ['When did Nicodemus come to Jesus?', 'By night', 'At noon', 'At the feast', 'In a boat', 'John 3:2'],
    ['For God so loved the world, that he gave his only begotten...', 'Son', 'crown', 'city', 'angel', 'John 3:16'],
    ['Whosoever believeth in him should have everlasting...', 'life', 'gold', 'youth', 'rest only', 'John 3:16'],
    ['God sent his Son not to condemn, but that the world might be...', 'saved', 'rich', 'quiet', 'small', 'John 3:17'],
  ],
});

chapter('john_well', {
  title: 'The Woman at the Well', book: 'John', ref: 'John 4',
  intro: 'Tired from his journey, Jesus sat down by Jacob’s well at noon.',
  look: { ...LOOK, theme: 'joseph', player: 'eve', woman: true, shirt: '8a4a3a', hour: 12 },
  beats: [
    ['4:5'], ['4:6'], ['4:7', 'Jesus'],
    { goal: 'Come to the well with your waterpot.' },
    ['4:9', 'Woman'], ['4:10', 'Jesus'], ['4:13', 'Jesus'], ['4:14', 'Jesus'], ['4:15', 'Woman'], ['4:26', 'Jesus'], ['4:28'], ['4:29', 'Woman'],
    { goal: 'Run and tell the city (0/3).' },
    ['4:39'], ['4:42'],
  ],
  scene: {
    places: { well: ['well', 4, 4, { label: "Jacob's well" }], sychar: ['village', -24, -28, { n: 9, label: 'Sychar', gap: 30 }], p1: ['spot', -14, -20], p2: ['spot', -36, -22], p3: ['spot', -24, -42] },
    cast: { jesus: jesus('well', [-2.2, 0]) },
    crowds: [['sychar', 50, 10, 3]],
    start: ['well', 16, 12],
    goals: [{ to: 'well', off: [2, 2] }, { visit: ['p1', 'p2', 'p3'], off: [0, 0], each: [['chime']] }],
    cues: { '4:7': [['say', 'jesus', 'Give me to drink']], '4:14': [['chime']], '4:26': [['chime']], '4:29': [['say', 'player', 'Come, see a man!']], '4:42': [['walk', 'jesus', 'sychar', 6, 8], ['do', 'all', 'jump']] },
  },
  trivia: [
    ['At whose well did Jesus sit?', 'Jacob’s', 'Moses’', 'David’s', 'Noah’s', 'John 4:6'],
    ['What did Jesus ask the woman for?', 'A drink', 'Bread', 'A coat', 'A donkey', 'John 4:7'],
    ['Whoever drinks of the water Jesus gives shall never...', 'thirst', 'sleep', 'walk', 'grow', 'John 4:14'],
    ['What did the woman leave behind to go and tell people?', 'Her waterpot', 'Her shoes', 'Her purse', 'Her veil', 'John 4:28'],
  ],
});

chapter('john_shepherd', {
  title: 'I Am the Good Shepherd', book: 'John', ref: 'John 10',
  intro: 'Jesus told the people what kind of shepherd he is: one who knows every sheep by name.',
  look: { ...LOOK, theme: 'eden', player: 'youth' },
  beats: [
    ['10:2-3', 'Jesus'], ['10:4', 'Jesus'], ['10:9', 'Jesus'],
    { goal: 'Lead your sheep out to pasture (0/3).' },
    ['10:11', 'Jesus'], ['10:14', 'Jesus'], ['10:16', 'Jesus'],
    { goal: 'Come back to the fold.' },
    ['10:27', 'Jesus'], ['10:28', 'Jesus'],
  ],
  scene: {
    places: { fold: ['fold', -14, 14, { label: 'The sheepfold' }], p1: ['field', 26, 10], p2: ['spot', 22, -26], p3: ['tree', -22, -28, { size: 1.6 }] },
    cast: { jesus: jesus('fold', [9, -6]) },
    beasts: { s1: ['sheep', 'fold', { off: [2, 1] }], s2: ['sheep', 'fold', { off: [-2, 2] }], s3: ['sheep', 'fold', { off: [0, -2] }] },
    start: ['fold', 8, 8],
    goals: [{ visit: ['p1', 'p2', 'p3'], off: [0, 4], each: [['chime']] }, { to: 'fold', off: [0, 8] }],
    cues: { '10:4': [['follow', 's1'], ['follow', 's2'], ['follow', 's3']], '10:11': [['say', 'jesus', 'I am the good shepherd']], '10:27': [['say', 'jesus', 'My sheep hear my voice']], '10:28': [['chime']] },
  },
  trivia: [
    ['How does the shepherd call his own sheep?', 'By name', 'By number', 'With a trumpet', 'With a stick', 'John 10:3'],
    ['I am the...; by me if any man enter in, he shall be saved', 'door', 'wall', 'path of stones', 'window', 'John 10:9'],
    ['What does the good shepherd do for the sheep?', 'Gives his life for them', 'Sells them', 'Leaves them', 'Counts his money', 'John 10:11'],
    ['My sheep hear my voice, and they... me', 'follow', 'fear', 'forget', 'chase', 'John 10:27'],
  ],
});

chapter('john_lazarus', {
  title: 'Lazarus, Come Out', book: 'John', ref: 'John 11',
  intro: 'Jesus’ friend Lazarus had died, and his sisters Martha and Mary were very sad.',
  look: { ...LOOK, player: 'builder', hour: 15 },
  beats: [
    ['11:1'], ['11:3'], ['11:4', 'Jesus'], ['11:17'],
    { goal: 'Go with Jesus to Bethany.' },
    ['11:21', 'Martha'], ['11:25', 'Jesus'], ['11:35'],
    { goal: 'Help to roll away the stone (0/4).' },
    { goal: 'Roll the great stone away!' },
    ['11:41'], ['11:43'], ['11:44'],
  ],
  scene: {
    places: { road: ['spot', -26, 30, { label: 'The road' }], bethany: ['village', -12, -14, { n: 7, label: 'Bethany', gap: 28 }], tomb: ['tomb', 24, -24, { label: 'The tomb', gap: 20 }], seal: ['seal', 24, -23.4], levers: ['spot', 32, -6] },
    cast: { jesus: jesus('road', [0, 0]), martha: ['bethany', 'eve', '7a4a5a', { name: 'Martha', off: [6, 10] }], mary: ['bethany', 'eve', '4a5a7a', { name: 'Mary', off: [9, 9] }], laz: ['tomb', 'israelite', 'f4f0e4', { name: 'Lazarus', off: [0, -0.6], hidden: true }] },
    crowds: [['bethany', 30, 8, 3]],
    start: ['road', 3, 4],
    goals: [{ to: 'bethany', off: [8, 14], do: [['walk', 'jesus', 'tomb', -4, 6]] }, { get: ['levers', 4, 'wood', 5] }, { act: ['roll', 'seal'] }],
    cues: { '11:4': [['say', 'jesus', 'For the glory of God']], '11:21': [['say', 'martha', 'Lord, if you had been here']], '11:35': [['weather', 'cloudy']], '11:41': [['quake'], ['weather', 'clear'], ['do', 'jesus', 'pray']], '11:43': [['say', 'jesus', 'Lazarus, come forth!']], '11:44': [['show', 'laz'], ['walk', 'laz', 'tomb', 0, 4], ['chime'], ['do', 'mary', 'jump']] },
  },
  trivia: [
    ['Who were Lazarus’ sisters?', 'Mary and Martha', 'Ruth and Naomi', 'Leah and Rachel', 'Anna and Elisabeth', 'John 11:1'],
    ['Jesus said, I am the resurrection, and the...', 'life', 'river', 'king of Rome', 'night', 'John 11:25'],
    ['What did Jesus do when he saw their sadness?', 'He wept', 'He laughed', 'He left', 'He slept', 'John 11:35'],
    ['What did Jesus cry with a loud voice?', 'Lazarus, come forth', 'Peace, be still', 'Follow me', 'Arise and walk', 'John 11:43'],
  ],
});

chapter('john_feet', {
  title: 'Jesus Washes Their Feet', book: 'John', ref: 'John 13–14',
  intro: 'At supper, the night before he died, Jesus did a servant’s job to show his friends how to love.',
  look: { ...LOOK, player: 'builder', hour: 20 },
  beats: [
    ['13:4'], ['13:5'], ['13:8', 'Peter'],
    { goal: 'Bring the water and the towel (0/3).' },
    ['13:14', 'Jesus'], ['13:15', 'Jesus'], ['13:34', 'Jesus'], ['13:35', 'Jesus'],
    { goal: 'Sit down again at the table.' },
    ['14:1', 'Jesus'], ['14:6', 'Jesus'], ['14:27', 'Jesus'],
  ],
  scene: {
    places: { upper: ['hall', 0, -12, { label: 'The upper room', gap: 26 }], table: ['feast', 0, -12], water: ['well', 24, 6] },
    cast: { jesus: jesus('upper', [0, 3]), d1: ['upper', 'cain', '8a5a2a', { name: 'Disciple', off: [-4, 2] }], d2: ['upper', 'isaac', '4a6a4a', { name: 'Disciple', off: [4, 2] }] },
    start: ['upper', 2, 7],
    goals: [{ get: ['water', 3, 'jar', 4] }, { to: 'table', off: [0, 4] }],
    cues: { '14:1': [['hour', 20]], '13:5': [['do', 'jesus', 'pray']], '13:8': [['say', 'player', 'You, wash MY feet?']], '13:14': [['hour', 20], ['say', 'jesus', 'Serve one another']], '13:34': [['chime'], ['say', 'jesus', 'Love one another']], '14:27': [['chime']] },
  },
  trivia: [
    ['What did Jesus do at supper?', 'Washed the disciples’ feet', 'Built a table', 'Counted coins', 'Wrote a letter', 'John 13:5'],
    ['What is the new commandment?', 'Love one another', 'Build a tower', 'Stay silent', 'Gather gold', 'John 13:34'],
    ['I am the way, the truth, and the...', 'life', 'wall', 'bread only', 'door', 'John 14:6'],
    ['What did Jesus leave with them?', 'Peace', 'A crown', 'A map', 'Silver', 'John 14:27'],
  ],
});

chapter('john_cross', {
  title: 'It Is Finished', book: 'John', ref: 'John 18–19',
  intro: 'This is the saddest day in the story, and it is not the end. Jesus gave his life because he loves us.',
  look: { ...LOOK, theme: 'sodom', set: { water: false, trees: 18 }, player: 'youth', shirt: '6a6a6a', hour: 9 },
  beats: [
    ['18:1'], ['18:12'], ['18:37', 'Jesus'],
    { goal: 'You are John. Follow to the hill outside the city.' },
    ['19:17'], ['19:18'], ['19:25'], ['19:26', 'Jesus'], ['19:27', 'Jesus'], ['19:30'],
    { goal: 'Kneel beside Mary and pray.' },
    ['19:41'], ['19:42'],
  ],
  scene: {
    places: { city: ['town', -28, 30, { n: 9, label: 'Jerusalem', gap: 34 }], hill: ['cross', 8, -26, { label: 'Golgotha', gap: 24 }], tomb: ['tomb', 34, -4, { label: 'The garden tomb', gap: 18 }], seal: ['seal', 34, -3.4, { hidden: true }] },
    cast: { mary: ['hill', 'eve', '2a4a7a', { name: 'Mary', off: [-3, 7] }], g1: ['hill', 'cain', '8a2a1a', { name: 'Soldier', spear: true, off: [9, 3] }] },
    start: ['city', 14, -12],
    goals: [{ to: 'hill', off: [0, 8] }, { to: 'hill', off: [-2, 7], do: [['do', 'player', 'pray']] }],
    cues: { '18:1': [['hour', 9]], '19:17': [['weather', 'cloudy']], '19:27': [['say', 'player', 'I will care for her']], '19:30': [['weather', 'storm'], ['thunder'], ['quake']], '19:41': [['weather', 'cloudy'], ['hour', 18]], '19:42': [['show', 'seal']] },
  },
  trivia: [
    ['Where was Jesus taken to be crucified?', 'To the place of a skull, Golgotha', 'To Bethlehem', 'To the sea', 'To Egypt', 'John 19:17'],
    ['Whom did Jesus ask the disciple to care for?', 'His mother', 'The soldiers', 'The king', 'The merchants', 'John 19:26-27'],
    ['What did Jesus say at the end?', 'It is finished', 'I am lost', 'Go away', 'Peace, be still', 'John 19:30'],
    ['Where was the new sepulchre?', 'In a garden', 'On a ship', 'In the temple', 'Under the sea', 'John 19:41'],
  ],
});

chapter('john_risen', {
  title: 'He Is Alive!', book: 'John', ref: 'John 20',
  intro: 'Very early on the first day of the week, Mary went to the tomb. The stone was gone!',
  look: { ...LOOK, theme: 'eden', player: 'eve', woman: true, shirt: '4a5a7a', hour: 6 },
  beats: [
    ['20:1'],
    { goal: 'You are Mary Magdalene. Go to the tomb.' },
    ['20:11'], ['20:12'], ['20:13'], ['20:14'], ['20:15', 'Jesus'], ['20:16'], ['20:17', 'Jesus'],
    { goal: 'Run and tell the disciples.' },
    ['20:18'], ['20:19'], ['20:21', 'Jesus'], ['20:27', 'Jesus'], ['20:28', 'Thomas'], ['20:29', 'Jesus'], ['20:31'],
  ],
  scene: {
    places: { town: ['village', -30, 26, { n: 8, label: 'Jerusalem' }], tomb: ['tomb', 20, -24, { label: 'The empty tomb', gap: 22 }], upper: ['hall', -28, -20, { label: 'The disciples', gap: 26 }] },
    cast: { jesus: ['tomb', 'abel', 'ffffff', { name: 'Jesus', off: [5, 6], hidden: true }], p1: ['upper', 'builder', '8a5a2a', { name: 'Peter', off: [-3, 4] }], thomas: ['upper', 'cain', '5a6a3a', { name: 'Thomas', off: [3, 4] }] },
    start: ['town', 14, -12],
    goals: [{ to: 'tomb', off: [0, 5] }, { to: 'upper', off: [0, 8] }],
    cues: { '20:12': [['angel', 'tomb', 1], ['chime']], '20:15': [['show', 'jesus'], ['say', 'jesus', 'Why are you crying?']], '20:16': [['say', 'jesus', 'Mary.'], ['chime']], '20:18': [['say', 'player', 'I have seen the Lord!']], '20:21': [['go', 'upper', ['jesus']], ['say', 'jesus', 'Peace be unto you'], ['chime']], '20:28': [['bow', 'jesus', ['jesus', 'player']]], '20:31': [['stand'], ['chime']] },
  },
  trivia: [
    ['Who came early to the tomb?', 'Mary Magdalene', 'Peter’s mother', 'Pilate', 'Martha', 'John 20:1'],
    ['How did Mary know it was Jesus?', 'He said her name', 'He showed a map', 'He sang', 'A trumpet sounded', 'John 20:16'],
    ['Thomas said, My Lord and my...', 'God', 'friend', 'teacher only', 'king of Rome', 'John 20:28'],
    ['Blessed are they that have not seen, and yet have...', 'believed', 'slept', 'run', 'spoken', 'John 20:29'],
  ],
});

chapter('john_shore', {
  title: 'Breakfast on the Shore', book: 'John', ref: 'John 21',
  intro: 'The disciples had fished all night and caught nothing. Someone stood on the shore in the morning.',
  look: { ...LOOK, player: 'builder', hour: 5 },
  beats: [
    ['21:3'],
    { goal: 'You are Peter. Go out to the ship.' },
    ['21:4'], ['21:5', 'Jesus'], ['21:6', 'Jesus'],
    { goal: 'Haul in the net full of fishes!' },
    ['21:7'],
    { goal: 'Get to the shore as fast as you can.' },
    ['21:9'], ['21:12', 'Jesus'], ['21:13'], ['21:15', 'Jesus'], ['21:16', 'Jesus'], ['21:17', 'Jesus'], ['21:19'],
  ],
  scene: {
    places: { town: ['village', -28, 20, { n: 6, label: 'Galilee' }], dock: ['spot', 31, 0, { label: 'The ship' }], ship: ['ship', 46, 0], fire: ['fire', 22, 8, { label: 'A fire of coals' }] },
    cast: { jesus: jesus('fire', [-2.5, 0]), john: ['ship', 'isaac', '4a6a4a', { name: 'John', off: [1.6, -3] }], n: ['ship', 'cain', '8a5a2a', { name: 'Nathanael', off: [-1.6, 2] }] },
    start: ['town', 14, -10],
    goals: [{ to: 'dock', off: [0, 0], do: [['go', 'ship']] }, { act: ['haul', 'ship'] }, { to: 'fire', off: [2, 2] }],
    cues: { '21:5': [['say', 'jesus', 'Children, any fish?']], '21:6': [['say', 'jesus', 'Cast on the right side']], '21:7': [['say', 'john', 'It is the Lord!'], ['go', 'dock']], '21:12': [['say', 'jesus', 'Come and dine.']], '21:15': [['say', 'jesus', 'Do you love me?']], '21:19': [['say', 'jesus', 'Follow me.'], ['chime']] },
  },
  trivia: [
    ['How many fish had they caught that night?', 'Nothing', 'A hundred', 'Two', 'Seven', 'John 21:3'],
    ['Where did Jesus tell them to cast the net?', 'On the right side of the ship', 'Into the sky', 'On the shore', 'Behind the oars', 'John 21:6'],
    ['What did they see on the land?', 'A fire of coals, with fish and bread', 'A golden table', 'A tent', 'A chariot', 'John 21:9'],
    ['What did Jesus ask Peter three times?', 'Lovest thou me?', 'Can you swim?', 'Where is your net?', 'Are you hungry?', 'John 21:17'],
  ],
});

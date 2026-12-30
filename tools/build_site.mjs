// Builds site/data/chapters.json for the team site from the game's own data, so the site always shows what the game really contains.
// Run: node tools/build_site.mjs   (the GitHub Pages workflow runs it on every push to main)
import { readFileSync, writeFileSync, existsSync, mkdirSync } from 'node:fs';

const story = JSON.parse(readFileSync('godot/data/story.json', 'utf8'));
const release = JSON.parse(readFileSync('godot/data/release.json', 'utf8'));
const gs = readFileSync('godot/scripts/game_state.gd', 'utf8');
const titles = {};
for (const m of gs.matchAll(/^\t"(\w+)": "([^"]+)",?$/gm)) titles[m[1]] = m[2];

Object.assign(titles, story.titles);                       // the later books carry their titles in the story data
const book = (ref) => (ref.match(/^([1-3] )?[A-Za-z]+( of [A-Z][a-z]+)?/) || ['Genesis'])[0];
const chapters = story.order.map((id, i) => {
  const beats = story.chapters[id];
  const [name, ref = ''] = (titles[id] || id).split(' — ');
  const released = release.released.includes(id);
  const hasScene = existsSync(`godot/scripts/chapters/${id}.gd`);
  return {
    id, n: i + 1, book: book(ref), title: name, ref,
    status: released ? 'playable' : hasScene ? 'in-testing' : 'story-ready',
    scenes: hasScene,
    beats: beats.map((b) => b.type === 'narrative'
      ? { type: 'story', who: b.character, text: b.text }
      : { type: 'goal', text: b.instruction }),
  };
});
const out = {
  generated: new Date().toISOString().slice(0, 10),
  banner: release.banner,
  comingSoon: release.coming_soon_books,
  chapters,
};
mkdirSync('site/data', { recursive: true });
writeFileSync('site/data/chapters.json', JSON.stringify(out));
console.log(`site data: ${chapters.length} chapters, ${chapters.filter((c) => c.status === 'playable').length} playable`);

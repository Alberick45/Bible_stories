// Downloads the extra character models (kept out of git because they are large) from the project's own Hugging Face repo.
// Run from the repo root:  node tools/fetch_characters.mjs   then import them once:  godot --headless --path godot --import
// The game works without them (it falls back to the built-in characters).
import { existsSync, mkdirSync, writeFileSync } from 'node:fs';

const BASE = 'https://huggingface.co/alby365/bible-game-assets/resolve/main';
const OUT = 'godot/assets/characters_online';
const FILES = ['female/kate', 'female/louise', 'female/jody', 'female/suzie', 'female/martha'];

mkdirSync(OUT, { recursive: true });
for (const f of FILES) {
  const name = f.split('/')[1];
  const dest = `${OUT}/${name}.fbx`;
  if (existsSync(dest)) { console.log('have', name); continue; }
  const res = await fetch(`${BASE}/${f}.fbx`);
  if (!res.ok) { console.warn('FAILED', name, res.status); continue; }
  writeFileSync(dest, Buffer.from(await res.arrayBuffer()));
  console.log('downloaded', name);
}

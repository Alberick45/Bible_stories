// Pre-generates neural (Kokoro-82M) narration for the Godot port, offline, from godot/data/story.json.
// Run from repo root after export_story.mjs:  node tools/generate_voices.mjs
// First run downloads the model (~90 MB) from Hugging Face; later runs reuse the cache and skip finished files.
import { KokoroTTS } from 'kokoro-js';
import { readFileSync, existsSync, mkdirSync, rmSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const story = JSON.parse(readFileSync('godot/data/story.json', 'utf8'));
const outDir = 'godot/assets/voice';
mkdirSync(outDir, { recursive: true });

const jobs = [];
for (const id of story.order) {
  for (const b of story.chapters[id]) if (b.type === 'narrative') jobs.push({ text: b.text, voice: b.voice, speed: b.speed, file: b.file });
}
for (const il of Object.values(story.interludes)) il.lines.forEach((l, i) => jobs.push({ text: l, voice: il.voice, speed: il.speed, file: il.files[i] }));

console.log(`Loading Kokoro... ${jobs.length} lines`);
const tts = await KokoroTTS.from_pretrained('onnx-community/Kokoro-82M-v1.0-ONNX', { dtype: 'q8', device: 'cpu' });

let done = 0;
for (const j of jobs) {
  const path = `${outDir}/${j.file}`;
  if (!existsSync(path)) {
    // Kokoro handles long text by splitting; strip the "..." trailers that make it hesitate oddly.
    const text = j.text.replace(/\.\.\.$/, '.').replace(/^\.\.\./, '');
    try {
      const audio = await tts.generate(text, { voice: j.voice, speed: j.speed });
      if (path.endsWith('.ogg')) {            // needs ffmpeg on the PATH
        const wav = join(tmpdir(), `kokoro-${process.pid}.wav`);
        await audio.save(wav);
        execFileSync('ffmpeg', ['-y', '-loglevel', 'error', '-i', wav, '-ac', '1', '-c:a', 'libvorbis', '-q:a', '3', path]);
        rmSync(wav);
      } else {
        await audio.save(path);
      }
    } catch (e) {
      // e.g. the Babel "confused tongues" lines in Greek/Latin: the game falls back to the system voice for these.
      console.warn(`skipped "${text.slice(0, 40)}": ${e.message}`);
    }
  }
  done++;
  if (done % 10 === 0 || done === jobs.length) console.log(`${done}/${jobs.length}`);
}
console.log('Done.');

import { CHARACTER_CONFIG, makeCacheKey } from './shared.js';

const rawExodusScenes = [];

export const exodusScenes = rawExodusScenes.map((s, idx) => {
  const id = idx + 1;
  if (s.type === 'narrative') {
    const charName = (s.character || 'Narrator').toLowerCase();
    const config = CHARACTER_CONFIG[charName] || CHARACTER_CONFIG.narrator;
    const cacheKey = makeCacheKey(s.text, config.voice);
    return { id, ...s, voice: config.voice, speed: config.speed, status: 'idle', cacheKey, audioBuffer: null, durationMs: 0, animationTimeline: null };
  }
  return { id, ...s, status: 'ready' };
});

import { genesisScenes } from './data/genesis.js';
import { exodusScenes } from './data/exodus.js';
import { CHARACTER_CONFIG, makeCacheKey } from './data/shared.js';

export { CHARACTER_CONFIG, makeCacheKey };

const rawScenes = [...genesisScenes, ...exodusScenes];

export const scenes = rawScenes.map((s, idx) => ({ ...s, id: idx + 1 }));

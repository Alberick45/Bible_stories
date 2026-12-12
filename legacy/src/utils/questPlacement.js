import * as THREE from 'three';
import { createSeededRandom, seededRange } from './seededRandom.js';

export function isWalkable(getTerrainHeight, x, z, waterLevel = -Infinity) {
  const y = getTerrainHeight(x, z);
  return y > waterLevel + 0.05;
}

export function hasLineOfSight(scene, from, to, ignore = new Set()) {
  const dir = new THREE.Vector3().subVectors(to, from);
  const dist = dir.length();
  if (dist < 0.001) return true;
  dir.normalize();
  const ray = new THREE.Raycaster(from, dir, 0.2, dist - 0.5);
  const hits = ray.intersectObjects(scene.children, true);
  for (const h of hits) {
    let obj = h.object;
    let skip = false;
    while (obj) { if (ignore.has(obj)) { skip = true; break; } obj = obj.parent; }
    if (skip) continue;
    if (h.object.userData?.debugIgnore) continue;
    return false;
  }
  return true;
}

export function placeQuestCreatures({
  seed, count, center, spawn, minDist = 28, maxDist = 95, minSeparation = 28,
  getTerrainHeight, colliders, scene, waterLevel = -Infinity, playerRadius = 0.45,
  avoidCenterRadius = 8, maxAttempts = 500
}) {
  const rand = createSeededRandom(seed);
  const placed = [];
  const spawnV = new THREE.Vector3(spawn.x, (spawn.y ?? getTerrainHeight(spawn.x, spawn.z)) + 1.6, spawn.z);
  const ignore = new Set();
  for (let i = 0; i < count; i++) {
    let ok = false;
    for (let attempt = 0; attempt < maxAttempts && !ok; attempt++) {
      const a = seededRange(rand, 0, Math.PI * 2);
      const d = seededRange(rand, minDist, maxDist);
      const x = center.x + Math.cos(a) * d;
      const z = center.z + Math.sin(a) * d;
      if (!isWalkable(getTerrainHeight, x, z, waterLevel)) continue;
      const dc = Math.hypot(x - center.x, z - center.z);
      if (dc < avoidCenterRadius) continue;
      let tooClose = false;
      for (const p of placed) { if (Math.hypot(x - p.x, z - p.z) < minSeparation) { tooClose = true; break; } }
      if (tooClose) continue;
      if (colliders) {
        const q = colliders.query(x, z, playerRadius + 0.6, []);
        let blocked = false;
        for (const c of q) { if (Math.hypot(x - c.x, z - c.z) < c.radius + 0.8) { blocked = true; break; } }
        if (blocked) continue;
      }
      const y = getTerrainHeight(x, z);
      const target = new THREE.Vector3(x, y + 0.8, z);
      if (scene && hasLineOfSight(scene, spawnV, target, ignore)) continue; // visible from spawn - reroll
      placed.push({ x, z, y });
      ok = true;
    }
    if (!ok) {
      // fallback: accept non-occluded-by-spawn if needed, but keep distance/walkable
      for (let attempt = 0; attempt < maxAttempts; attempt++) {
        const a = seededRange(rand, 0, Math.PI * 2);
        const d = seededRange(rand, minDist, maxDist);
        const x = center.x + Math.cos(a) * d;
        const z = center.z + Math.sin(a) * d;
        if (!isWalkable(getTerrainHeight, x, z, waterLevel)) continue;
        let tooClose = false;
        for (const p of placed) { if (Math.hypot(x - p.x, z - p.z) < minSeparation * 0.7) { tooClose = true; break; } }
        if (tooClose) continue;
        placed.push({ x, z, y: getTerrainHeight(x, z), fallback: true });
        break;
      }
    }
  }
  return placed;
}

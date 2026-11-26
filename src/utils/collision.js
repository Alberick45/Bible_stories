import * as THREE from 'three';

export class SpatialHash2D {
  constructor(cellSize = 6) {
    this.cellSize = cellSize;
    this.cells = new Map();
  }
  _key(cx, cz) { return `${cx},${cz}`; }
  _cell(v) { return Math.floor(v / this.cellSize); }
  clear() { this.cells.clear(); }
  insert(x, z, radius, ref) {
    const minX = this._cell(x - radius), maxX = this._cell(x + radius);
    const minZ = this._cell(z - radius), maxZ = this._cell(z + radius);
    for (let cx = minX; cx <= maxX; cx++) {
      for (let cz = minZ; cz <= maxZ; cz++) {
        const k = this._key(cx, cz);
        let arr = this.cells.get(k);
        if (!arr) { arr = []; this.cells.set(k, arr); }
        arr.push({ x, z, radius, ref });
      }
    }
  }
  query(x, z, radius, out = []) {
    out.length = 0;
    const minX = this._cell(x - radius), maxX = this._cell(x + radius);
    const minZ = this._cell(z - radius), maxZ = this._cell(z + radius);
    const seen = new Set();
    for (let cx = minX; cx <= maxX; cx++) {
      for (let cz = minZ; cz <= maxZ; cz++) {
        const arr = this.cells.get(this._key(cx, cz));
        if (!arr) continue;
        for (let i = 0; i < arr.length; i++) {
          const c = arr[i];
          if (seen.has(c)) continue;
          seen.add(c);
          const dx = x - c.x, dz = z - c.z;
          const rr = radius + c.radius;
          if (dx * dx + dz * dz <= rr * rr) out.push(c);
        }
      }
    }
    return out;
  }
}

export function resolveCircleCollisions(x, z, playerRadius, colliders, queryOut = []) {
  if (!colliders) return { x, z };
  colliders.query(x, z, playerRadius, queryOut);
  for (let iter = 0; iter < 3; iter++) {
    let moved = false;
    for (let i = 0; i < queryOut.length; i++) {
      const c = queryOut[i];
      const dx = x - c.x;
      const dz = z - c.z;
      const distSq = dx * dx + dz * dz;
      const minDist = playerRadius + c.radius;
      if (distSq < minDist * minDist) {
        const dist = Math.sqrt(distSq) || 0.0001;
        const push = (minDist - dist) + 0.001;
        x += (dx / dist) * push;
        z += (dz / dist) * push;
        moved = true;
      }
    }
    if (moved) colliders.query(x, z, playerRadius, queryOut);
  }
  return { x, z };
}

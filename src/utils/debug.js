import * as THREE from 'three';

export function isDebugMode() {
  try { return new URLSearchParams(window.location.search).get('debug') === '1'; } catch { return false; }
}

export function ensureDebugOverlay() {
  let el = document.getElementById('debug-overlay');
  if (!el) {
    el = document.createElement('div');
    el.id = 'debug-overlay';
    Object.assign(el.style, {
      position: 'fixed', left: '8px', bottom: '8px', zIndex: '99999', padding: '8px 10px',
      background: 'rgba(0,0,0,0.55)', color: '#9effa0', font: '12px/1.4 monospace',
      whiteSpace: 'pre', pointerEvents: 'none', borderRadius: '6px', display: 'none'
    });
    document.body.appendChild(el);
  }
  return el;
}

export function updateDebugOverlay(lines) {
  const el = ensureDebugOverlay();
  el.style.display = 'block';
  el.textContent = lines.join('\n');
}

export function createColliderDebugGroup(colliders, color = 0x00ff88) {
  const g = new THREE.Group();
  g.name = 'debug-colliders';
  if (!colliders) return g;
  const mat = new THREE.LineBasicMaterial({ color, transparent: true, opacity: 0.8 });
  const seen = new Set();
  for (const arr of colliders.cells.values()) {
    for (const c of arr) {
      if (seen.has(c)) continue; seen.add(c);
      const pts = [];
      const seg = 24;
      for (let i = 0; i <= seg; i++) {
        const a = (i / seg) * Math.PI * 2;
        pts.push(new THREE.Vector3(c.x + Math.cos(a) * c.radius, 0.05, c.z + Math.sin(a) * c.radius));
      }
      const geo = new THREE.BufferGeometry().setFromPoints(pts);
      g.add(new THREE.Line(geo, mat));
    }
  }
  return g;
}

export function createCreatureDebugMarkers(creatures, color = 0xff4444) {
  const g = new THREE.Group();
  g.name = 'debug-creatures';
  const mat = new THREE.MeshBasicMaterial({ color, wireframe: true });
  creatures.forEach(c => {
    const m = new THREE.Mesh(new THREE.SphereGeometry(0.6, 8, 8), mat);
    m.position.set(c.x, (c.y || 0) + 1.2, c.z);
    g.add(m);
  });
  return g;
}

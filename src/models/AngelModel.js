import * as THREE from 'three';

// Procedural angel: robed figure, hair, glowing halo and layered feathered wings.
// Faces +Z. Use animateAngel(angel, time) each frame.

let _shared = null;
function shared() {
  if (_shared) return _shared;
  const robeProfile = [
    [0.02, 0.0], [0.44, 0.0], [0.42, 0.12], [0.34, 0.45], [0.22, 0.85],
    [0.16, 1.05], [0.2, 1.25], [0.19, 1.38], [0.08, 1.48], [0.0, 1.5],
  ].map(([x, y]) => new THREE.Vector2(x, y));
  _shared = {
    robeGeo: new THREE.LatheGeometry(robeProfile, 18),
    headGeo: new THREE.SphereGeometry(0.14, 14, 12),
    hairGeo: new THREE.SphereGeometry(0.155, 14, 10, 0, Math.PI * 2, 0, Math.PI * 0.62),
    haloGeo: new THREE.TorusGeometry(0.22, 0.02, 8, 36),
    sleeveGeo: new THREE.CylinderGeometry(0.05, 0.11, 0.55, 8),
    featherGeo: new THREE.SphereGeometry(1, 8, 6),
    robeMat: new THREE.MeshStandardMaterial({ color: 0xffffff, emissive: 0xfff0c0, emissiveIntensity: 0.45, roughness: 0.7, side: THREE.DoubleSide }),
    skinMat: new THREE.MeshStandardMaterial({ color: 0xf1d2b3, emissive: 0xffe8c8, emissiveIntensity: 0.2, roughness: 0.6 }),
    hairMat: new THREE.MeshStandardMaterial({ color: 0xe8c66a, emissive: 0xc79a2a, emissiveIntensity: 0.35, roughness: 0.5 }),
    haloMat: new THREE.MeshBasicMaterial({ color: 0xfff1a8 }),
    featherMat: new THREE.MeshStandardMaterial({ color: 0xffffff, emissive: 0xfff6dc, emissiveIntensity: 0.55, roughness: 0.6, side: THREE.DoubleSide }),
    sashMat: new THREE.MeshStandardMaterial({ color: 0xffd86b, emissive: 0xd4a017, emissiveIntensity: 0.6, roughness: 0.3 }),
  };
  return _shared;
}

export function createAngel({ scale = 1, wingSpan = 1 } = {}) {
  const S = shared();
  const g = new THREE.Group();
  g.name = 'Angel';

  const robe = new THREE.Mesh(S.robeGeo, S.robeMat);
  g.add(robe);
  const sash = new THREE.Mesh(new THREE.TorusGeometry(0.17, 0.025, 6, 20), S.sashMat);
  sash.rotation.x = Math.PI / 2;
  sash.position.y = 1.0;
  g.add(sash);

  const head = new THREE.Mesh(S.headGeo, S.skinMat);
  head.position.y = 1.66;
  g.add(head);
  const hair = new THREE.Mesh(S.hairGeo, S.hairMat);
  hair.position.set(0, 1.68, -0.015);
  g.add(hair);
  const halo = new THREE.Mesh(S.haloGeo, S.haloMat);
  halo.position.y = 1.98;
  halo.rotation.x = Math.PI / 2 - 0.2;
  g.add(halo);

  // sleeves / arms raised slightly in welcome
  const arms = [];
  for (const sx of [-1, 1]) {
    const arm = new THREE.Mesh(S.sleeveGeo, S.robeMat);
    arm.geometry = S.sleeveGeo;
    arm.position.set(sx * 0.26, 1.25, 0.1);
    arm.rotation.set(-0.7, 0, sx * 0.45);
    g.add(arm);
    arms.push(arm);
  }

  // wings: 3 rows of feathers fanned out from a shoulder pivot
  const wings = [];
  for (const sx of [-1, 1]) {
    const pivot = new THREE.Group();
    pivot.position.set(sx * 0.1, 1.3, -0.14);
    const rows = [
      { n: 6, len: 1.25, start: 0.15, end: 1.35, w: 0.11 },
      { n: 5, len: 0.9, start: 0.25, end: 1.15, w: 0.1 },
      { n: 4, len: 0.55, start: 0.4, end: 1.0, w: 0.09 },
    ];
    rows.forEach((row, ri) => {
      for (let i = 0; i < row.n; i++) {
        const t = row.n === 1 ? 0 : i / (row.n - 1);
        const ang = row.start + (row.end - row.start) * t; // 0 = straight up, grows outward/down
        const len = row.len * wingSpan * (0.8 + 0.2 * Math.sin(t * Math.PI));
        const f = new THREE.Mesh(S.featherGeo, S.featherMat);
        f.scale.set(row.w, len * 0.5, 0.012);
        const dir = new THREE.Vector3(Math.sin(ang) * sx, Math.cos(ang), 0);
        f.position.copy(dir.clone().multiplyScalar(len * 0.5)).add(new THREE.Vector3(0, 0, -ri * 0.015));
        f.rotation.z = -Math.atan2(dir.x, dir.y);
        pivot.add(f);
      }
    });
    g.add(pivot);
    wings.push({ pivot, sx });
  }

  g.userData.angelRig = { halo, robe, wings, arms, phase: Math.random() * 6.28 };
  g.rig = g.userData.angelRig;
  g.scale.setScalar(scale);
  return g;
}

export function animateAngel(angel, time, flapSpeed = 1.6) {
  const rig = angel.rig || angel.userData.angelRig;
  if (!rig) return;
  const t = time + rig.phase;
  const flap = Math.sin(t * flapSpeed * 2.0);
  rig.wings.forEach(w => {
    w.pivot.rotation.y = -w.sx * (0.22 + flap * 0.12);
    w.pivot.rotation.z = -w.sx * flap * 0.08;
  });
  rig.halo.position.y = 1.98 + Math.sin(t * 2.0) * 0.015;
  rig.halo.rotation.z = t * 0.6;
  rig.robe.scale.x = 1 + Math.sin(t * 1.7) * 0.02;
  rig.arms.forEach((a, i) => { a.rotation.x = -0.7 + Math.sin(t * 1.3 + i) * 0.06; });
}

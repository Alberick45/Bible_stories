import * as THREE from 'three';

// ---------------------------------------------------------------------------
// Shared procedural fauna + water. All creatures face +Z (Object3D.lookAt friendly).
// Each creature group carries userData.rig so animateFauna() can drive it.
// ---------------------------------------------------------------------------

const mat = (color, rough = 0.85, extra = {}) =>
  new THREE.MeshStandardMaterial({ color, roughness: rough, metalness: 0.0, ...extra });

function ellipsoid(rx, ry, rz, material, seg = 14) {
  const m = new THREE.Mesh(new THREE.SphereGeometry(1, seg, Math.max(8, seg - 4)), material);
  m.scale.set(rx, ry, rz);
  m.castShadow = true;
  return m;
}

function limb(topR, botR, len, material) {
  const g = new THREE.CylinderGeometry(topR, botR, len, 8);
  g.translate(0, -len / 2, 0); // pivot at top (hip/shoulder)
  const m = new THREE.Mesh(g, material);
  m.castShadow = true;
  return m;
}

// ---------------------------------------------------------------------------
// Quadruped species table (30 mammals, same order as the old name list)
// len/h are metres at scale 1. ears: point|round|long|floppy|none
// ---------------------------------------------------------------------------
const MAMMALS = [
  { n: 'Lion', c: 0xc99647, len: 1.5, h: 0.62, bh: 0.5, leg: 0.5, neck: 0.25, head: 0.3, ears: 'round', tail: 'tuft', mane: 0x4a2a14 },
  { n: 'Tiger', c: 0xd9741f, len: 1.6, h: 0.6, bh: 0.48, leg: 0.5, neck: 0.22, head: 0.3, ears: 'round', tail: 'long', stripes: 0x1a1008 },
  { n: 'Bear', c: 0x4a3626, len: 1.5, h: 0.75, bh: 0.7, leg: 0.5, neck: 0.15, head: 0.32, ears: 'round', tail: 'short' },
  { n: 'Elephant', c: 0x80868a, len: 2.6, h: 1.5, bh: 1.2, leg: 1.1, neck: 0.1, head: 0.7, ears: 'big', tail: 'short', trunk: true, tusks: true },
  { n: 'Giraffe', c: 0xd9a548, len: 1.6, h: 1.7, bh: 0.7, leg: 1.5, neck: 1.7, head: 0.3, ears: 'point', tail: 'tuft', spots: 0x6b3f16, horns: true },
  { n: 'Zebra', c: 0xf2f2ee, len: 1.6, h: 1.0, bh: 0.62, leg: 0.8, neck: 0.5, head: 0.4, ears: 'point', tail: 'tuft', stripes: 0x151515, mane: 0x151515 },
  { n: 'Horse', c: 0x8a5a33, len: 1.7, h: 1.05, bh: 0.62, leg: 0.85, neck: 0.55, head: 0.42, ears: 'point', tail: 'long', mane: 0x2a1a0e },
  { n: 'Sheep', c: 0xf1efe6, len: 1.0, h: 0.62, bh: 0.55, leg: 0.4, neck: 0.18, head: 0.24, ears: 'floppy', tail: 'short', wool: true, face: 0x2b2520 },
  { n: 'Goat', c: 0xd8d2c4, len: 1.0, h: 0.7, bh: 0.45, leg: 0.5, neck: 0.25, head: 0.26, ears: 'floppy', tail: 'short', horns: true, beard: true },
  { n: 'Cow', c: 0xf0ece4, len: 1.8, h: 0.95, bh: 0.78, leg: 0.7, neck: 0.3, head: 0.42, ears: 'floppy', tail: 'tuft', spots: 0x1f1a17, horns: true },
  { n: 'Deer', c: 0xb27a47, len: 1.3, h: 0.95, bh: 0.5, leg: 0.8, neck: 0.55, head: 0.3, ears: 'long', tail: 'short', antlers: true },
  { n: 'Wolf', c: 0x7c7d7f, len: 1.3, h: 0.7, bh: 0.42, leg: 0.55, neck: 0.2, head: 0.3, ears: 'point', tail: 'long', snout: true },
  { n: 'Fox', c: 0xd2681f, len: 0.9, h: 0.45, bh: 0.32, leg: 0.32, neck: 0.15, head: 0.22, ears: 'point', tail: 'long', snout: true, tailTip: 0xffffff },
  { n: 'Rabbit', c: 0xb9a58b, len: 0.45, h: 0.28, bh: 0.26, leg: 0.15, neck: 0.08, head: 0.14, ears: 'long', tail: 'short' },
  { n: 'Squirrel', c: 0x9a5b2e, len: 0.35, h: 0.25, bh: 0.2, leg: 0.12, neck: 0.06, head: 0.1, ears: 'point', tail: 'bushy' },
  { n: 'Kangaroo', c: 0xb98450, len: 1.1, h: 0.95, bh: 0.5, leg: 0.6, neck: 0.4, head: 0.25, ears: 'long', tail: 'long' },
  { n: 'Panda', c: 0xf4f4f0, len: 1.3, h: 0.7, bh: 0.7, leg: 0.4, neck: 0.12, head: 0.34, ears: 'round', tail: 'short', patches: 0x161616 },
  { n: 'Koala', c: 0x8d8f93, len: 0.6, h: 0.4, bh: 0.35, leg: 0.22, neck: 0.08, head: 0.2, ears: 'big', tail: 'none' },
  { n: 'Camel', c: 0xc8a165, len: 1.9, h: 1.3, bh: 0.7, leg: 1.0, neck: 0.8, head: 0.35, ears: 'round', tail: 'short', hump: true },
  { n: 'Hippo', c: 0x7d6f7a, len: 2.0, h: 0.85, bh: 1.0, leg: 0.4, neck: 0.1, head: 0.6, ears: 'round', tail: 'short', snout: true },
  { n: 'Rhino', c: 0x8a8a86, len: 2.2, h: 1.1, bh: 0.95, leg: 0.6, neck: 0.15, head: 0.55, ears: 'point', tail: 'short', horns: true, rhino: true },
  { n: 'Leopard', c: 0xd9ad4b, len: 1.3, h: 0.55, bh: 0.4, leg: 0.4, neck: 0.18, head: 0.26, ears: 'round', tail: 'long', spots: 0x2a1a0a },
  { n: 'Cheetah', c: 0xe0b45a, len: 1.3, h: 0.7, bh: 0.36, leg: 0.6, neck: 0.25, head: 0.22, ears: 'round', tail: 'long', spots: 0x2a1a0a },
  { n: 'Hyena', c: 0x9b8a62, len: 1.2, h: 0.7, bh: 0.45, leg: 0.5, neck: 0.2, head: 0.3, ears: 'round', tail: 'short', spots: 0x3a2d17 },
  { n: 'Otter', c: 0x5b4330, len: 0.8, h: 0.25, bh: 0.2, leg: 0.12, neck: 0.1, head: 0.16, ears: 'none', tail: 'long' },
  { n: 'Badger', c: 0x5c5c5c, len: 0.75, h: 0.3, bh: 0.3, leg: 0.15, neck: 0.08, head: 0.2, ears: 'round', tail: 'short', stripes: 0xf2f2f2, snout: true },
  { n: 'Monkey', c: 0x7a5a38, len: 0.6, h: 0.5, bh: 0.28, leg: 0.3, neck: 0.12, head: 0.18, ears: 'round', tail: 'long' },
  { n: 'Gorilla', c: 0x232323, len: 1.1, h: 1.0, bh: 0.85, leg: 0.6, neck: 0.1, head: 0.35, ears: 'none', tail: 'none' },
  { n: 'Chimpanzee', c: 0x302620, len: 0.85, h: 0.75, bh: 0.5, leg: 0.45, neck: 0.1, head: 0.26, ears: 'round', tail: 'none' },
  { n: 'Elk', c: 0x8a6a46, len: 1.6, h: 1.2, bh: 0.65, leg: 1.0, neck: 0.6, head: 0.4, ears: 'long', tail: 'short', antlers: true },
];

function buildMammal(s) {
  const g = new THREE.Group();
  const body = mat(s.c, 0.9);
  const dark = mat(s.face || (s.mane ?? new THREE.Color(s.c).multiplyScalar(0.55).getHex()), 0.9);
  const rig = { kind: 'quad', legs: [], tail: null, head: null };

  const legH = s.leg, bodyY = legH + s.bh * 0.5;
  // torso
  const torso = ellipsoid(s.bh * 0.5, s.bh * 0.5, s.len * 0.5, s.wool ? mat(s.c, 1.0) : body);
  torso.position.set(0, bodyY, 0);
  g.add(torso);
  if (s.wool) {
    for (let i = 0; i < 7; i++) {
      const tuft = ellipsoid(s.bh * 0.3, s.bh * 0.3, s.bh * 0.3, torso.material, 8);
      const a = (i / 7) * Math.PI * 2;
      tuft.position.set(Math.cos(a) * s.bh * 0.38, bodyY + Math.sin(a) * s.bh * 0.3, (i % 3 - 1) * s.len * 0.2);
      g.add(tuft);
    }
  }
  if (s.hump) {
    const hump = ellipsoid(s.bh * 0.32, s.bh * 0.4, s.bh * 0.35, body);
    hump.position.set(0, bodyY + s.bh * 0.55, -0.1);
    g.add(hump);
  }
  // decorations on the torso
  if (s.spots) {
    const sm = mat(s.spots, 0.9);
    for (let i = 0; i < 12; i++) {
      const sp = ellipsoid(0.07 + (i % 3) * 0.02, 0.07, 0.09, sm, 6);
      const a = i * 2.4;
      const zz = ((i % 6) / 5 - 0.5) * s.len * 0.8;
      sp.position.set(Math.cos(a) * s.bh * 0.48, bodyY + Math.sin(a) * s.bh * 0.45, zz);
      sp.scale.multiplyScalar(s.len > 1.2 ? 1.2 : 0.8);
      sp.castShadow = false;
      g.add(sp);
    }
  }
  if (s.stripes) {
    const sm = mat(s.stripes, 0.9);
    for (let i = 0; i < 6; i++) {
      const st = new THREE.Mesh(new THREE.TorusGeometry(1, 0.035, 6, 20), sm);
      st.scale.set(s.bh * 0.5 * 0.98, s.bh * 0.5 * 0.98, 1);
      st.position.set(0, bodyY, (i / 5 - 0.5) * s.len * 0.75);
      g.add(st);
    }
  }
  if (s.patches) {
    const sm = mat(s.patches, 0.9);
    const band = ellipsoid(s.bh * 0.52, s.bh * 0.52, s.len * 0.14, sm, 10);
    band.position.set(0, bodyY, s.len * 0.3);
    g.add(band);
  }

  // legs on hip pivots (diagonal gait phases)
  const lx = s.bh * 0.32, lz = s.len * 0.32;
  [[-lx, lz, 0], [lx, lz, Math.PI], [-lx, -lz, Math.PI], [lx, -lz, 0]].forEach(([x, z, ph], i) => {
    const front = z > 0;
    const topR = Math.min(s.bh * 0.16 + 0.015, s.leg * 0.2 + 0.03);
    const leg = limb(topR, topR * 0.62, legH, body);
    leg.position.set(x, legH + s.bh * 0.15, z);
    const hoof = new THREE.Mesh(new THREE.BoxGeometry(0.1 + s.leg * 0.05, 0.05, 0.12 + s.leg * 0.05), dark);
    hoof.position.y = -legH + 0.02;
    leg.add(hoof);
    g.add(leg);
    rig.legs.push({ p: leg, ph });
  });

  // neck + head
  const neckLen = Math.max(0.05, s.neck);
  const neckPivot = new THREE.Group();
  neckPivot.position.set(0, bodyY + s.bh * 0.2, s.len * 0.42);
  const lean = s.neck > 1.0 ? 0.3 : s.neck > 0.4 ? 0.8 : 1.25;
  neckPivot.rotation.x = lean;
  const neck = limb(s.bh * 0.28, s.bh * 0.2, neckLen, body);
  neck.rotation.x = Math.PI; // grow outward from pivot
  neck.position.y = 0;
  neckPivot.add(neck);
  g.add(neckPivot);

  const head = new THREE.Group();
  const tip = new THREE.Vector3(0, neckLen, 0);
  head.position.copy(tip);
  head.rotation.x = -lean + 0.25;
  const skull = ellipsoid(s.head * 0.45, s.head * 0.42, s.head * 0.6, body);
  head.add(skull);
  const snoutLen = s.snout ? s.head * 0.7 : s.head * 0.45;
  const snout = ellipsoid(s.head * 0.28, s.head * 0.24, snoutLen, s.trunk ? body : body, 10);
  snout.position.set(0, -s.head * 0.1, s.head * 0.5);
  head.add(snout);
  const nose = ellipsoid(s.head * 0.12, s.head * 0.1, s.head * 0.1, mat(0x1b1210, 0.5), 6);
  nose.position.set(0, -s.head * 0.05, s.head * 0.5 + snoutLen * 0.9);
  if (!s.trunk) head.add(nose);
  // eyes
  for (const sx of [-1, 1]) {
    const eye = ellipsoid(s.head * 0.07, s.head * 0.07, s.head * 0.07, mat(0x0a0705, 0.2), 6);
    eye.position.set(sx * s.head * 0.34, s.head * 0.12, s.head * 0.32);
    eye.castShadow = false;
    head.add(eye);
  }
  // ears
  const earSpec = { point: [0.07, 0.2, 0.04], round: [0.1, 0.1, 0.04], long: [0.06, 0.34, 0.04], floppy: [0.1, 0.16, 0.04], big: [0.28, 0.3, 0.04] }[s.ears];
  if (earSpec) {
    for (const sx of [-1, 1]) {
      const ear = ellipsoid(earSpec[0] * (0.6 + s.head), earSpec[1] * (0.5 + s.head * 1.2), earSpec[2], s.ears === 'floppy' ? dark : body, 8);
      ear.position.set(sx * s.head * (s.ears === 'big' ? 0.55 : 0.32), s.head * 0.4, -s.head * 0.1);
      ear.rotation.z = sx * (s.ears === 'floppy' ? 1.1 : s.ears === 'big' ? 0.6 : 0.25);
      head.add(ear);
    }
  }
  if (s.face) { // dark face for sheep
    const face = ellipsoid(s.head * 0.42, s.head * 0.4, s.head * 0.55, dark, 10);
    face.position.z = s.head * 0.08;
    head.add(face);
    head.add(snout);
    snout.material = dark;
  }
  if (s.trunk) {
    const trunk = limb(s.head * 0.22, s.head * 0.1, s.head * 1.6, body);
    trunk.position.set(0, -s.head * 0.1, s.head * 0.55);
    trunk.rotation.x = -0.25;
    head.add(trunk);
    rig.trunk = trunk;
  }
  if (s.tusks) {
    const tm = mat(0xefe6cf, 0.4);
    for (const sx of [-1, 1]) {
      const t = new THREE.Mesh(new THREE.ConeGeometry(0.06, 0.7, 8), tm);
      t.position.set(sx * s.head * 0.35, -s.head * 0.35, s.head * 0.7);
      t.rotation.x = 1.25;
      head.add(t);
    }
  }
  if (s.horns || s.antlers) {
    const hm = mat(s.antlers ? 0xcbbd9d : 0xdbd2b8, 0.6);
    for (const sx of [-1, 1]) {
      if (s.antlers) {
        const beam = new THREE.Mesh(new THREE.CylinderGeometry(0.015, 0.03, s.head * 1.8, 6), hm);
        beam.position.set(sx * s.head * 0.35, s.head * 1.0, 0);
        beam.rotation.z = -sx * 0.35;
        head.add(beam);
        for (let k = 0; k < 3; k++) {
          const tine = new THREE.Mesh(new THREE.CylinderGeometry(0.01, 0.02, s.head * 0.8, 5), hm);
          tine.position.set(sx * (s.head * 0.45 + k * 0.05), s.head * (0.7 + k * 0.4), (k - 1) * 0.05);
          tine.rotation.z = -sx * (0.9 + k * 0.1);
          head.add(tine);
        }
      } else if (s.rhino) {
        // single nose horn handled below
      } else if (s.curl) {
        const h = new THREE.Mesh(new THREE.TorusGeometry(s.head * 0.5, 0.05, 8, 14, Math.PI * 1.5), mat(0x6b5a3a, 0.6));
        h.position.set(sx * s.head * 0.38, s.head * 0.15, -s.head * 0.05);
        h.rotation.set(0, Math.PI / 2, sx > 0 ? -0.4 : Math.PI + 0.4);
        head.add(h);
      } else {
        const h = new THREE.Mesh(new THREE.ConeGeometry(0.035 + s.head * 0.05, s.head * 0.7, 8), hm);
        h.position.set(sx * s.head * 0.3, s.head * 0.55, 0);
        h.rotation.z = -sx * 0.5;
        head.add(h);
      }
    }
    if (s.rhino) {
      const h = new THREE.Mesh(new THREE.ConeGeometry(0.1, 0.5, 8), hm);
      h.position.set(0, s.head * 0.35, s.head * 0.85);
      h.rotation.x = -0.3;
      head.add(h);
    }
  }
  if (s.beard) {
    const b = ellipsoid(0.04, 0.12, 0.04, dark, 6);
    b.position.set(0, -s.head * 0.45, s.head * 0.5);
    head.add(b);
  }
  neckPivot.add(head);
  rig.head = neckPivot;

  // mane (lion / horse / zebra)
  if (s.mane) {
    const mm = mat(s.mane, 0.95);
    if (s.n === 'Lion') {
      const mane = ellipsoid(s.head * 0.9, s.head * 0.95, s.head * 0.7, mm, 12);
      mane.position.set(0, 0, -s.head * 0.15);
      head.add(mane);
      skull.position.z = s.head * 0.15;
    } else {
      const ridge = ellipsoid(0.04, neckLen * 0.5, 0.06, mm, 6);
      ridge.position.set(0, neckLen * 0.5, -0.06);
      neckPivot.add(ridge);
    }
  }

  // tail
  if (s.tail !== 'none') {
    const tailPivot = new THREE.Group();
    tailPivot.position.set(0, bodyY + s.bh * 0.15, -s.len * 0.48);
    const tl = { long: s.len * 0.55, tuft: s.len * 0.45, short: 0.14, bushy: s.len * 0.8 }[s.tail];
    const tr = s.tail === 'bushy' ? 0.07 : 0.025;
    const th = s.tail === 'bushy' ? 2.9 : s.tail === 'short' ? 2.3 : 1.8;
    const t = limb(tr * 1.3, tr, tl, body);
    t.rotation.x = th;
    const ex = -tl * Math.cos(th), ez = -tl * Math.sin(th);
    tailPivot.add(t);
    if (s.tail === 'tuft') {
      const tuft = ellipsoid(0.06, 0.09, 0.06, dark, 6);
      tuft.position.set(0, ex, ez);
      tailPivot.add(tuft);
    }
    if (s.tailTip) {
      const tip2 = ellipsoid(0.05, 0.05, 0.1, mat(s.tailTip), 6);
      tip2.position.set(0, ex, ez);
      tailPivot.add(tip2);
    }
    g.add(tailPivot);
    rig.tail = tailPivot;
  }
  g.userData.rig = rig;
  g.rig = rig;
  return g;
}

// ---------------------------------------------------------------------------
// Birds (20) - perched/ground form with folded wings, plus flying form
// ---------------------------------------------------------------------------
const BIRDS = [
  { n: 'Eagle', c: 0x4a3524, belly: 0xefe6d2, head: 0xf4f1ea, beak: 0xe0b020, s: 1.6, leg: 0.28, tail: 0.5, hook: true },
  { n: 'Hawk', c: 0x6b4a32, belly: 0xe4d6bd, beak: 0x3a3a3a, s: 1.2, leg: 0.22, tail: 0.5, hook: true },
  { n: 'Falcon', c: 0x6c6f78, belly: 0xe8e1d6, beak: 0x3a3a3a, s: 1.0, leg: 0.2, tail: 0.5, hook: true },
  { n: 'Owl', c: 0x8d7455, belly: 0xe2d4b8, beak: 0x3a3a3a, s: 1.1, leg: 0.15, tail: 0.25, round: true },
  { n: 'Parrot', c: 0x1f9d4a, belly: 0xe83a2a, beak: 0xe8e0c8, s: 1.0, leg: 0.15, tail: 0.7, hook: true, wingTip: 0x2860d8 },
  { n: 'Penguin', c: 0x16181c, belly: 0xffffff, beak: 0xe89a20, s: 1.3, leg: 0.05, tail: 0.1, upright: true },
  { n: 'Flamingo', c: 0xf08a9a, belly: 0xf6a5b2, beak: 0x2a2a2a, s: 1.4, leg: 0.9, tail: 0.2, longNeck: true },
  { n: 'Peacock', c: 0x1c7a8c, belly: 0x1a4a8c, beak: 0x777060, s: 1.5, leg: 0.3, tail: 0.9, crest: true, fan: true },
  { n: 'Swan', c: 0xfafafa, belly: 0xfafafa, beak: 0xf08a20, s: 1.5, leg: 0.06, tail: 0.3, longNeck: true },
  { n: 'Duck', c: 0x8b6a40, belly: 0xc9b99a, head: 0x1f7a4a, beak: 0xe8c020, s: 0.9, leg: 0.06, tail: 0.15, flatBill: true },
  { n: 'Goose', c: 0xb4a898, belly: 0xefe9de, beak: 0xe89020, s: 1.2, leg: 0.1, tail: 0.2, longNeck: true },
  { n: 'Sparrow', c: 0x8a6a48, belly: 0xd8cbb2, beak: 0x6a5a40, s: 0.5, leg: 0.08, tail: 0.3 },
  { n: 'Robin', c: 0x7a6a58, belly: 0xe2592c, beak: 0x3a3028, s: 0.55, leg: 0.1, tail: 0.3 },
  { n: 'Bluejay', c: 0x3a78d0, belly: 0xf0f0f0, beak: 0x1a1a1a, s: 0.65, leg: 0.1, tail: 0.4, crest: true },
  { n: 'Cardinal', c: 0xc41f1f, belly: 0xd42a2a, beak: 0xf08a50, s: 0.6, leg: 0.1, tail: 0.4, crest: true },
  { n: 'Crow', c: 0x15151a, belly: 0x1a1a20, beak: 0x0a0a0a, s: 0.9, leg: 0.15, tail: 0.4 },
  { n: 'Raven', c: 0x0f0f16, belly: 0x15151c, beak: 0x050505, s: 1.1, leg: 0.17, tail: 0.45 },
  { n: 'Seagull', c: 0xdedede, belly: 0xffffff, head: 0xffffff, beak: 0xf0b020, s: 1.0, leg: 0.14, tail: 0.3 },
  { n: 'Dove', c: 0xf6f6f2, belly: 0xffffff, beak: 0xe0a040, s: 0.85, leg: 0.1, tail: 0.4, dove: true },
  { n: 'Pigeon', c: 0x8d939c, belly: 0xb7bcc6, beak: 0x4a4a4a, s: 0.8, leg: 0.1, tail: 0.35, neckSheen: 0x3d8f7a },
];

function buildWing(len, chord, color, tip, parts = 3) {
  // wing hinged at shoulder: inner + outer segments (flex when flapping)
  const root = new THREE.Group();
  const m = mat(color, 0.8, { side: THREE.DoubleSide });
  const inner = ellipsoid(len * 0.5, 0.015, chord * 0.5, m, 8);
  inner.position.x = len * 0.5;
  root.add(inner);
  const outerPivot = new THREE.Group();
  outerPivot.position.x = len;
  const outer = ellipsoid(len * 0.45, 0.012, chord * 0.38, tip ? mat(tip, 0.8, { side: THREE.DoubleSide }) : m, 8);
  outer.position.x = len * 0.45;
  outerPivot.add(outer);
  root.add(outerPivot);
  return { root, outerPivot };
}

function buildBird(b, flying = false) {
  const g = new THREE.Group();
  const body = mat(b.c, 0.85);
  const belly = mat(b.belly ?? b.c, 0.85);
  const headMat = mat(b.head ?? b.c, 0.85);
  const beakMat = mat(b.beak, 0.5);
  const s = 0.32 * b.s;
  const legH = flying ? 0 : b.leg * b.s * 0.6;
  const upright = b.upright ? 0.9 : 0.25;
  const rig = { kind: 'bird', wings: [], head: null, tail: null };

  const torso = ellipsoid(s * 0.6, s * 0.55, s * 0.95, body);
  torso.rotation.x = -upright;
  torso.position.y = legH + s * 0.6;
  g.add(torso);
  const chest = ellipsoid(s * 0.5, s * 0.45, s * 0.7, belly);
  chest.position.set(0, legH + s * 0.5, s * 0.25);
  chest.rotation.x = -upright;
  g.add(chest);

  // neck + head
  const neckLen = b.longNeck ? s * 2.2 : s * 0.35;
  const headPivot = new THREE.Group();
  headPivot.position.set(0, legH + s * 0.85, s * 0.6);
  const neck = limb(s * 0.18, s * 0.14, neckLen, headMat);
  neck.rotation.x = b.longNeck ? Math.PI - 0.15 : Math.PI - 0.6;
  neck.position.y = 0;
  headPivot.add(neck);
  const headG = new THREE.Group();
  const nTop = neckLen * Math.cos(b.longNeck ? 0.15 : 0.6);
  headG.position.set(0, nTop * (b.longNeck ? 1 : 1), neckLen * Math.sin(b.longNeck ? 0.15 : 0.6));
  const hd = ellipsoid(s * 0.3, s * 0.28, s * 0.34, headMat, 10);
  headG.add(hd);
  const bl = b.flatBill ? s * 0.5 : b.hook ? s * 0.38 : s * 0.45;
  const beak = new THREE.Mesh(new THREE.ConeGeometry(s * (b.flatBill ? 0.2 : 0.14), bl, 6), beakMat);
  beak.rotation.x = Math.PI / 2;
  beak.position.set(0, -s * 0.03, s * 0.3 + bl * 0.5);
  if (b.flatBill) beak.scale.set(1.5, 0.6, 1);
  headG.add(beak);
  for (const sx of [-1, 1]) {
    const eye = ellipsoid(s * 0.05, s * 0.05, s * 0.05, mat(0x050505, 0.2), 6);
    eye.position.set(sx * s * 0.24, s * 0.08, s * 0.14);
    eye.castShadow = false;
    headG.add(eye);
    if (b.round) { // owl face discs
      const disc = ellipsoid(s * 0.17, s * 0.17, s * 0.04, mat(0xe9dcc0, 0.9), 8);
      disc.position.set(sx * s * 0.15, s * 0.05, s * 0.28);
      headG.add(disc);
    }
  }
  if (b.crest) {
    const cr = new THREE.Mesh(new THREE.ConeGeometry(s * 0.1, s * 0.4, 6), mat(b.c === 0x1c7a8c ? 0x2a8aa0 : b.c, 0.8));
    cr.position.set(0, s * 0.35, -s * 0.1);
    cr.rotation.x = -0.4;
    headG.add(cr);
  }
  headPivot.add(headG);
  g.add(headPivot);
  rig.head = headPivot;

  // tail
  const tailPivot = new THREE.Group();
  tailPivot.position.set(0, legH + s * 0.5, -s * 0.8);
  if (b.fan) {
    const fanM = mat(0x2a8f5a, 0.7, { side: THREE.DoubleSide });
    for (let i = -4; i <= 4; i++) {
      const f = ellipsoid(0.03, 0.01, s * 2.2, fanM, 6);
      f.position.set(i * 0.07, 0.1, -s * 1.8);
      f.rotation.y = i * 0.12;
      f.rotation.x = 0.35;
      const eyeSpot = ellipsoid(0.03, 0.012, 0.03, mat(0x1a3fa0), 6);
      eyeSpot.position.set(0, 0.012, -s * 1.6);
      f.add(eyeSpot);
      tailPivot.add(f);
    }
  } else {
    const t = ellipsoid(s * 0.35, 0.025, s * b.tail * 1.5 + 0.05, body, 8);
    t.position.set(0, 0, -s * b.tail * 0.8);
    t.rotation.x = 0.15;
    tailPivot.add(t);
  }
  g.add(tailPivot);
  rig.tail = tailPivot;

  // wings: tucked flush against the body on the ground, spread when flying
  const wl = s * 1.25;
  for (const sx of [-1, 1]) {
    if (!flying) {
      const folded = ellipsoid(s * 0.12, s * 0.38, s * 0.85, mat(b.wingTip ?? b.c, 0.8), 10);
      folded.position.set(sx * s * 0.52, legH + s * 0.62, -s * 0.1);
      folded.rotation.x = -upright;
      g.add(folded);
      continue;
    }
    const w = buildWing(wl, s * 1.1, b.c, b.wingTip ?? null);
    const pivot = new THREE.Group();
    pivot.position.set(sx * s * 0.5, legH + s * 0.75, 0);
    w.root.scale.x = sx;
    pivot.add(w.root);
    g.add(pivot);
    rig.wings.push({ pivot, outer: w.outerPivot, sx });
  }

  // legs
  if (!flying && legH > 0.03) {
    const lm = mat(b.beak === 0x3a3a3a ? 0x4a4a4a : b.beak, 0.7);
    for (const sx of [-1, 1]) {
      const leg = new THREE.Mesh(new THREE.CylinderGeometry(0.012, 0.015, legH, 5), lm);
      leg.position.set(sx * s * 0.28, legH / 2, 0.02);
      leg.castShadow = true;
      g.add(leg);
      const foot = new THREE.Mesh(new THREE.BoxGeometry(0.07, 0.01, 0.1), lm);
      foot.position.set(sx * s * 0.28, 0.005, 0.04);
      g.add(foot);
    }
  }
  g.userData.rig = rig;
  g.rig = rig;
  return g;
}

// ---------------------------------------------------------------------------
// Creeping things (10)
// ---------------------------------------------------------------------------
const CREEPERS = [
  { n: 'Snake', k: 'snake', c: 0x5d7a3a }, { n: 'Lizard', k: 'lizard', c: 0x6b8a3e },
  { n: 'Turtle', k: 'turtle', c: 0x6a5b34 }, { n: 'Frog', k: 'frog', c: 0x4aa03a },
  { n: 'Crocodile', k: 'croc', c: 0x4a5a30 }, { n: 'Alligator', k: 'croc', c: 0x3a4a2a },
  { n: 'Chameleon', k: 'lizard', c: 0x5ab04a }, { n: 'Gecko', k: 'lizard', c: 0xb9a86a },
  { n: 'Iguana', k: 'lizard', c: 0x6a9a3a }, { n: 'Snail', k: 'snail', c: 0xb8a074 },
];

function buildCreeper(c) {
  const g = new THREE.Group();
  const body = mat(c.c, 0.7);
  const belly = mat(new THREE.Color(c.c).lerp(new THREE.Color(0xe0d8a0), 0.5).getHex(), 0.8);
  const rig = { kind: 'creeper', legs: [], tail: null, head: null, segs: [] };
  const eye = (parent, x, y, z, r = 0.025) => {
    for (const sx of [-1, 1]) {
      const e = ellipsoid(r, r, r, mat(0x050505, 0.2), 6);
      e.position.set(sx * x, y, z);
      e.castShadow = false;
      parent.add(e);
    }
  };
  if (c.k === 'snake') {
    const n = 22;
    for (let i = 0; i < n; i++) {
      const r = 0.055 * (1 - Math.pow(i / n, 2.2)) + 0.012;
      const seg = ellipsoid(r, r, 0.07, i % 4 < 2 ? body : belly, 8);
      seg.position.set(Math.sin(i * 0.5) * 0.12, r, -i * 0.08);
      g.add(seg);
      rig.segs.push(seg);
    }
    const head = ellipsoid(0.055, 0.04, 0.085, body, 8);
    head.position.set(0, 0.05, 0.07);
    eye(head, 0.035, 0.02, 0.04, 0.012);
    g.add(head);
  } else if (c.k === 'turtle') {
    const shell = ellipsoid(0.32, 0.18, 0.42, body, 12);
    shell.position.y = 0.2;
    g.add(shell);
    const plate = ellipsoid(0.34, 0.06, 0.44, belly, 10);
    plate.position.y = 0.1;
    g.add(plate);
    const head = ellipsoid(0.07, 0.065, 0.1, belly, 8);
    head.position.set(0, 0.17, 0.5);
    eye(head, 0.045, 0.02, 0.06, 0.015);
    g.add(head);
    rig.head = head;
    [[-0.22, 0.25, 0], [0.22, 0.25, Math.PI], [-0.22, -0.25, Math.PI], [0.22, -0.25, 0]].forEach(([x, z, ph]) => {
      const l = limb(0.06, 0.05, 0.12, belly);
      l.position.set(x, 0.12, z);
      g.add(l);
      rig.legs.push({ p: l, ph });
    });
  } else if (c.k === 'frog') {
    const torso = ellipsoid(0.13, 0.11, 0.17, body, 10);
    torso.position.y = 0.14;
    g.add(torso);
    const head = ellipsoid(0.11, 0.07, 0.1, body, 10);
    head.position.set(0, 0.2, 0.13);
    g.add(head);
    eye(head, 0.07, 0.07, 0.03, 0.035);
    for (const sx of [-1, 1]) {
      const hind = ellipsoid(0.05, 0.1, 0.13, body, 8);
      hind.position.set(sx * 0.14, 0.1, -0.08);
      g.add(hind);
    }
  } else if (c.k === 'snail') {
    const foot = ellipsoid(0.07, 0.05, 0.22, belly, 8);
    foot.position.y = 0.05;
    g.add(foot);
    const shell = new THREE.Mesh(new THREE.TorusKnotGeometry(0.07, 0.04, 40, 8, 2, 3), mat(0x8a6a3a, 0.6));
    shell.position.set(0, 0.17, -0.05);
    shell.rotation.y = Math.PI / 2;
    g.add(shell);
    for (const sx of [-1, 1]) {
      const st = limb(0.008, 0.008, 0.1, belly);
      st.position.set(sx * 0.03, 0.12, 0.2);
      st.rotation.x = Math.PI;
      g.add(st);
    }
  } else {
    // lizard / crocodile
    const croc = c.k === 'croc';
    const L = croc ? 2.0 : 0.5;
    const R = croc ? 0.2 : 0.06;
    const torso = ellipsoid(R, R * 0.8, L * 0.32, body, 10);
    torso.position.y = R * 1.1;
    g.add(torso);
    const head = ellipsoid(R * 0.8, R * 0.55, L * (croc ? 0.2 : 0.12), body, 10);
    head.position.set(0, R * 1.0, L * (croc ? 0.45 : 0.4));
    eye(head, R * 0.55, R * 0.45, L * 0.04, croc ? 0.04 : 0.018);
    g.add(head);
    const tail = new THREE.Group();
    tail.position.set(0, R, -L * 0.3);
    const tl = limb(R * 0.7, R * 0.05, L * 0.7, body);
    tl.rotation.x = Math.PI / 2 + 0.05;
    tail.add(tl);
    g.add(tail);
    rig.tail = tail;
    [[-1, 0.2, 0], [1, 0.2, Math.PI], [-1, -0.2, Math.PI], [1, -0.2, 0]].forEach(([sx, z, ph]) => {
      const l = limb(R * 0.35, R * 0.22, R * 1.2, body);
      l.position.set(sx * R * 1.0, R * 1.1, z * L);
      l.rotation.z = sx * 0.9;
      g.add(l);
      rig.legs.push({ p: l, ph, sx });
    });
    if (croc) {
      const ridge = new THREE.Mesh(new THREE.ConeGeometry(0.03, 0.06, 4), mat(0x2a3a1e));
      for (let i = 0; i < 8; i++) {
        const r = ridge.clone();
        r.position.set(0, R * 1.85, -0.5 + i * 0.18);
        g.add(r);
      }
    }
  }
  g.userData.rig = rig;
  g.rig = rig;
  return g;
}

// ---------------------------------------------------------------------------
// Public builders
// ---------------------------------------------------------------------------
export const FAUNA_NAMES = [...MAMMALS.map(m => m.n), ...BIRDS.map(b => b.n), ...CREEPERS.map(c => c.n)];

/** index in [0,60): 0-29 mammals, 30-49 birds, 50-59 creeping things */
export function createFaunaByIndex(index, { scale = 1 } = {}) {
  const i = ((index % 60) + 60) % 60;
  let g;
  if (i < 30) g = buildMammal(MAMMALS[i]);
  else if (i < 50) g = buildBird(BIRDS[i - 30], false);
  else g = buildCreeper(CREEPERS[i - 50]);
  g.name = FAUNA_NAMES[i];
  g.scale.setScalar(scale);
  g.rig.phase = Math.random() * 6.28;
  g.rig.baseScale = scale;
  return g;
}

export function createRam(opts = {}) {
  const g = buildMammal({ ...MAMMALS[7], n: 'Ram', curl: true, horns: true, len: 1.2, bh: 0.62, leg: 0.5, head: 0.28, c: 0xe2dccb });
  g.name = 'Ram';
  g.rig.phase = Math.random() * 6.28;
  if (opts.scale) g.scale.setScalar(opts.scale);
  return g;
}

export function createFaunaByName(name, opts) {
  const idx = FAUNA_NAMES.findIndex(n => n.toLowerCase() === String(name).toLowerCase());
  return createFaunaByIndex(idx < 0 ? 0 : idx, opts);
}

export function createDoveMesh(flying = false) {
  const g = buildBird(BIRDS.find(b => b.n === 'Dove'), flying);
  g.name = 'Dove';
  return g;
}

/** Flying silhouette with true flapping wings. */
export function createFlyingBird(index = 0) {
  const pool = [BIRDS[0], BIRDS[2], BIRDS[17], BIRDS[18], BIRDS[15], BIRDS[8], BIRDS[10]];
  const spec = pool[index % pool.length];
  const g = buildBird(spec, true);
  g.rig.phase = Math.random() * 6.28;
  g.rig.flapSpeed = 5 + Math.random() * 3;
  return g;
}

/** Fish, dolphin or whale. style: 'fish' | 'dolphin' | 'whale' */
export function createSeaCreature(style = 'fish', palette = null) {
  const g = new THREE.Group();
  const rig = { kind: 'fish', tail: null, body: null, fins: [] };
  if (style === 'fish') {
    const pals = palette ? [palette] : [
      [0xe2672a, 0xf6c28b], [0x2f7ec2, 0xd6e8f2], [0xd6b238, 0xf6efc0], [0x6a8a62, 0xd8dfc8], [0xb9c7d2, 0xffffff], [0xc23a46, 0xf3b8a8],
    ];
    const [top, bot] = pals[Math.floor(Math.random() * pals.length)];
    const geo = new THREE.SphereGeometry(1, 16, 12);
    const pos = geo.attributes.position;
    const cols = new Float32Array(pos.count * 3);
    const ct = new THREE.Color(top), cb = new THREE.Color(bot), c = new THREE.Color();
    for (let i = 0; i < pos.count; i++) {
      const y = pos.getY(i);
      c.copy(cb).lerp(ct, THREE.MathUtils.smoothstep(y, -0.3, 0.5));
      cols[i * 3] = c.r; cols[i * 3 + 1] = c.g; cols[i * 3 + 2] = c.b;
    }
    geo.setAttribute('color', new THREE.BufferAttribute(cols, 3));
    const bm = new THREE.MeshStandardMaterial({ vertexColors: true, roughness: 0.35, metalness: 0.25 });
    const body = new THREE.Mesh(geo, bm);
    body.scale.set(0.11, 0.16, 0.4);
    g.add(body);
    rig.body = body;
    const finM = new THREE.MeshStandardMaterial({ color: top, roughness: 0.5, side: THREE.DoubleSide, transparent: true, opacity: 0.88 });
    const tail = new THREE.Group();
    tail.position.z = -0.36;
    const tailGeo = new THREE.BufferGeometry();
    tailGeo.setAttribute('position', new THREE.BufferAttribute(new Float32Array([0, 0, 0, 0, 0.17, -0.2, 0, -0.17, -0.2, 0, 0.05, -0.1, 0, -0.05, -0.1, 0, 0, -0.14]), 3));
    tailGeo.setIndex([0, 1, 5, 0, 5, 2]);
    tailGeo.computeVertexNormals();
    tail.add(new THREE.Mesh(tailGeo, finM));
    g.add(tail);
    rig.tail = tail;
    const dorsal = new THREE.Mesh(new THREE.ConeGeometry(0.1, 0.22, 3), finM);
    dorsal.scale.set(0.2, 1, 1.6);
    dorsal.position.set(0, 0.17, -0.02);
    dorsal.rotation.x = -0.35;
    g.add(dorsal);
    for (const sx of [-1, 1]) {
      const pf = new THREE.Mesh(new THREE.ConeGeometry(0.06, 0.16, 3), finM);
      pf.position.set(sx * 0.1, -0.05, 0.1);
      pf.rotation.set(Math.PI / 2 + 0.4, 0, sx * 0.9);
      g.add(pf);
      rig.fins.push(pf);
      const eye = ellipsoid(0.03, 0.03, 0.03, mat(0x050505, 0.1), 6);
      eye.position.set(sx * 0.085, 0.03, 0.27);
      eye.castShadow = false;
      g.add(eye);
    }
  } else {
    const whale = style === 'whale';
    const topC = whale ? 0x38485a : 0x6d8296, botC = whale ? 0xcfd6dc : 0xe6ecf0;
    const geo = new THREE.SphereGeometry(1, 20, 14);
    const pos = geo.attributes.position;
    const cols = new Float32Array(pos.count * 3);
    const ct = new THREE.Color(topC), cb = new THREE.Color(botC), c = new THREE.Color();
    for (let i = 0; i < pos.count; i++) {
      c.copy(cb).lerp(ct, THREE.MathUtils.smoothstep(pos.getY(i), -0.2, 0.35));
      cols[i * 3] = c.r; cols[i * 3 + 1] = c.g; cols[i * 3 + 2] = c.b;
    }
    geo.setAttribute('color', new THREE.BufferAttribute(cols, 3));
    const bm = new THREE.MeshStandardMaterial({ vertexColors: true, roughness: 0.45 });
    const L = whale ? 4.5 : 1.0;
    const body = new THREE.Mesh(geo, bm);
    body.scale.set(L * 0.2, L * 0.2, L * 0.5);
    g.add(body);
    rig.body = body;
    const snout = ellipsoid(L * 0.07, L * 0.06, L * (whale ? 0.12 : 0.2), bm, 10);
    snout.position.set(0, -L * 0.03, L * (whale ? 0.5 : 0.55));
    if (!whale) g.add(snout);
    const flukeM = new THREE.MeshStandardMaterial({ color: topC, roughness: 0.5, side: THREE.DoubleSide });
    const tail = new THREE.Group();
    tail.position.z = -L * 0.48;
    const stock = ellipsoid(L * 0.07, L * 0.07, L * 0.2, bm, 8);
    stock.position.z = -L * 0.1;
    tail.add(stock);
    const fl = new THREE.Mesh(new THREE.ConeGeometry(L * 0.22, L * 0.1, 3), flukeM);
    fl.rotation.set(Math.PI / 2, 0, Math.PI);
    fl.scale.set(1.7, 1, 0.12);
    fl.position.z = -L * 0.3;
    tail.add(fl);
    g.add(tail);
    rig.tail = tail;
    const dorsal = new THREE.Mesh(new THREE.ConeGeometry(L * 0.07, L * 0.18, 4), flukeM);
    dorsal.scale.set(0.3, 1, 1);
    dorsal.position.set(0, L * 0.22, -L * 0.1);
    dorsal.rotation.x = -0.5;
    if (!whale) g.add(dorsal);
    for (const sx of [-1, 1]) {
      const fin = new THREE.Mesh(new THREE.ConeGeometry(L * 0.05, L * 0.28, 3), flukeM);
      fin.scale.set(0.3, 1, 1.4);
      fin.position.set(sx * L * 0.18, -L * 0.08, L * 0.18);
      fin.rotation.set(0.2, 0, sx * 1.1);
      g.add(fin);
    }
    for (const sx of [-1, 1]) {
      const eye = ellipsoid(L * 0.015, L * 0.015, L * 0.015, mat(0x050505, 0.1), 6);
      eye.position.set(sx * L * 0.17, L * 0.02, L * (whale ? 0.35 : 0.4));
      eye.castShadow = false;
      g.add(eye);
    }
  }
  g.userData.rig = rig;
  g.rig = rig;
  return g;
}

// ---------------------------------------------------------------------------
// Animation
// ---------------------------------------------------------------------------
/** time: seconds; moving: 0..1 (walk intensity). Safe to call on any fauna group. */
export function animateFauna(group, time, moving = 0) {
  const rig = group.rig || (group.userData && group.userData.rig);
  if (!rig) return;
  const t = time + (rig.phase || 0);
  if (rig.kind === 'quad' || rig.kind === 'creeper') {
    const sw = Math.sin(t * 7) * 0.55 * moving;
    rig.legs.forEach(l => {
      const target = Math.sin(t * 7 + l.ph) * 0.55 * moving;
      l.p.rotation.x += (target - l.p.rotation.x) * 0.5;
    });
    if (rig.tail) rig.tail.rotation.y = Math.sin(t * 2.2) * 0.35;
    if (rig.head && rig.kind === 'quad') rig.head.rotation.z = Math.sin(t * 0.9) * 0.05 + sw * 0.05;
    if (rig.trunk) rig.trunk.rotation.x = -0.25 + Math.sin(t * 1.3) * 0.12;
    if (rig.segs && rig.segs.length) {
      rig.segs.forEach((s, i) => { s.position.x = Math.sin(i * 0.5 - t * (2 + moving * 4)) * 0.12; });
    }
  } else if (rig.kind === 'bird') {
    if (rig.head) rig.head.rotation.x = Math.sin(t * 3.0) * 0.08 * (0.3 + moving);
    if (rig.tail) rig.tail.rotation.x = Math.sin(t * 1.4) * 0.05;
  }
}

/** Drives a flying bird created via createFlyingBird. */
export function animateFlight(group, time) {
  const rig = group.rig || group.userData.rig;
  const f = Math.sin(time * (rig.flapSpeed || 6) + (rig.phase || 0));
  rig.wings.forEach(w => {
    w.pivot.rotation.z = w.sx * f * 0.75;
    w.outer.rotation.z = w.sx * f * 0.45;
  });
  if (rig.tail) rig.tail.rotation.x = Math.sin(time * 1.5) * 0.1;
}

/** Wings swing in a loose flap for hovering/flying doves etc. */
export function animateSeaCreature(group, time, phase = 0, speed = 6) {
  const rig = group.rig || group.userData.rig;
  if (!rig) return;
  if (rig.tail) rig.tail.rotation.y = Math.sin(time * speed + phase) * 0.4;
  if (rig.body) rig.body.rotation.y = Math.sin(time * speed + phase + 1.2) * 0.06;
  rig.fins.forEach((f, i) => { f.rotation.y = Math.sin(time * 2 + i) * 0.2; });
}

// ---------------------------------------------------------------------------
// Water: standard PBR material displaced + shaded on the GPU
// ---------------------------------------------------------------------------
export function createWaterMaterial({ color = 0x0c4a6e, opacity = 0.7, amplitude = 0.22, frequency = 0.05, speed = 1.0, roughness = 0.12, metalness = 0.25 } = {}) {
  const m = new THREE.MeshStandardMaterial({ color, roughness, metalness, transparent: true, opacity });
  const uniforms = { uTime: { value: 0 }, uAmp: { value: amplitude }, uFreq: { value: frequency }, uSpeed: { value: speed } };
  m.userData.water = uniforms;
  m.onBeforeCompile = (shader) => {
    Object.assign(shader.uniforms, uniforms);
    shader.vertexShader = shader.vertexShader
      .replace('#include <common>', `#include <common>
        uniform float uTime; uniform float uAmp; uniform float uFreq; uniform float uSpeed;
        varying float vWaveH; varying vec3 vWorldPosW;
        float waveH(vec2 p){
          float t = uTime * uSpeed;
          return (sin(p.x*uFreq + t*1.2) * cos(p.y*uFreq*0.9 + t) * 0.6
                + sin(p.x*uFreq*2.3 - t*1.7 + p.y*uFreq*1.1) * 0.25
                + sin((p.x+p.y)*uFreq*4.1 + t*2.6) * 0.10) * uAmp;
        }`)
      .replace('#include <beginnormal_vertex>', `
        float e = 0.6;
        float hC = waveH(position.xz);
        float hX = waveH(position.xz + vec2(e,0.0));
        float hZ = waveH(position.xz + vec2(0.0,e));
        vec3 objectNormal = normalize(vec3(-(hX-hC)/e, 1.0, -(hZ-hC)/e));
        #ifdef USE_TANGENT
          vec3 objectTangent = vec3( tangent.xyz );
        #endif`)
      .replace('#include <begin_vertex>', `
        vec3 transformed = vec3(position);
        transformed.y += hC;
        vWaveH = hC / max(uAmp, 0.0001);`);
    shader.fragmentShader = shader.fragmentShader
      .replace('#include <common>', `#include <common>
        varying float vWaveH;`)
      .replace('#include <dithering_fragment>', `
        float fres = pow(1.0 - clamp(dot(normalize(vViewPosition), normal), 0.0, 1.0), 3.0);
        gl_FragColor.rgb += fres * vec3(0.35, 0.5, 0.62) * 0.55;
        gl_FragColor.rgb = mix(gl_FragColor.rgb, vec3(0.88, 0.95, 1.0), smoothstep(0.55, 1.0, vWaveH) * 0.35);
        gl_FragColor.a = clamp(gl_FragColor.a + fres * 0.25, 0.0, 1.0);
        #include <dithering_fragment>`);
  };
  return m;
}

export function updateWaterMaterial(material, time) {
  if (material && material.userData.water) material.userData.water.uTime.value = time;
}

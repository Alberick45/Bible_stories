import * as THREE from 'three';

// Collectible quest props. Each returns a Group with userData.collected=false.

function beam(color) {
  const m = new THREE.Mesh(
    new THREE.CylinderGeometry(0.12, 0.2, 5, 10, 1, true),
    new THREE.MeshBasicMaterial({ color, transparent: true, opacity: 0.22, depthWrite: false, side: THREE.DoubleSide })
  );
  m.position.y = 2.6;
  return m;
}

/** A smooth sacred stone with a warm glow (Bethel pillow stones). */
export function createGlowStone() {
  const g = new THREE.Group();
  const geo = new THREE.DodecahedronGeometry(0.42, 1);
  const p = geo.attributes.position;
  for (let i = 0; i < p.count; i++) {
    const s = 1 + Math.sin(i * 12.9898) * 0.08;
    p.setXYZ(i, p.getX(i) * s * 1.25, p.getY(i) * s * 0.8, p.getZ(i) * s);
  }
  geo.computeVertexNormals();
  const stone = new THREE.Mesh(geo, new THREE.MeshStandardMaterial({ color: 0x8c8575, emissive: 0xffb347, emissiveIntensity: 0.45, roughness: 0.8 }));
  stone.position.y = 0.45;
  stone.castShadow = true;
  g.add(stone, beam(0xffd27a));
  g.userData = { collected: false, bob: stone, kind: 'stone' };
  return g;
}

/** A bound bundle of wood for the altar (Moriah). */
export function createWoodBundle() {
  const g = new THREE.Group();
  const bark = new THREE.MeshStandardMaterial({ color: 0x6b4a2b, emissive: 0xff9a3c, emissiveIntensity: 0.18, roughness: 0.9 });
  const bundle = new THREE.Group();
  for (let i = 0; i < 6; i++) {
    const log = new THREE.Mesh(new THREE.CylinderGeometry(0.07, 0.08, 1.1, 7), bark);
    log.rotation.z = Math.PI / 2;
    log.position.set(0, ((i % 3) - 1) * 0.15, (Math.floor(i / 3) - 0.5) * 0.17);
    log.castShadow = true;
    bundle.add(log);
  }
  const rope = new THREE.Mesh(new THREE.TorusGeometry(0.22, 0.02, 6, 14), new THREE.MeshStandardMaterial({ color: 0xc8a96a, roughness: 0.9 }));
  rope.rotation.y = Math.PI / 2;
  bundle.add(rope);
  bundle.position.y = 0.4;
  g.add(bundle, beam(0xffc26b));
  g.userData = { collected: false, bob: bundle, kind: 'wood' };
  return g;
}

/** A woven basket of the fruit of the ground (Cain's offering, Genesis 4:3). */
export function createFruitBasket() {
  const g = new THREE.Group();
  const basket = new THREE.Group();
  const wicker = new THREE.Mesh(
    new THREE.CylinderGeometry(0.42, 0.3, 0.32, 12, 1, true),
    new THREE.MeshStandardMaterial({ color: 0xa8793f, roughness: 0.95, side: THREE.DoubleSide })
  );
  wicker.position.y = 0.16;
  basket.add(wicker);
  const fruitMats = [0xc0392b, 0xe67e22, 0x8e44ad, 0x6ab04c].map(c => new THREE.MeshStandardMaterial({ color: c, emissive: c, emissiveIntensity: 0.12, roughness: 0.5 }));
  for (let i = 0; i < 9; i++) {
    const f = new THREE.Mesh(new THREE.SphereGeometry(0.1, 8, 6), fruitMats[i % 4]);
    const a = (i / 9) * Math.PI * 2;
    const r = i < 6 ? 0.22 : 0.05;
    f.position.set(Math.cos(a) * r, 0.32 + (i < 6 ? 0 : 0.1), Math.sin(a) * r);
    basket.add(f);
  }
  basket.position.y = 0.4;
  g.add(basket, beam(0xe9b96e));
  g.userData = { collected: false, bob: basket, kind: 'fruit' };
  return g;
}

export function animateCollectibles(list, time) {
  if (!list) return;
  list.forEach((c, i) => {
    if (c.userData.collected) return;
    c.userData.bob.position.y = 0.45 + Math.sin(time * 2 + i) * 0.1;
    c.userData.bob.rotation.y = time * 0.8 + i;
  });
}

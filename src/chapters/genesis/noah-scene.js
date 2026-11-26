import * as THREE from 'three';
import { gsap } from 'gsap';
import { GrassField, TreeGroup, CharacterModel, PostProcessingManager } from '../../models/index.js';
import { SpatialHash2D, resolveCircleCollisions } from '../../utils/collision.js';
import { createSeededRandom } from '../../utils/seededRandom.js';
import { placeQuestCreatures } from '../../utils/questPlacement.js';
import { isDebugMode, updateDebugOverlay, createColliderDebugGroup, createCreatureDebugMarkers } from '../../utils/debug.js';
import { stormAudio } from '../../audio/StormSoundEngine.js';

export class NoahScene {
  constructor(container) {
    this.container = container;
    this.width = window.innerWidth;
    this.height = window.innerHeight;
    
    this.clock = new THREE.Clock();
    this.movementEnabled = false;
    this.keys = {};
    
    this.joystickVector = new THREE.Vector2(0, 0);
    
    this.yaw = Math.PI;
    this.pitch = 0.28;
    this.targetYaw = Math.PI;
    this.targetPitch = 0.28;
    
    // Zoom control
    this.zoomLevel = 1.0;
    this.baseFov = 55;
    this.touchPinchDist = null;

    // Camera mode ('thirdPerson' or 'firstPerson')
    this.cameraMode = 'thirdPerson';
    
    this.isDragging = false;
    this.lastMouseX = 0;
    this.lastMouseY = 0;
    
    this.rainActive = false;
    this.waterRising = false;
    this.waterHeight = -6.0;
    this.lightningTimer = null;
    this.arkAtArarat = false;
    
    this.init();
  }
  
  init() {
    this.renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' });
    this.renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    this.renderer.setSize(this.width, this.height);
    this.renderer.shadowMap.enabled = true;
    this.renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    this.container.appendChild(this.renderer.domElement);
    
    this.scene = new THREE.Scene();
    
    // Clear and bright overcast sky
    this.scene.background = new THREE.Color(0xdce5ed); 
    this.scene.fog = new THREE.FogExp2(0xdce5ed, 0.0018);
    
    this.camera = new THREE.PerspectiveCamera(55, this.width / this.height, 0.08, 1200);
    this.camera.position.set(-16, 4.0, 24);
    
    this.hemiLight = new THREE.HemisphereLight(0xffffff, 0x5a7082, 1.45);
    this.scene.add(this.hemiLight);
    
    this.sunLight = new THREE.DirectionalLight(0xfff5ea, 1.6);
    this.sunLight.position.set(40, 120, 50);
    this.sunLight.castShadow = true;
    this.sunLight.shadow.mapSize.width = 1024;
    this.sunLight.shadow.mapSize.height = 1024;
    this.scene.add(this.sunLight);
    
    this.lightningLight = new THREE.DirectionalLight(0xdcf2ff, 0.0);
    this.lightningLight.position.set(-20, 150, 40);
    this.scene.add(this.lightningLight);
    
    // Dry Valley Terrain with central basin and a towering peak representing Ararat
    const groundGeo = new THREE.PlaneGeometry(450, 450, 60, 60);
    groundGeo.rotateX(-Math.PI / 2);
    
    const posAttr = groundGeo.attributes.position;
    for (let i = 0; i < posAttr.count; i++) {
      const x = posAttr.getX(i);
      const z = posAttr.getZ(i);
      posAttr.setY(i, this.getTerrainHeight(x, z));
    }
    groundGeo.computeVertexNormals();
    
    this.groundMat = new THREE.MeshStandardMaterial({
      color: 0x4e493b,
      roughness: 0.95,
      metalness: 0.0,
      flatShading: true
    });
    this.ground = new THREE.Mesh(groundGeo, this.groundMat);
    this.ground.receiveShadow = true;
    this.scene.add(this.ground);
    
    // --- TALL MOUNTAINS & HILLSIDE TREES ---
    // Spawn tall mountains at the edges of the valley
    const mountainMat = new THREE.MeshStandardMaterial({ color: 0x5a554a, roughness: 0.9, flatShading: true });
    this.mountains = new THREE.Group();
    
    const mountainOffsets = [
      { x: -90, z: -80, r: 24, h: 28 },
      { x: 95, z: -95, r: 28, h: 32 },
      { x: 100, z: 90, r: 26, h: 30 },
      { x: -110, z: 95, r: 30, h: 35 }
    ];
    
    mountainOffsets.forEach(m => {
      const cone = new THREE.Mesh(new THREE.ConeGeometry(m.r, m.h, 5), mountainMat);
      cone.position.set(m.x, this.getTerrainHeight(m.x, m.z) + m.h/2 - 5, m.z);
      cone.castShadow = true;
      cone.receiveShadow = true;
      this.mountains.add(cone);
    });
    this.scene.add(this.mountains);
    
    // Sparsely place trees strictly on the far hillsides (keeping center valley bare)
    const leavesMat = new THREE.MeshStandardMaterial({ color: 0x2e5c1e, roughness: 0.9, flatShading: true });
    const woodMat = new THREE.MeshStandardMaterial({ color: 0x3d2c1e, roughness: 0.9, flatShading: true });
    this.hillsideTrees = new THREE.Group();
    
    for (let j = 0; j < 25; j++) {
      const tree = new THREE.Group();
      const trunk = new THREE.Mesh(new THREE.CylinderGeometry(0.15, 0.22, 2.5, 5), woodMat);
      trunk.position.y = 1.25;
      trunk.castShadow = true;
      
      const leaves = new THREE.Mesh(new THREE.DodecahedronGeometry(1.0, 1), leavesMat);
      leaves.position.y = 2.5;
      leaves.castShadow = true;
      tree.add(trunk, leaves);
      
      const angle = (j / 25) * Math.PI * 2;
      const radius = 65 + Math.random() * 40;
      const tx = Math.cos(angle) * radius;
      const tz = Math.sin(angle) * radius;
      tree.position.set(tx, this.getTerrainHeight(tx, tz), tz);
      this.hillsideTrees.add(tree);
    }
    this.scene.add(this.hillsideTrees);
    
    // --- WICKED CITY ---
    this.cityGroup = new THREE.Group();
    const stoneMat = new THREE.MeshStandardMaterial({ color: 0x6e6a62, roughness: 0.9, flatShading: true });
    const strawMat = new THREE.MeshStandardMaterial({ color: 0xd8c39e, roughness: 0.95, flatShading: true });
    
    for (let i = 0; i < 3; i++) {
      const tower = new THREE.Group();
      const body = new THREE.Mesh(new THREE.CylinderGeometry(2.4, 2.8, 6.5 + i*1.8, 5), stoneMat);
      body.position.y = (6.5 + i*1.8) / 2;
      body.castShadow = true;
      body.receiveShadow = true;
      
      const roof = new THREE.Mesh(new THREE.ConeGeometry(3.2, 3.0, 5), strawMat);
      roof.position.y = 6.5 + i*1.8 + 1.5;
      tower.add(body, roof);
      
      tower.position.set(-18 - i*6, this.getTerrainHeight(-18 - i*6, -8) - 0.2, -8 + (i%2)*4);
      this.cityGroup.add(tower);
    }
    
    const table = new THREE.Mesh(new THREE.BoxGeometry(2.2, 0.9, 1.4), woodMat);
    table.position.set(-11, 0.45, -2);
    table.castShadow = true;
    this.cityGroup.add(table);
    
    const stool1 = new THREE.Mesh(new THREE.CylinderGeometry(0.3, 0.3, 0.5, 5), woodMat);
    stool1.position.set(-11, 0.25, -1.2);
    const stool2 = stool1.clone();
    stool2.position.set(-11, 0.25, -2.8);
    this.cityGroup.add(stool1, stool2);
    
    this.scene.add(this.cityGroup);
    
    // --- WICKED CITIZENS ---
    this.wickedGroup = new THREE.Group();
    this.wickedCharacters = [];
    
    this.wickedDrinkerCharacter = new CharacterModel({ name: 'WickedDrinker', character: 'man1', gender: 'male', clothesColor: 0x6b487a });
    this.wickedDrinker = this.wickedDrinkerCharacter.group;
    this.wickedDrinker.position.set(-11, this.getTerrainHeight(-11, -0.2), -0.2);
    this.wickedDrinker.lookAt(-11, this.wickedDrinker.position.y, -2.0);
    this.wickedGroup.add(this.wickedDrinker);
    this.wickedCharacters.push(this.wickedDrinkerCharacter);
    
    this.wickedFighter1Character = new CharacterModel({ name: 'WickedFighter1', character: 'man2', gender: 'male', clothesColor: 0xa34b4b });
    this.wickedFighter1 = this.wickedFighter1Character.group;
    this.wickedFighter1.position.set(-9.5, this.getTerrainHeight(-9.5, -4), -4);
    this.wickedCharacters.push(this.wickedFighter1Character);
    
    this.wickedFighter2Character = new CharacterModel({ name: 'WickedFighter2', character: 'megan_black', gender: 'female', clothesColor: 0x4ba397 });
    this.wickedFighter2 = this.wickedFighter2Character.group;
    this.wickedFighter2.position.set(-8.5, this.getTerrainHeight(-8.5, -3.8), -3.8);
    this.wickedCharacters.push(this.wickedFighter2Character);
    
    this.wickedFighter1.lookAt(this.wickedFighter2.position.x, this.wickedFighter1.position.y, this.wickedFighter2.position.z);
    this.wickedFighter2.lookAt(this.wickedFighter1.position.x, this.wickedFighter2.position.y, this.wickedFighter1.position.z);
    
    this.wickedGroup.add(this.wickedFighter1, this.wickedFighter2);
    this.scene.add(this.wickedGroup);
    
    // --- NOAH'S FAMILY HOUSE ---
    this.houseGroup = new THREE.Group();
    const houseWall = new THREE.Mesh(new THREE.BoxGeometry(3.5, 2.5, 3.5), woodMat);
    houseWall.position.y = 1.25;
    houseWall.castShadow = true;
    houseWall.receiveShadow = true;
    
    const houseRoof = new THREE.Mesh(new THREE.ConeGeometry(2.8, 1.8, 4), strawMat);
    houseRoof.position.y = 2.5 + 0.9;
    houseRoof.rotation.y = Math.PI / 4;
    houseRoof.castShadow = true;
    
    this.houseGroup.add(houseWall, houseRoof);
    this.houseGroup.position.set(18.0, this.getTerrainHeight(18.0, 12.0), 12.0);
    this.scene.add(this.houseGroup);
    
    // --- NOAH'S ARK (TIMELAPSE & ENHANCED MODEL) ---
    this.arkGroup = new THREE.Group();
    const arkWoodMat = new THREE.MeshStandardMaterial({ color: 0x2a1a0d, roughness: 0.95, flatShading: true });
    const arkRampMat = new THREE.MeshStandardMaterial({ color: 0x3d2c1e, roughness: 0.9 });
    
    // 1. Finished Hull with detailed structural window rows and columns
    const hullWidth = 14;
    const hullHeight = 5.2;
    const hullLength = 32;
    
    this.arkHull = new THREE.Mesh(new THREE.BoxGeometry(hullWidth, hullHeight, hullLength), arkWoodMat);
    this.arkHull.position.y = hullHeight / 2;
    this.arkHull.castShadow = true;
    this.arkHull.receiveShadow = true;
    this.arkHull.visible = false;
    this.arkGroup.add(this.arkHull);
    
    // Add upper-deck windows (recessed black boxes)
    const windowGroup = new THREE.Group();
    const windowMat = new THREE.MeshBasicMaterial({ color: 0x050505 });
    for (let side = -1; side <= 1; side += 2) {
      for (let w = 0; w < 6; w++) {
        const win = new THREE.Mesh(new THREE.BoxGeometry(0.12, 0.45, 0.45), windowMat);
        win.position.set(side * (hullWidth/2 + 0.05), hullHeight - 0.8, -10 + w * 4.0);
        windowGroup.add(win);
      }
    }
    
    // Add structural wooden support beams along the hull
    const beamGroup = new THREE.Group();
    for (let b = 0; b < 8; b++) {
      const beamL = new THREE.Mesh(new THREE.BoxGeometry(0.2, hullHeight, 0.35), arkRampMat);
      beamL.position.set(-hullWidth/2 - 0.05, hullHeight/2, -14.0 + b * 4.0);
      const beamR = beamL.clone();
      beamR.position.x = hullWidth/2 + 0.05;
      beamGroup.add(beamL, beamR);
    }
    
    this.arkHull.add(windowGroup);
    this.arkHull.add(beamGroup);
    
    this.arkRoof = new THREE.Mesh(new THREE.BoxGeometry(hullWidth - 1.2, 1.2, hullLength - 2.5), arkWoodMat);
    this.arkRoof.position.y = hullHeight + 0.6;
    this.arkRoof.visible = false;
    this.arkGroup.add(this.arkRoof);
    
    // Side Door
    this.doorGroup = new THREE.Group();
    const door = new THREE.Mesh(new THREE.BoxGeometry(0.1, 3.2, 2.8), arkRampMat);
    door.position.y = 1.6;
    door.castShadow = true;
    this.doorGroup.add(door);
    this.doorGroup.position.set(hullWidth / 2 + 0.05, 0.05, 0.0);
    this.doorGroup.rotation.y = -Math.PI / 2.0; // Open by default
    this.doorGroup.visible = false;
    this.arkGroup.add(this.doorGroup);
    
    // Ramp
    this.ramp = new THREE.Mesh(new THREE.BoxGeometry(4.5, 0.12, 2.6), arkRampMat);
    this.ramp.position.set(hullWidth / 2 + 2.0, 0.82, 0);
    this.ramp.rotation.z = -0.32;
    this.ramp.receiveShadow = true;
    this.ramp.visible = false;
    this.arkGroup.add(this.ramp);
    
    // 2. Skeleton / Scaffolding State
    this.arkSkeleton = new THREE.Group();
    
    for (let i = 0; i < 6; i++) {
      const log = new THREE.Mesh(new THREE.CylinderGeometry(0.2, 0.2, 2.8, 6), woodMat);
      log.rotation.z = Math.PI / 2;
      log.position.set(-5.0 + (i%3)*1.0, 0.2, -6.0 - Math.floor(i/3)*0.6);
      this.arkSkeleton.add(log);
    }
    
    for (let r = 0; r < 8; r++) {
      const zOffset = -14.0 + r * 4.0;
      const ribL = new THREE.Mesh(new THREE.BoxGeometry(0.3, 5.0, 0.3), woodMat);
      ribL.position.set(-6.5, 2.5, zOffset);
      const ribR = new THREE.Mesh(new THREE.BoxGeometry(0.3, 5.0, 0.3), woodMat);
      ribR.position.set(6.5, 2.5, zOffset);
      const ribT = new THREE.Mesh(new THREE.BoxGeometry(13.3, 0.3, 0.3), woodMat);
      ribT.position.set(0, 5.0, zOffset);
      this.arkSkeleton.add(ribL, ribR, ribT);
    }
    
    for (let s = 0; s < 4; s++) {
      const pole = new THREE.Mesh(new THREE.CylinderGeometry(0.08, 0.08, 6.0, 5), woodMat);
      pole.position.set(7.5, 3.0, -10 + s*6);
      this.arkSkeleton.add(pole);
    }
    
    this.arkGroup.add(this.arkSkeleton);
    this.arkGroup.position.set(0.0, this.getTerrainHeight(0, 0) - 0.2, 0.0);
    this.scene.add(this.arkGroup);
    
    // --- ANIMALS (quest pairs spread/hidden + ambient) ---
    this.animals = new THREE.Group();
    this.pairInstances = [];
    this.questPairs = [];
    const pairSpecs = [0,7,9,10,48]; // lion,sheep,cow,deer,dove-like
    const pairPos = placeQuestCreatures({ seed:'noah-herd-pairs-v1', count:5, center:{x:8,z:0}, spawn:{x:14,y:this.getTerrainHeight(14,6),z:6}, minDist:20,maxDist:55,minSeparation:28, getTerrainHeight:(x,z)=>this.getTerrainHeight(x,z), colliders:this.colliders, scene:this.scene, avoidCenterRadius:10 });
    for (let i=0;i<5;i++){
      const p = pairPos[i] || {x:10+i*8, z:(i%2?8:-8)};
      const male = this.createProceduralFauna(pairSpecs[i], p.x, p.z);
      const female = this.createProceduralFauna(pairSpecs[i], p.x+0.8, p.z+0.6);
      [male,female].forEach(a=>{ a.userData.isQuestPair=true; a.userData.pairId=i; a.userData.herded=false; a.userData.cuePlayed=false; a.visible=false; });
      male.lookAt(0,male.position.y,0); female.lookAt(0,female.position.y,0);
      this.animals.add(male,female); this.pairInstances.push(male,female); this.questPairs.push({id:i,male,female,herded:false});
    }
    for (let p = 5; p < 20; p++) {
      const a = (p/20)*Math.PI*2; const r=25+ (p*7)%60; const qx=Math.cos(a)*r, qz=Math.sin(a)*r;
      const male = this.createProceduralFauna(p, qx, qz);
      const female = this.createProceduralFauna(p, qx + 0.8, qz + 0.6);
      male.userData.isQuestPair=false; female.userData.isQuestPair=false;
      this.animals.add(male, female); this.pairInstances.push(male, female);
    }
    this.animals.visible = true;
    this.scene.add(this.animals);
    
    // --- 3D GLOWING COVENANT RAINBOW (EPILOGUE) ---
    this.rainbow = new THREE.Group();
    const colors = [0xff0000, 0xff7f00, 0xffff00, 0x00ff00, 0x0000ff, 0x4b0082, 0x8b00ff];
    colors.forEach((c, idx) => {
      const ringGeo = new THREE.RingGeometry(18 - idx * 0.6, 18.5 - idx * 0.6, 30, 1, 0, Math.PI);
      const ringMat = new THREE.MeshBasicMaterial({ color: c, side: THREE.DoubleSide, transparent: true, opacity: 0.85 });
      const ring = new THREE.Mesh(ringGeo, ringMat);
      this.rainbow.add(ring);
    });
    this.rainbow.position.set(-45, this.getTerrainHeight(-45, -35) + 3.0, -35); // Position over Mount Ararat
    this.rainbow.rotation.y = Math.PI / 4;
    this.rainbow.visible = false;
    this.scene.add(this.rainbow);
    
    // --- SACRIFICIAL ALTAR MESH (EPILOGUE) ---
    this.altar = new THREE.Group();
    const altarBase = new THREE.Mesh(new THREE.BoxGeometry(1.6, 0.8, 1.2), stoneMat);
    altarBase.position.y = 0.4;
    altarBase.castShadow = true;
    this.altar.add(altarBase);
    
    this.altarFire = new THREE.Mesh(new THREE.DodecahedronGeometry(0.35), new THREE.MeshBasicMaterial({ color: 0xff4500 }));
    this.altarFire.position.y = 0.95;
    this.altar.add(this.altarFire);
    this.altar.position.set(-35, this.getTerrainHeight(-35, -30), -30);
    this.altar.visible = false;
    this.scene.add(this.altar);
    this.buildWorldColliders();
    
    // --- FLYING DOVE MODEL (EPILOGUE) ---
    this.dove = new THREE.Group();
    const doveMat = new THREE.MeshBasicMaterial({ color: 0xffffff });
    const doveBody = new THREE.Mesh(new THREE.SphereGeometry(0.12, 5, 5), doveMat);
    doveBody.scale.set(1.4, 1.0, 1.0);
    this.doveWingL = new THREE.Mesh(new THREE.BoxGeometry(0.01, 0.08, 0.22), doveMat);
    this.doveWingL.position.set(-0.08, 0.05, 0);
    this.doveWingR = this.doveWingL.clone(); this.doveWingR.position.x = 0.08;
    this.dove.add(doveBody, this.doveWingL, this.doveWingR);
    this.dove.position.set(0, 4.5, 0);
    this.dove.visible = false;
    this.scene.add(this.dove);
    
    // --- FLOOD WATER PLANE (Boundless Ocean) ---
    const waterGeo = new THREE.PlaneGeometry(1400, 1400, 48, 48);
    waterGeo.rotateX(-Math.PI / 2);
    this.waterMat = new THREE.MeshStandardMaterial({
      color: 0x0c1e2e,
      transparent: true,
      opacity: 0.94,
      roughness: 0.1,
      metalness: 0.85,
      flatShading: true
    });
    this.waterPlane = new THREE.Mesh(waterGeo, this.waterMat);
    this.waterPlane.position.y = this.waterHeight;
    this.scene.add(this.waterPlane);
    
    // High-performance 2200-particle wind-whipped torrential rain
    this.createRainSystem();
    
    // --- 8 FAMILY MEMBERS INSTEAD OF 4 ---
    this.familyGroup = new THREE.Group();
    
    // 1. Noah (CharacterModel)
    this.noahCharacter = new CharacterModel({
      name: 'Noah',
      character: 'noah',
      gender: 'male',
      skinTone: 0xdcb896,
      hairColor: 0xeeeeee,
      clothesColor: 0x485c7a,
      forwardOffset: Math.PI
    });
    this.noah = this.noahCharacter.group;
    this.noah.position.set(14.0, this.getTerrainHeight(14.0, 6.0), 6.0);
    this.noah.lookAt(7.0, this.noah.position.y, 0.0);
    this.familyGroup.add(this.noah);
    
    // 2. Family Members (CharacterModels)
    this.familyCharacters = [];
    const familyConfigs = [
      { name: 'Wife', key: 'eve_white', color: 0x8c6b54, pos: [19.5, 9.5] },
      { name: 'Shem', key: 'man1', color: 0x567d46, pos: [17.0, 8.5] },
      { name: 'Ham', key: 'man2', color: 0x7d6a46, pos: [16.0, 9.0] },
      { name: 'Japheth', key: 'adam_black', color: 0x466f7d, pos: [17.5, 7.5] },
      { name: 'ShemWife', key: 'eve_white', color: 0x75526c, pos: [18.5, 8.0] },
      { name: 'HamWife', key: 'megan_black', color: 0x52756d, pos: [16.5, 8.2] },
      { name: 'JaphethWife', key: 'eve_white', color: 0x756b52, pos: [15.5, 7.8] }
    ];
    
    familyConfigs.forEach(fc => {
      const char = new CharacterModel({
        name: fc.name,
        character: fc.key,
        clothesColor: fc.color
      });
      const grp = char.group;
      grp.position.set(fc.pos[0], this.getTerrainHeight(fc.pos[0], fc.pos[1]), fc.pos[1]);
      this.familyGroup.add(grp);
      this.familyCharacters.push(char);
    });
    
    // Make everyone look at the house initially
    this.familyGroup.children.forEach(member => {
      member.lookAt(18, member.position.y, 12);
    });
    
    this.scene.add(this.familyGroup);
    
    // Event listeners
    window.addEventListener('resize', this.onWindowResize.bind(this));
    this.renderer.domElement.addEventListener('mousedown', this.onMouseDown.bind(this));
    window.addEventListener('mouseup', this.onMouseUp.bind(this));
    window.addEventListener('mousemove', this.onMouseMove.bind(this));
    this.renderer.domElement.addEventListener('wheel', this.onWheel.bind(this), { passive: false });
    this.renderer.domElement.addEventListener('touchstart', this.onTouchStart.bind(this), { passive: false });
    this.renderer.domElement.addEventListener('touchmove', this.onTouchMove.bind(this), { passive: false });
    this.renderer.domElement.addEventListener('touchend', this.onTouchEnd.bind(this));
    
    window.addEventListener('keydown', e => {
      this.keys[e.code] = true;
      if (e.code === 'KeyV' && !e.repeat) {
        this.toggleCameraMode();
      } else if ((e.code === 'Equal' || e.code === 'NumpadAdd') && !e.repeat) {
        this.zoomIn();
      } else if ((e.code === 'Minus' || e.code === 'NumpadSubtract') && !e.repeat) {
        this.zoomOut();
      } else if (e.code === 'Digit0' && !e.repeat) {
        this.resetZoom();
      }
    });
    window.addEventListener('keyup', e => this.keys[e.code] = false);
  }
  
  setZoom(level) {
    this.zoomLevel = Math.max(0.5, Math.min(2.5, level));
    if (this.camera) {
      this.camera.fov = this.baseFov / this.zoomLevel;
      this.camera.updateProjectionMatrix();
    }
    if (window.updateZoomUI) {
      window.updateZoomUI(this.zoomLevel);
    }
  }

  zoomIn(delta = 0.15) {
    this.setZoom(this.zoomLevel + delta);
  }

  zoomOut(delta = 0.15) {
    this.setZoom(this.zoomLevel - delta);
  }

  resetZoom() {
    this.setZoom(1.0);
  }

  onWheel(e) {
    e.preventDefault();
    const delta = e.deltaY < 0 ? 0.12 : -0.12;
    this.setZoom(this.zoomLevel + delta);
  }

  onTouchStart(e) {
    if (e.touches && e.touches.length === 2) {
      this.touchPinchDist = Math.hypot(
        e.touches[0].clientX - e.touches[1].clientX,
        e.touches[0].clientY - e.touches[1].clientY
      );
    }
  }

  onTouchMove(e) {
    if (e.touches && e.touches.length === 2 && this.touchPinchDist) {
      e.preventDefault();
      const currentDist = Math.hypot(
        e.touches[0].clientX - e.touches[1].clientX,
        e.touches[0].clientY - e.touches[1].clientY
      );
      const ratio = currentDist / this.touchPinchDist;
      if (Math.abs(ratio - 1.0) > 0.03) {
        this.setZoom(this.zoomLevel * ratio);
        this.touchPinchDist = currentDist;
      }
    }
  }

  onTouchEnd() {
    this.touchPinchDist = null;
  }

  toggleCameraMode() {
    this.cameraMode = (this.cameraMode === 'firstPerson') ? 'thirdPerson' : 'firstPerson';
    if (window.showCameraToast) {
      window.showCameraToast(
        this.cameraMode === 'firstPerson'
          ? 'First Person View (Human\'s POV)'
          : 'Third Person View (Full View)'
      );
    }
  }
  
  completeArk() {
    this.arkSkeleton.visible = false;
    this.arkHull.visible = true;
    this.arkRoof.visible = true;
    this.doorGroup.visible = true;
    this.doorGroup.rotation.y = -Math.PI / 2.0; 
    this.ramp.visible = true;
    if (this.hammer) this.hammer.visible = false;
  }

  createRainSystem() {
    const count = 2200;
    const positions = new Float32Array(count * 6);
    this.rainVelocities = [];

    for (let i = 0; i < count; i++) {
      const x = (Math.random() - 0.5) * 160;
      const y = Math.random() * 55 + 5;
      const z = (Math.random() - 0.5) * 160;
      const len = 1.8 + Math.random() * 0.9;
      const slant = 0.42;

      positions[i * 6 + 0] = x;
      positions[i * 6 + 1] = y;
      positions[i * 6 + 2] = z;

      positions[i * 6 + 3] = x - len * slant;
      positions[i * 6 + 4] = y - len;
      positions[i * 6 + 5] = z;

      this.rainVelocities.push({
        speedY: 42.0 + Math.random() * 16.0,
        speedX: 18.0 + Math.random() * 9.0,
        len: len,
        slant: slant
      });
    }

    const rainGeo = new THREE.BufferGeometry();
    rainGeo.setAttribute('position', new THREE.BufferAttribute(positions, 3));
    this.rainMat = new THREE.LineBasicMaterial({
      color: 0x86a6c4,
      transparent: true,
      opacity: 0.65
    });
    this.rainMesh = new THREE.LineSegments(rainGeo, this.rainMat);
    this.rainMesh.visible = false;
    this.scene.add(this.rainMesh);
  }

  triggerLightning() {
    if (!this.rainActive) return;
    
    // Multi-strobe realistic lightning strike
    gsap.timeline()
      .to(this.lightningLight, { intensity: 6.5, duration: 0.04 })
      .to(this.lightningLight, { intensity: 0.4, duration: 0.03 })
      .to(this.lightningLight, { intensity: 8.5, duration: 0.06 })
      .to(this.lightningLight, { intensity: 0.0, duration: 0.22 });

    const veil = document.getElementById('veil');
    if (veil) {
      veil.style.transition = 'background 0.04s ease';
      veil.style.background = 'rgba(215, 235, 255, 0.35)';
      setTimeout(() => {
        veil.style.transition = 'background 0.28s ease';
        veil.style.background = 'rgba(0,0,0,0)';
      }, 50);
    }

    // Booming thunderclap and decaying rolling rumble
    stormAudio.playThunder(0.92);

    // Schedule next strike
    this.scheduleNextLightning();
  }

  scheduleNextLightning() {
    if (!this.rainActive) return;
    const delay = 3500 + Math.random() * 4000;
    this.lightningTimer = setTimeout(() => {
      this.triggerLightning();
    }, delay);
  }

  animateFaunaWalk(animal, time) {
    if (!animal) return;
    // If mammal, swing legs (children indices 2, 3, 4, 5)
    if (animal.children && animal.children.length >= 6) {
      const swing = Math.sin(time * 14.0) * 0.45;
      if (animal.children[2]) animal.children[2].rotation.x = swing;
      if (animal.children[3]) animal.children[3].rotation.x = -swing;
      if (animal.children[4]) animal.children[4].rotation.x = -swing;
      if (animal.children[5]) animal.children[5].rotation.x = swing;
    } else if (animal.children && animal.children.length >= 4) {
      // Birds: flap wings
      const beat = Math.sin(time * 22.0) * 0.7;
      if (animal.children[2]) animal.children[2].rotation.x = beat;
      if (animal.children[3]) animal.children[3].rotation.x = -beat;
    }
  }

  animateEnterArk() {
    this.movementEnabled = false;
    this.completeArk();

    // 1. Animals walking procession up the ramp into the Ark
    if (this.pairInstances && this.pairInstances.length > 0) {
      this.pairInstances.forEach((animal, i) => {
        const rampBaseX = 9.8;
        const rampBaseZ = (i % 2 === 0 ? -0.4 : 0.4);
        const rampTopX = 7.0;
        const rampTopZ = 0.0;
        const insideX = 3.0;

        const tl = gsap.timeline({
          delay: i * 0.05,
          onComplete: () => {
            animal.visible = false;
          }
        });

        // Walk to ramp base
        tl.to(animal.position, {
          x: rampBaseX,
          z: rampBaseZ,
          duration: 1.4,
          ease: 'power1.inOut',
          onUpdate: () => {
            animal.position.y = this.getTerrainHeight(animal.position.x, animal.position.z);
            animal.lookAt(rampBaseX, animal.position.y, rampBaseZ);
            this.animateFaunaWalk(animal, gsap.ticker.time);
          }
        });

        // Walk up ramp to doorway
        tl.to(animal.position, {
          x: rampTopX,
          z: rampTopZ,
          duration: 0.9,
          ease: 'power1.inOut',
          onUpdate: () => {
            const prog = Math.min(1.0, Math.max(0.0, (rampBaseX - animal.position.x) / (rampBaseX - rampTopX)));
            animal.position.y = this.getTerrainHeight(rampBaseX, rampBaseZ) + prog * 1.5;
            animal.lookAt(rampTopX, animal.position.y, rampTopZ);
            this.animateFaunaWalk(animal, gsap.ticker.time);
          }
        });

        // Walk through doorway inside
        tl.to(animal.position, {
          x: insideX,
          z: 0.0,
          duration: 0.7,
          ease: 'power1.inOut',
          onUpdate: () => {
            animal.position.y = this.getTerrainHeight(0, 0) + 1.6;
            animal.lookAt(insideX, animal.position.y, 0.0);
            this.animateFaunaWalk(animal, gsap.ticker.time);
          }
        });
      });
    }

    // 2. Noah and 7 family members walking up the ramp into the Ark with walk animations
    const allMembers = [];
    if (this.familyCharacters) {
      this.familyCharacters.forEach(fc => {
        allMembers.push({ char: fc, group: fc.group });
      });
    }
    if (this.noahCharacter && this.noah) {
      allMembers.push({ char: this.noahCharacter, group: this.noah });
    }

    allMembers.forEach((item, index) => {
      const char = item.char;
      const group = item.group;
      const rampBaseX = 9.8;
      const rampBaseZ = (index % 2 === 0 ? -0.35 : 0.35);
      const rampTopX = 7.0;
      const rampTopZ = 0.0;
      const insideX = 2.2;

      const tl = gsap.timeline({
        delay: 0.4 + index * 0.35,
        onStart: () => {
          if (char && char.playAnimation) {
            char.playAnimation('walk', { loop: true });
          }
        },
        onComplete: () => {
          if (char && char.playAnimation) {
            char.playAnimation('idle');
          }
          group.visible = false;
        }
      });

      // Walk to ramp entrance
      tl.to(group.position, {
        x: rampBaseX,
        z: rampBaseZ,
        duration: 2.0,
        ease: 'power1.inOut',
        onUpdate: () => {
          group.position.y = this.getTerrainHeight(group.position.x, group.position.z);
          const angle = Math.atan2(rampBaseX - group.position.x, rampBaseZ - group.position.z);
          group.rotation.y = angle;
        }
      });

      // Walk up the ramp incline
      tl.to(group.position, {
        x: rampTopX,
        z: rampTopZ,
        duration: 1.2,
        ease: 'power1.inOut',
        onUpdate: () => {
          const prog = Math.min(1.0, Math.max(0.0, (rampBaseX - group.position.x) / (rampBaseX - rampTopX)));
          group.position.y = this.getTerrainHeight(rampBaseX, rampBaseZ) + prog * 1.5;
          const angle = Math.atan2(rampTopX - group.position.x, rampTopZ - group.position.z);
          group.rotation.y = angle;
        }
      });

      // Step through doorway into the Ark interior
      tl.to(group.position, {
        x: insideX,
        z: 0.0,
        duration: 1.0,
        ease: 'power1.inOut',
        onUpdate: () => {
          group.position.y = this.getTerrainHeight(0, 0) + 1.6;
          const angle = Math.atan2(insideX - group.position.x, -group.position.z);
          group.rotation.y = angle;
        }
      });
    });

    // Camera framed shot of the grand boarding procession
    gsap.to(this.camera.position, {
      x: 14.5,
      y: 5.2,
      z: 11.0,
      duration: 3.5,
      ease: 'power2.inOut',
      onUpdate: () => {
        this.camera.lookAt(6.5, 2.2, 0.0);
      }
    });
  }

  animateShutDoor(veilEl) {
    if (veilEl) {
      veilEl.style.transition = 'background 0.35s ease';
      veilEl.style.background = 'rgba(255, 220, 150, 0.65)';
      setTimeout(() => {
        veilEl.style.transition = 'background 0.8s ease';
        veilEl.style.background = 'rgba(0,0,0,0)';
      }, 350);
    }
    gsap.to(this.doorGroup.rotation, { y: 0.0, duration: 1.8, ease: 'power2.inOut' });
    gsap.to(this.ramp.position, {
      y: -2.0,
      duration: 1.5,
      delay: 0.4,
      onComplete: () => {
        this.ramp.visible = false;
      }
    });
  }

  animateRain() {
    this.rainActive = true;
    this.waterRising = true;

    // Dark tempest sky and heavy storm fog
    gsap.to(this.sunLight, { intensity: 0.06, duration: 2.8 });
    this.sunLight.color.setHex(0x22354c);
    gsap.to(this.hemiLight, { intensity: 0.16, duration: 2.8 });
    this.hemiLight.color.setHex(0x152230);

    if (this.scene.fog) {
      gsap.to(this.scene.fog.color, { r: 0.04, g: 0.06, b: 0.09, duration: 2.8 });
      gsap.to(this.scene.fog, { density: 0.013, duration: 2.8 });
    }
    if (this.scene.background && this.scene.background.isColor) {
      gsap.to(this.scene.background, { r: 0.04, g: 0.06, b: 0.09, duration: 2.8 });
    }

    // Start procedural heavy torrential rain and howling wind audio
    stormAudio.startStorm(0.36, 0.30);

    // Initial lightning strike and schedule subsequent strikes
    setTimeout(() => {
      this.triggerLightning();
    }, 1500);

    // Begin water rising from valley depths
    gsap.to(this, {
      waterHeight: 4.5,
      duration: 8.0,
      ease: 'power1.inOut'
    });
  }

  animateFloodRise() {
    this.waterRising = true;
    // Deluge covers all high hills and mountains: 23.5 meters!
    gsap.to(this, {
      waterHeight: 23.5,
      duration: 12.0,
      ease: 'power1.inOut'
    });

    gsap.to(this.camera.position, {
      x: -42.0,
      y: 32.0,
      z: 52.0,
      duration: 10.0,
      ease: 'power1.inOut',
      onUpdate: () => {
        this.camera.lookAt(this.arkGroup.position.x, this.arkGroup.position.y + 1.5, this.arkGroup.position.z);
      }
    });
  }

  stopRain() {
    this.rainActive = false;
    this.waterRising = false;
    stormAudio.stopStorm();

    if (this.lightningTimer) {
      clearTimeout(this.lightningTimer);
      this.lightningTimer = null;
    }
    if (this.rainMesh) this.rainMesh.visible = false;
    if (this.lightningLight) this.lightningLight.intensity = 0;

    // Ensure flood height remains at high water level until Ararat
    if (this.waterHeight < 20.0) {
      this.waterHeight = 23.5;
      this.waterPlane.position.y = this.waterHeight;
    }

    gsap.to(this.sunLight, { intensity: 1.4, duration: 2.5 });
    this.sunLight.color.setHex(0xfff5ea);
    gsap.to(this.hemiLight, { intensity: 1.25, duration: 2.5 });
    this.hemiLight.color.setHex(0xffffff);

    if (this.scene.fog) {
      gsap.to(this.scene.fog.color, { r: 0.86, g: 0.90, b: 0.93, duration: 2.5 });
      gsap.to(this.scene.fog, { density: 0.003, duration: 2.5 });
    }
    if (this.scene.background && this.scene.background.isColor) {
      gsap.to(this.scene.background, { r: 0.86, g: 0.90, b: 0.93, duration: 2.5 });
    }
  }

  animateWaterRecede() {
    this.stopRain();
    this.arkAtArarat = true;
    const peakHeight = this.getTerrainHeight(-45, -35);

    // Waters gradually sink and recede from 23.5m flood peak down to 14.5m
    gsap.to(this, {
      waterHeight: 14.5,
      duration: 9.5,
      ease: 'power2.inOut',
      onUpdate: () => {
        this.waterPlane.position.y = this.waterHeight;
      }
    });

    // Ark gently drifts towards Mount Ararat as the mountain emerges from the receding waters
    gsap.to(this.arkGroup.position, {
      x: -45,
      z: -35,
      y: peakHeight - 0.2,
      duration: 9.0,
      ease: 'power2.inOut'
    });
    this.arkGroup.rotation.set(0, Math.PI / 4, 0);

    // Camera pulls up and back to reveal Mount Ararat peak rising from the receding waters
    gsap.to(this.camera.position, {
      x: -22,
      y: peakHeight + 8.5,
      z: -14,
      duration: 8.0,
      ease: 'power2.inOut',
      onUpdate: () => {
        this.camera.lookAt(-40, peakHeight + 1.2, -32);
      }
    });
  }

  animateArarat() {
    this.stopRain();
    this.arkAtArarat = true;
    const peakHeight = this.getTerrainHeight(-45, -35);
    this.arkGroup.position.set(-45, peakHeight - 0.1, -35);
    this.arkGroup.rotation.set(0, Math.PI / 4, 0);
    this.waterHeight = 14.2;
    this.waterPlane.position.y = this.waterHeight;

    // Camera view elevated and clear of the Ark hull
    gsap.to(this.camera.position, {
      x: -22,
      y: peakHeight + 6.5,
      z: -15,
      duration: 3.5,
      ease: 'power2.inOut',
      onUpdate: () => {
        this.camera.lookAt(-38, peakHeight + 1.5, -28);
      }
    });
  }

  animateDove() {
    const peakHeight = this.getTerrainHeight(-45, -35);
    this.dove.visible = true;
    this.dove.position.set(-42, peakHeight + 4.5, -32);
    gsap.to(this.dove.position, {
      x: -22,
      y: peakHeight + 7.5,
      z: -15,
      duration: 3.8,
      ease: 'power1.out',
      onComplete: () => {
        gsap.to(this.dove.position, {
          x: -42,
          y: peakHeight + 4.5,
          z: -32,
          duration: 3.0,
          delay: 0.8,
          onComplete: () => {
            this.dove.visible = false;
          }
        });
      }
    });
  }

  animateExitArk() {
    this.arkAtArarat = true;
    const peakHeight = this.getTerrainHeight(-45, -35);
    this.arkGroup.position.set(-45, peakHeight - 0.1, -35);
    this.arkGroup.rotation.set(0, Math.PI / 4, 0);
    this.doorGroup.rotation.y = -Math.PI / 2.0;
    this.ramp.visible = true;
    this.ramp.position.set(-39.5, peakHeight + 0.8, -32);
    this.ramp.rotation.set(0, Math.PI / 4, -0.32);

    // Elevated camera view framing the mountain plateau and exit ramp
    gsap.to(this.camera.position, {
      x: -22,
      y: peakHeight + 5.5,
      z: -14,
      duration: 3.5,
      ease: 'power2.inOut',
      onUpdate: () => {
        this.camera.lookAt(-36, peakHeight + 1.2, -28);
      }
    });

    // Noah and family members walking off the Ark onto Mount Ararat
    const allMembers = [];
    if (this.familyCharacters) {
      this.familyCharacters.forEach(fc => allMembers.push({ char: fc, group: fc.group }));
    }
    if (this.noahCharacter && this.noah) {
      allMembers.unshift({ char: this.noahCharacter, group: this.noah }); // Noah leads them out!
    }

    allMembers.forEach((item, index) => {
      const char = item.char;
      const group = item.group;
      group.visible = true;
      group.position.set(-44, peakHeight + 1.4, -35); // Start inside doorway

      const groundTargetX = -36 + (index % 3) * 1.8;
      const groundTargetZ = -28 - Math.floor(index / 3) * 1.8;
      const groundY = this.getTerrainHeight(groundTargetX, groundTargetZ);

      const tl = gsap.timeline({
        delay: 0.3 + index * 0.45,
        onStart: () => {
          if (char && char.playAnimation) {
            char.playAnimation('walk', { loop: true });
          }
        },
        onComplete: () => {
          if (char && char.playAnimation) {
            char.playAnimation('idle');
          }
          group.lookAt(-32.5, groundY, -24.5); // Look towards altar
        }
      });

      // Step 1: Walk down the ramp
      tl.to(group.position, {
        x: -40,
        y: peakHeight + 0.8,
        z: -32,
        duration: 1.6,
        ease: 'power1.inOut',
        onUpdate: () => {
          const angle = Math.atan2(-40 - group.position.x, -32 - group.position.z);
          group.rotation.y = angle;
        }
      });

      // Step 2: Walk onto the mountain ground
      tl.to(group.position, {
        x: groundTargetX,
        y: groundY,
        z: groundTargetZ,
        duration: 2.2,
        ease: 'power1.inOut',
        onUpdate: () => {
          const angle = Math.atan2(groundTargetX - group.position.x, groundTargetZ - group.position.z);
          group.rotation.y = angle;
        }
      });
    });

    // Animals also exit in pairs and rejoice on the mountain
    if (this.pairInstances) {
      this.pairInstances.forEach((animal, i) => {
        if (i < 20) {
          animal.visible = true;
          animal.position.set(-44, peakHeight + 1.2, -35);
          const aTargetX = -32 - (i % 5) * 2.2;
          const aTargetZ = -38 - Math.floor(i / 5) * 2.0;
          const aY = this.getTerrainHeight(aTargetX, aTargetZ);

          gsap.timeline({ delay: 1.0 + i * 0.12 })
            .to(animal.position, {
              x: -39, y: peakHeight + 0.5, z: -32, duration: 1.6, ease: 'power1.inOut',
              onUpdate: () => {
                animal.lookAt(-39, animal.position.y, -32);
                this.animateFaunaWalk(animal, gsap.ticker.time);
              }
            })
            .to(animal.position, {
              x: aTargetX, y: aY, z: aTargetZ, duration: 2.2, ease: 'power1.inOut',
              onUpdate: () => {
                animal.lookAt(aTargetX, animal.position.y, aTargetZ);
                this.animateFaunaWalk(animal, gsap.ticker.time);
              }
            });
        }
      });
    }
  }

  animateAltar() {
    this.stopRain();
    this.arkAtArarat = true;
    this.waterHeight = 14.0;
    this.waterPlane.position.y = 14.0;
    this.animateExitArk();

    const peakHeight = this.getTerrainHeight(-45, -35);
    const altarX = -32.5;
    const altarZ = -24.5;
    const altarY = this.getTerrainHeight(altarX, altarZ);

    this.altar.position.set(altarX, altarY, altarZ);
    this.altar.visible = true;
    gsap.to(this.altarFire.scale, { x: 1.6, y: 1.6, z: 1.6, repeat: -1, yoyo: true, duration: 0.45 });

    // Noah walks to the altar and kneels in prayer
    if (this.noah && this.noahCharacter) {
      gsap.to(this.noah.position, {
        x: altarX + 1.6,
        y: altarY,
        z: altarZ + 0.8,
        duration: 2.4,
        delay: 0.5,
        ease: 'power1.inOut',
        onStart: () => {
          this.noahCharacter.playAnimation('walk', { loop: true });
        },
        onComplete: () => {
          this.noah.lookAt(altarX, altarY + 0.6, altarZ);
          this.noahCharacter.playAnimation('pray', { loop: true });
        }
      });
    }

    // Camera view showing Noah at the altar with family and ark in background
    gsap.to(this.camera.position, {
      x: -21,
      y: peakHeight + 5.2,
      z: -14,
      duration: 3.5,
      ease: 'power2.inOut',
      onUpdate: () => {
        this.camera.lookAt(altarX, altarY + 1.2, altarZ);
      }
    });
  }

  animateRainbow() {
    const peakHeight = this.getTerrainHeight(-45, -35);
    this.rainbow.visible = true;
    this.rainbow.position.set(-38, peakHeight + 6.0, -32);
    this.rainbow.scale.set(0.01, 0.01, 0.01);
    gsap.to(this.rainbow.scale, { x: 1.2, y: 1.2, z: 1.2, duration: 3.5, ease: 'back.out(1.4)' });

    // Majestic pull-back camera framing the altar, ark, and celestial rainbow
    gsap.to(this.camera.position, {
      x: -15,
      y: peakHeight + 11.0,
      z: -7,
      duration: 6.0,
      ease: 'power2.inOut',
      onUpdate: () => {
        this.camera.lookAt(-38, peakHeight + 5.0, -30);
      }
    });
  }
  
  createProceduralFauna(index, x, z) {
    const animalNames = [
      "Lion", "Tiger", "Bear", "Elephant", "Giraffe", "Zebra", "Horse", "Sheep", "Goat", "Cow", 
      "Deer", "Wolf", "Fox", "Rabbit", "Squirrel", "Kangaroo", "Panda", "Koala", "Camel", "Hippo", 
      "Rhino", "Leopard", "Cheetah", "Hyena", "Otter", "Badger", "Monkey", "Gorilla", "Chimpanzee", "Elk",
      "Eagle", "Hawk", "Falcon", "Owl", "Parrot", "Penguin", "Flamingo", "Peacock", "Swan", "Duck", 
      "Goose", "Sparrow", "Robin", "Bluejay", "Cardinal", "Crow", "Raven", "Seagull", "Dove", "Pigeon",
      "Snake", "Lizard", "Turtle", "Frog", "Crocodile", "Alligator", "Chameleon", "Gecko", "Iguana", "Snail"
    ];
    const name = animalNames[index % animalNames.length];
    const grp = new THREE.Group();
    grp.name = name;

    const skinColorTable = [
      0xcc9a41, 0xea761e, 0x5a483a, 0x8a9296, 0xefdeaa, 0x1f1f1f, 0x5a483a, 0xf6f6f6, 0xdfdfdf, 0xc2a68a,
      0x8f6a45, 0x7c858a, 0xa66d3f, 0xc7c5bc, 0xb8860b, 0xa0522d, 0xffffff, 0xc0c0c0, 0xb87333, 0x556b2f,
      0x808080, 0xe0a96d, 0xe3a857, 0x8b5a2b, 0x4a5d4e, 0x3d3d3d, 0x3b2d19, 0x222222, 0x3a3028, 0x6e563a
    ];
    const birdColorTable = [
      0x4682b4, 0x8b0000, 0x2e8b57, 0x556b2f, 0xff8c00, 0xffd700, 0xff69b4, 0x00bfff, 0xffffff, 0xdcdcdc,
      0x708090, 0x483d8b, 0x008080, 0x000080, 0xcd853f, 0x800080, 0xbc8f8f, 0xf5deb3, 0xe6e6fa, 0xfff0f5
    ];

    const skinMat = new THREE.MeshStandardMaterial({ 
      color: index % 60 < 30 ? skinColorTable[index % 30] : (index % 60 < 50 ? birdColorTable[index % 20] : 0x3d5c22), 
      roughness: 0.9, 
      flatShading: true 
    });

    const isMammal = (index % 60) < 30;
    const isBird = (index % 60) >= 30 && (index % 60) < 50;

    if (isMammal) {
      const body = new THREE.Mesh(new THREE.BoxGeometry(0.35, 0.28, 0.52), skinMat);
      body.position.y = 0.32;
      body.castShadow = true;
      grp.add(body);

      const head = new THREE.Mesh(new THREE.BoxGeometry(0.18, 0.18, 0.18), skinMat);
      head.position.set(0, 0.5, 0.22);
      head.castShadow = true;
      grp.add(head);

      for (let xOff of [-0.12, 0.12]) {
        for (let zOff of [-0.18, 0.18]) {
          const leg = new THREE.Mesh(new THREE.BoxGeometry(0.07, 0.2, 0.07), skinMat);
          leg.position.set(xOff, 0.1, zOff);
          leg.castShadow = true;
          grp.add(leg);
        }
      }
    } else if (isBird) {
      const body = new THREE.Mesh(new THREE.SphereGeometry(0.12, 5, 5), skinMat);
      body.scale.set(1.3, 1.0, 1.0);
      body.position.y = 0.25;
      body.castShadow = true;
      grp.add(body);

      const head = new THREE.Mesh(new THREE.SphereGeometry(0.06, 4, 4), skinMat);
      head.position.set(0.12, 0.34, 0);
      const beak = new THREE.Mesh(new THREE.ConeGeometry(0.02, 0.07, 4), new THREE.MeshStandardMaterial({ color: 0xffa500 }));
      beak.position.set(0.16, 0.34, 0);
      beak.rotation.z = -Math.PI / 2;
      grp.add(head, beak);

      const wingL = new THREE.Mesh(new THREE.BoxGeometry(0.01, 0.08, 0.18), skinMat);
      wingL.position.set(-0.1, 0.27, 0);
      grp.add(wingL);
      const wingR = wingL.clone(); wingR.position.x = 0.1;
      grp.add(wingR);

      const legHeight = 0.06;
      for (let xOff of [-0.04, 0.04]) {
        const leg = new THREE.Mesh(new THREE.CylinderGeometry(0.01, 0.01, legHeight, 4), skinMat);
        leg.position.set(xOff, legHeight / 2, 0);
        grp.add(leg);
      }
    } else {
      const segmentsGroup = new THREE.Group();
      const length = 5;
      for (let s = 0; s < length; s++) {
        const seg = new THREE.Mesh(new THREE.SphereGeometry(0.05 - s * 0.003, 4, 4), skinMat);
        seg.position.set(-s * 0.06, 0.03, Math.sin(s * 0.8) * 0.04);
        seg.castShadow = true;
        segmentsGroup.add(seg);
      }
      grp.add(segmentsGroup);
    }

    grp.position.set(x, this.getTerrainHeight(x, z), z);
    return grp;
  }
  
  getTerrainHeight(x, z) {
    const distFromCenter = Math.sqrt(x*x + z*z);
    
    let h = Math.sin(x * 0.012) * Math.cos(z * 0.012) * 2.2 + Math.sin(x * 0.05) * 0.5;
    
    // Mount Ararat: prominent mountain peak at (-45, -35)
    const distToPeak = Math.hypot(x + 45, z + 35);
    if (distToPeak < 50) {
      h += (50 - distToPeak) * 0.35;
    }
    
    if (distFromCenter > 38) {
      h += (distFromCenter - 38) * 0.14;
    }
    return h + (this.ground ? this.ground.position.y : 0);
  }
  
  onWindowResize() {
    this.width = window.innerWidth;
    this.height = window.innerHeight;
    this.camera.aspect = this.width / this.height;
    this.camera.updateProjectionMatrix();
    this.renderer.setSize(this.width, this.height);
  }
  
  onMouseDown(e) {
    if (!this.movementEnabled) return;
    this.isDragging = true;
    this.lastMouseX = e.clientX;
    this.lastMouseY = e.clientY;
  }
  
  onMouseUp() {
    this.isDragging = false;
  }
  
  onMouseMove(e) {
    if (!this.isDragging || !this.movementEnabled) return;
    const deltaX = e.clientX - this.lastMouseX;
    const deltaY = e.clientY - this.lastMouseY;
    
    this.targetYaw -= deltaX * 0.0025;
    this.targetPitch -= deltaY * 0.0025;
    this.targetPitch = Math.max(-Math.PI / 4, Math.min(Math.PI / 4, this.targetPitch));
    
    this.lastMouseX = e.clientX;
    this.lastMouseY = e.clientY;
  }
  
  unlockControls() {
    this.movementEnabled = true;
    this.targetYaw = Math.PI;
    this.targetPitch = -0.15;
  }
  
  buildWorldColliders(){ this.colliders.clear(); if(this.treeGroup) this.treeGroup.children.forEach(obj=>{const pos=new THREE.Vector3(); obj.getWorldPosition(pos); this.colliders.insert(pos.x,pos.z,0.9,obj);}); if(this.arkGroup){ const p=new THREE.Vector3(); this.arkGroup.getWorldPosition(p); this.colliders.insert(p.x,p.z,7.5,this.arkGroup);} if(this.altar){const p=new THREE.Vector3(); this.altar.getWorldPosition(p); this.colliders.insert(p.x,p.z,1.2,this.altar);} if(this.houseGroup){const p=new THREE.Vector3(); this.houseGroup.getWorldPosition(p); this.colliders.insert(p.x,p.z,3.2,this.houseGroup);} if(this.debugMode){ if(this.debugColliderGroup){this.scene.remove(this.debugColliderGroup);} this.debugColliderGroup=createColliderDebugGroup(this.colliders); this.scene.add(this.debugColliderGroup);} }
  checkCollision(x,z,r=0.45){ return resolveCircleCollisions(x,z,r,this.colliders,this.collisionQuery); }
  applyCameraObstacleAvoidance(desired,target){ const dir=new THREE.Vector3().subVectors(desired,target); const dist=dir.length(); if(dist<0.001) return desired; dir.normalize(); const ray=new THREE.Raycaster(target,dir,0.5,dist); const obs=[]; if(this.treeGroup) obs.push(this.treeGroup); if(this.arkGroup) obs.push(this.arkGroup); if(this.houseGroup) obs.push(this.houseGroup); const hits=ray.intersectObjects(obs,true); if(hits.length){ return target.clone().add(dir.multiplyScalar(Math.max(0.8,hits[0].distance-0.35))); } return desired; }
  checkCollisionLegacy(newX, newZ) {
    // 1. World bounds
    const distFromCenter = Math.sqrt(newX * newX + newZ * newZ);
    if (distFromCenter > 200) return true;

    // 2. Noah's house
    const distToHouse = Math.sqrt((newX - 18.0) * (newX - 18.0) + (newZ - 12.0) * (newZ - 12.0));
    if (distToHouse < 2.2) return true;

    // 3. Ark collision (only when completed hull is present)
    if (this.arkHull && this.arkHull.visible) {
      // Ramp and doorway open passage: allow walking onto the ramp and through doorway
      const isAtDoorway = (newX >= 5.8 && newX <= 11.5 && Math.abs(newZ) <= 1.8);
      if (isAtDoorway) return false;

      // Outer hull walls
      // End walls (front & back)
      if (Math.abs(newZ) >= 15.2 && Math.abs(newZ) <= 16.6 && Math.abs(newX) <= 7.4) {
        return true;
      }
      // Left side wall (-X)
      if (newX >= -7.4 && newX <= -6.0 && Math.abs(newZ) <= 16.0) {
        return true;
      }
      // Right side wall (+X)
      if (newX >= 6.0 && newX <= 7.4 && Math.abs(newZ) <= 16.0) {
        return true;
      }
    }

    return false;
  }
  
  update(time, dt) {
    const elapsed = time;
    if (this.noahCharacter) this.noahCharacter.update(dt, elapsed);
    if (this.familyCharacters) this.familyCharacters.forEach(c => c.update(dt, elapsed));
    if (this.wickedCharacters) this.wickedCharacters.forEach(c => c.update(dt, elapsed));
    
    // Torrential Wind-Whipped Rain Particles
    if (this.rainMesh && this.rainActive) {
      this.rainMesh.visible = true;
      const posAttr = this.rainMesh.geometry.attributes.position;
      const pos = posAttr.array;
      const count = pos.length / 6;
      const camX = this.camera.position.x;
      const camZ = this.camera.position.z;

      for (let i = 0; i < count; i++) {
        const v = this.rainVelocities[i];
        let y1 = pos[i * 6 + 1] - v.speedY * dt;
        let x1 = pos[i * 6 + 0] - v.speedX * dt;
        let z1 = pos[i * 6 + 2];

        if (y1 < -2.0 || Math.abs(x1 - camX) > 85 || Math.abs(z1 - camZ) > 85) {
          y1 = 45 + Math.random() * 10;
          x1 = camX + (Math.random() - 0.5) * 140 + 25;
          z1 = camZ + (Math.random() - 0.5) * 140;
        }

        pos[i * 6 + 0] = x1;
        pos[i * 6 + 1] = y1;
        pos[i * 6 + 2] = z1;

        pos[i * 6 + 3] = x1 - v.len * v.slant;
        pos[i * 6 + 4] = y1 - v.len;
        pos[i * 6 + 5] = z1;
      }
      posAttr.needsUpdate = true;
    }
    
    // Flood water rise & gradual submergence
    if (this.waterRising) {
      if (this.waterHeight < 21.0) {
        this.waterHeight += dt * 1.5;
        if (this.waterHeight > 21.0) this.waterHeight = 21.0;
      }
      this.waterPlane.position.y = this.waterHeight;
      
      // Submerge wicked citizens into the deep
      if (this.waterHeight >= 0.5 && this.wickedGroup && this.wickedGroup.visible) {
        this.wickedGroup.position.y -= dt * 2.5;
        if (this.wickedGroup.position.y < -6.0) {
          this.wickedGroup.visible = false;
        }
      }

      // Submerge Noah's house
      if (this.waterHeight >= 3.5 && this.houseGroup && this.houseGroup.visible) {
        this.houseGroup.position.y -= dt * 3.5;
        if (this.houseGroup.position.y < -10.0) {
          this.houseGroup.visible = false;
        }
      }

      // Submerge wicked city towers and hillside trees
      if (this.waterHeight >= 12.0) {
        if (this.cityGroup && this.cityGroup.visible) {
          this.cityGroup.position.y -= dt * 4.0;
          if (this.cityGroup.position.y < -18.0) {
            this.cityGroup.visible = false;
          }
        }
        if (this.hillsideTrees && this.hillsideTrees.visible) {
          this.hillsideTrees.visible = false;
        }
      }

      // Ark floating buoyant mechanics
      const arkBase = this.getTerrainHeight(0, 0) - 0.2;
      if (!this.arkAtArarat && this.waterHeight > arkBase) {
        const waveBob = Math.sin(elapsed * 1.5) * 0.28;
        this.arkGroup.position.y = (this.waterHeight - 0.75) + waveBob;
        this.arkGroup.position.x = Math.sin(elapsed * 0.35) * 0.7;
        this.arkGroup.rotation.z = Math.sin(elapsed * 0.9) * 0.04;
        this.arkGroup.rotation.x = Math.cos(elapsed * 0.7) * 0.03;
      }
    }
    
    // Animate flying dove wing beats
    if (this.dove.visible) {
      const beat = Math.sin(elapsed * 15.0) * 0.8;
      this.doveWingL.rotation.x = beat;
      this.doveWingR.rotation.x = -beat;
    }
    
    // Animate bird flapping and idle grazing in animal list
    if (this.animals.visible) {
      this.pairInstances.forEach((instance, idx) => {
        if (!instance.visible) return;
        
        // If boarding hasn't started yet, simulate grazing
        if (this.movementEnabled || !this.waterRising) {
          const graze = Math.sin(elapsed * 1.2 + idx) * 0.16;
          instance.rotation.x = Math.max(0, graze); // Head dipping
        } else {
          // Reset rotation when moving/boarding
          instance.rotation.x = 0;
        }

        if (instance.name === 'Eagle' || instance.name === 'Hawk' || instance.name === 'Falcon' || instance.name === 'Owl' || instance.name === 'Parrot' || instance.name === 'Sparrow') {
          const wingBeat = Math.sin(elapsed * 18.0) * 0.6;
          if (instance.children[2]) instance.children[2].rotation.x = wingBeat;
          if (instance.children[3]) instance.children[3].rotation.x = -wingBeat;
        }
      });
    }
    
    this.yaw += (this.targetYaw - this.yaw) * 0.1;
    this.pitch += (this.targetPitch - this.pitch) * 0.1;
    
    if (this.movementEnabled && this.noah.visible) {
      const isRunning = !!(this.keys['ShiftLeft'] || this.keys['ShiftRight'] || this.keys['Shift']);
      const speed = (isRunning ? 5.2 : 2.4) * dt;
      
      const camForward = new THREE.Vector3();
      this.camera.getWorldDirection(camForward);
      camForward.y = 0;
      camForward.normalize();
      
      const camRight = new THREE.Vector3();
      camRight.crossVectors(camForward, this.camera.up).normalize();
      
      const move = new THREE.Vector3();
      
      if (this.keys['KeyW'] || this.keys['ArrowUp']) move.add(camForward);
      if (this.keys['KeyS'] || this.keys['ArrowDown']) move.sub(camForward);
      if (this.keys['KeyD'] || this.keys['ArrowRight']) move.add(camRight);
      if (this.keys['KeyA'] || this.keys['ArrowLeft']) move.sub(camRight);
      
      if (this.joystickVector && this.joystickVector.lengthSq() > 0) {
        const joyForward = camForward.clone().multiplyScalar(this.joystickVector.y);
        const joyRight = camRight.clone().multiplyScalar(this.joystickVector.x);
        move.add(joyForward).add(joyRight);
      }
      
      if (move.lengthSq() > 0) {
        move.normalize().multiplyScalar(speed);
        
        const newX = this.noah.position.x + move.x;
        const newZ = this.noah.position.z + move.z;
        
        const next=this.checkCollision(newX,newZ,0.45);
        const moved = (next.x!==this.noah.position.x || next.z!==this.noah.position.z);
        this.noah.position.x=next.x; this.noah.position.z=next.z;

        if (moved) {
          let targetY = this.getTerrainHeight(this.noah.position.x, this.noah.position.z);
          const distToHouse = Math.sqrt((this.noah.position.x - 18.0) * (this.noah.position.x - 18.0) + (this.noah.position.z - 12.0) * (this.noah.position.z - 12.0));
          if (distToHouse < 3.2) {
            targetY = Math.max(targetY, this.getTerrainHeight(18.0, 12.0) + 0.2);
          }
          this.noah.position.y = targetY + 0.02;
        }
        
        const targetAngle = Math.atan2(move.x, move.z);
        this.noah.rotation.y = targetAngle;
        
        if (this.noahCharacter) {
          if (this.noahCharacter.mixer) {
            this.noahCharacter.playAnimation(isRunning ? 'run' : 'walk', { force: true });
          } else if (this.noahCharacter.joints) {
            const swing = Math.sin(elapsed * (isRunning ? 14.0 : 9.0)) * 0.42;
            if (this.noahCharacter.joints.hipLeft) this.noahCharacter.joints.hipLeft.rotation.x = swing;
            if (this.noahCharacter.joints.hipRight) this.noahCharacter.joints.hipRight.rotation.x = -swing;
          }
        } else if (this.noah.children && this.noah.children.length > 6) {
          const swing = Math.sin(elapsed * 9.0) * 0.42;
          this.noah.children[5].rotation.x = swing;
          this.noah.children[6].rotation.x = -swing;
          this.noah.children[3].rotation.x = -swing;
          this.noah.children[4].rotation.x = swing;
        }
      } else {
        if (this.noahCharacter) {
          if (this.noahCharacter.mixer) {
            this.noahCharacter.playAnimation('idle');
          } else if (this.noahCharacter.joints) {
            if (this.noahCharacter.joints.hipLeft) this.noahCharacter.joints.hipLeft.rotation.x *= 0.85;
            if (this.noahCharacter.joints.hipRight) this.noahCharacter.joints.hipRight.rotation.x *= 0.85;
          }
        } else if (this.noah.children && this.noah.children.length > 6) {
          this.noah.children[5].rotation.x *= 0.85;
          this.noah.children[6].rotation.x *= 0.85;
          this.noah.children[3].rotation.x *= 0.85;
          this.noah.children[4].rotation.x *= 0.85;
        }
      }
      
      if (this.cameraMode === 'firstPerson') {
        this.noah.visible = false;
        const eyePos = new THREE.Vector3(this.noah.position.x, this.noah.position.y + 1.65, this.noah.position.z);
        this.camera.position.lerp(eyePos, 0.25);
        
        const forwardDir = new THREE.Vector3(
          -Math.sin(this.yaw) * Math.cos(this.pitch),
          -Math.sin(this.pitch),
          -Math.cos(this.yaw) * Math.cos(this.pitch)
        );
        const lookTarget = eyePos.clone().add(forwardDir.multiplyScalar(10.0));
        this.camera.lookAt(lookTarget);
      } else {
        this.noah.visible = true;
        const springArmDist = 6.8 / Math.sqrt(this.zoomLevel);
        const camOffset = new THREE.Vector3(
          Math.sin(this.yaw) * Math.cos(this.pitch) * springArmDist,
          Math.sin(this.pitch) * springArmDist + 2.4, // Elevated height to stay clear of grass
          Math.cos(this.yaw) * Math.cos(this.pitch) * springArmDist
        );
        
        const targetCamPos = this.noah.position.clone().add(camOffset);
        this.camera.position.lerp(targetCamPos, 0.15);
        
        const lookTarget = new THREE.Vector3(this.noah.position.x, this.noah.position.y + 1.4, this.noah.position.z);
        this.camera.lookAt(lookTarget);
      }
    }
    
    
    // Safety: keep active player above terrain
    const _p = this.adam || this.noah;
    if (_p && this.getTerrainHeight) {
      const ty = this.getTerrainHeight(_p.position.x, _p.position.z);
      if (_p.position.y < ty - 2) _p.position.y = ty + 0.05;
      if (_p.position.y > ty + 8) _p.position.y = ty + 0.05;
    }
    this.renderer.render(this.scene, this.camera);
  }

  destroy() {
    this.stopRain();
    if (this.lightningTimer) {
      clearTimeout(this.lightningTimer);
      this.lightningTimer = null;
    }
  }
}

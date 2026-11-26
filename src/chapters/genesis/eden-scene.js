import * as THREE from 'three';
import { gsap } from 'gsap';
import { GrassField, TreeGroup, CharacterModel, PostProcessingManager } from '../../models/index.js';
import { SpatialHash2D, resolveCircleCollisions } from '../../utils/collision.js';
import { createSeededRandom } from '../../utils/seededRandom.js';
import { placeQuestCreatures } from '../../utils/questPlacement.js';
import { isDebugMode, updateDebugOverlay, createColliderDebugGroup, createCreatureDebugMarkers } from '../../utils/debug.js';

export class EdenScene {
  constructor(container) {
    this.container = container;
    this.width = window.innerWidth;
    this.height = window.innerHeight;
    
    this.clock = new THREE.Clock();
    this.movementEnabled = false;
    this.keys = {};
    this.joystickVector = new THREE.Vector2(0, 0);
    this.yaw = Math.PI; this.pitch = 0.28; this.targetYaw = Math.PI; this.targetPitch = 0.28;
    this.cameraMode = 'thirdPerson';
    this.isDragging = false; this.lastMouseX = 0; this.lastMouseY = 0;
    this.isFallen = false; this.fruitInHand = null;
    this.isNamingModeActive = false; this.namedCount = 0;
    this.debugMode = isDebugMode();
    this.colliders = new SpatialHash2D(8); this.collisionQuery = [];
    this._fpsAccum=0; this._fpsFrames=0; this._fps=0; this.questHintShown=false; this.questStartTime=0;
    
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
    
    this.scene.background = new THREE.Color(0xdce6f0);
    this.scene.fog = new THREE.FogExp2(0xdce6f0, 0.0022);
    
    this.camera = new THREE.PerspectiveCamera(55, this.width / this.height, 0.08, 1200);
    this.camera.position.set(0, 1.6, 12);
    
    this.hemiLight = new THREE.HemisphereLight(0xfff5e6, 0x3d4f30, 0.95);
    this.scene.add(this.hemiLight);
    
    this.sunLight = new THREE.DirectionalLight(0xffeed6, 1.45);
    this.sunLight.position.set(80, 120, 100);
    this.sunLight.castShadow = true;
    this.sunLight.shadow.mapSize.width = 1024;
    this.sunLight.shadow.mapSize.height = 1024;
    this.scene.add(this.sunLight);
    
    // Divine presence light
    this.presenceLight = new THREE.SpotLight(0xfff3a0, 0.0, 35, Math.PI / 7, 0.5, 1.0);
    this.presenceLight.position.set(0, 18, -10);
    this.presenceLight.castShadow = true;
    this.scene.add(this.presenceLight);
    this.scene.add(this.presenceLight.target);
    
    // Terrain / Ground
    const groundGeo = new THREE.PlaneGeometry(450, 450, 80, 80);
    groundGeo.rotateX(-Math.PI / 2);
    
    const posAttr = groundGeo.attributes.position;
    for (let i = 0; i < posAttr.count; i++) {
      const x = posAttr.getX(i);
      const z = posAttr.getZ(i);
      const h = Math.sin(x * 0.012) * Math.cos(z * 0.012) * 5.0 + 
                Math.sin(x * 0.06 + z * 0.04) * 1.2;
      posAttr.setY(i, h);
    }
    groundGeo.computeVertexNormals();
    
    this.groundMat = new THREE.MeshStandardMaterial({
      color: 0x3a5f25,
      roughness: 0.85,
      metalness: 0.0,
      flatShading: true
    });
    this.ground = new THREE.Mesh(groundGeo, this.groundMat);
    this.ground.receiveShadow = true;
    this.scene.add(this.ground);

    // Modular Instanced Grass Field with Vertex Wind Shader
    this.grassField = new GrassField({
      count: 45000,
      radius: 120,
      heightAt: (x, z) => this.getTerrainHeight(x, z),
      baseColor: 0x4e8533
    });
    this.grassField.addTo(this.scene);

    // Modular Organic Instanced Trees Group
    this.organicTrees = new TreeGroup({
      count: 65,
      radius: 115,
      minDistFromCenter: 12,
      heightAt: (x, z) => this.getTerrainHeight(x, z)
    });
    this.organicTrees.addTo(this.scene);

    // Modular Post-Processing FX (Bloom, ACES Filmic Tone Mapping)
    this.postFX = new PostProcessingManager(this.renderer, this.scene, this.camera, {
      bloomStrength: 0.38,
      bloomRadius: 0.35,
      bloomThreshold: 0.85
    });
    
    // Four Rivers of Eden
    this.waterMat = new THREE.MeshStandardMaterial({
      color: 0x125166,
      roughness: 0.08,
      metalness: 0.1,
      transparent: true,
      opacity: 0.72,
      flatShading: true
    });
    
    this.riversGroup = new THREE.Group();
    for (let r = 0; r < 4; r++) {
      const riverGeo = new THREE.PlaneGeometry(12, 220);
      riverGeo.rotateX(-Math.PI / 2);
      const river = new THREE.Mesh(riverGeo, this.waterMat);
      river.rotation.y = (r * Math.PI) / 2;
      river.position.set(0, -1.45, 0);
      this.riversGroup.add(river);
    }
    this.scene.add(this.riversGroup);
    
    // Foliage Group
    this.foliageGroup = new THREE.Group();
    const flowerColors = [0xff5b5b, 0xffd23f, 0x3b82f6, 0xec4899];
    
    for (let i = 0; i < 200; i++) {
      const grass = new THREE.Group();
      const bladeMat = new THREE.MeshStandardMaterial({ color: 0x4f7d32, roughness: 0.9, flatShading: true });
      for (let j = 0; j < 3; j++) {
        const blade = new THREE.Mesh(new THREE.BoxGeometry(0.06, 0.45, 0.02), bladeMat);
        blade.rotation.y = (j * Math.PI) / 3;
        blade.rotation.x = 0.15 - Math.random() * 0.3;
        blade.position.y = 0.22;
        grass.add(blade);
      }
      
      const angle = Math.random() * Math.PI * 2;
      const radius = 6 + Math.random() * 95;
      const gx = Math.cos(angle) * radius;
      const gz = Math.sin(angle) * radius;
      const gy = this.getTerrainHeight(gx, gz);
      grass.position.set(gx, gy, gz);
      grass.scale.setScalar(0.8 + Math.random() * 0.6);
      this.foliageGroup.add(grass);
    }
    
    for (let i = 0; i < 110; i++) {
      const flower = new THREE.Group();
      const stem = new THREE.Mesh(new THREE.CylinderGeometry(0.02, 0.02, 0.4), new THREE.MeshStandardMaterial({ color: 0x4f7d32 }));
      stem.position.y = 0.2;
      flower.add(stem);
      
      const headColor = flowerColors[Math.floor(Math.random() * flowerColors.length)];
      const head = new THREE.Mesh(new THREE.SphereGeometry(0.08, 4, 4), new THREE.MeshStandardMaterial({ color: headColor, flatShading: true }));
      head.position.y = 0.42;
      flower.add(head);
      
      const angle = Math.random() * Math.PI * 2;
      const radius = 5 + Math.random() * 80;
      const fx = Math.cos(angle) * radius;
      const fz = Math.sin(angle) * radius;
      const fy = this.getTerrainHeight(fx, fz);
      flower.position.set(fx, fy, fz);
      flower.scale.setScalar(0.8 + Math.random() * 0.6);
      this.foliageGroup.add(flower);
    }
    this.scene.add(this.foliageGroup);
    
    // Diverse Eden Trees
    this.treeGroup = new THREE.Group();
    const treeColors = [0x2f4f1e, 0x3b6424, 0x487a2d];
    for (let i = 0; i < 60; i++) {
      const tree = new THREE.Group();
      const trunk = new THREE.Mesh(
        new THREE.CylinderGeometry(0.12, 0.22, 2.2, 5),
        new THREE.MeshStandardMaterial({ color: 0x4e3624, roughness: 0.9 })
      );
      trunk.position.y = 1.1;
      trunk.castShadow = true;
      tree.add(trunk);
      
      const leaves = new THREE.Mesh(
        new THREE.SphereGeometry(1.1, 6, 6),
        new THREE.MeshStandardMaterial({ color: treeColors[Math.floor(Math.random() * treeColors.length)], roughness: 0.9, flatShading: true })
      );
      leaves.position.y = 2.4;
      leaves.castShadow = true;
      tree.add(leaves);
      
      const angle = Math.random() * Math.PI * 2;
      const radius = 18 + Math.random() * 95;
      const tx = Math.cos(angle) * radius;
      const tz = Math.sin(angle) * radius;
      const ty = this.getTerrainHeight(tx, tz);
      tree.position.set(tx, ty, tz);
      tree.scale.setScalar(0.8 + Math.random() * 0.9);
      this.treeGroup.add(tree);
    }
    
    // --- Specific Hiding Spot Tree Cluster ---
    // Spawn hiding foliage specifically at (10, y, -10)
    const hidingSpotGroup = new THREE.Group();
    hidingSpotGroup.position.set(10, this.getTerrainHeight(10, -10), -10);
    
    for (let j = 0; j < 3; j++) {
      const hTree = new THREE.Group();
      const hTrunk = new THREE.Mesh(new THREE.CylinderGeometry(0.15, 0.25, 2.8, 6), new THREE.MeshStandardMaterial({ color: 0x4e3624 }));
      hTrunk.position.y = 1.4;
      hTrunk.castShadow = true;
      
      const hLeaves = new THREE.Mesh(new THREE.SphereGeometry(1.6, 6, 6), new THREE.MeshStandardMaterial({ color: 0x224018, flatShading: true }));
      hLeaves.position.y = 3.2;
      hLeaves.castShadow = true;
      
      hTree.add(hTrunk, hLeaves);
      const angleOffset = (j * Math.PI * 2) / 3;
      hTree.position.set(Math.cos(angleOffset) * 1.5, 0, Math.sin(angleOffset) * 1.5);
      hidingSpotGroup.add(hTree);
    }
    
    // Add thick hiding shrubs around the trunk bases
    for (let j = 0; j < 5; j++) {
      const hShrub = new THREE.Mesh(new THREE.SphereGeometry(0.85, 4, 4), new THREE.MeshStandardMaterial({ color: 0x1d3a14, flatShading: true }));
      hShrub.castShadow = true;
      const angleOffset = (j * Math.PI * 2) / 5;
      hShrub.position.set(Math.cos(angleOffset) * 2.2, 0.45, Math.sin(angleOffset) * 2.2);
      hidingSpotGroup.add(hShrub);
    }
    this.treeGroup.add(hidingSpotGroup);
    this.scene.add(this.treeGroup);
    
    // --- Central Tree of Knowledge ---
    this.centerTree = new THREE.Group();
    
    const trunkMat = new THREE.MeshStandardMaterial({ color: 0x2b1509, roughness: 0.95, flatShading: true });
    for (let j = 0; j < 3; j++) {
      const tSegment = new THREE.Mesh(new THREE.CylinderGeometry(0.14, 0.24, 4.8, 5), trunkMat);
      tSegment.castShadow = true;
      tSegment.receiveShadow = true;
      const offsetAng = (j * Math.PI * 2) / 3;
      tSegment.position.set(Math.cos(offsetAng) * 0.22, 2.4, Math.sin(offsetAng) * 0.22);
      tSegment.rotation.y = offsetAng;
      tSegment.rotation.z = 0.08;
      this.centerTree.add(tSegment);
    }
    
    this.cLeavesMat = new THREE.MeshStandardMaterial({ color: 0x16361d, roughness: 0.85, flatShading: true });
    this.cLeavesGoldMat = new THREE.MeshStandardMaterial({ color: 0x3d3810, roughness: 0.8, flatShading: true });
    
    const foliageBase = new THREE.Mesh(new THREE.SphereGeometry(2.8, 8, 8), this.cLeavesMat);
    foliageBase.position.y = 5.2; // bottom starts at 2.4
    foliageBase.castShadow = true;
    this.centerTree.add(foliageBase);
    
    const foliageGoldTop = new THREE.Mesh(new THREE.SphereGeometry(1.6, 7, 7), this.cLeavesGoldMat);
    foliageGoldTop.position.set(0, 6.8, 0);
    foliageGoldTop.castShadow = true;
    this.centerTree.add(foliageGoldTop);
    
    const vineMat = new THREE.MeshStandardMaterial({ color: 0x112b17, roughness: 0.9 });
    for (let j = 0; j < 8; j++) {
      const vine = new THREE.Mesh(new THREE.ConeGeometry(0.15, 1.8, 4), vineMat);
      const vAng = (j * Math.PI * 2) / 8;
      vine.position.set(Math.cos(vAng) * 2.2, 3.8, Math.sin(vAng) * 2.2);
      this.centerTree.add(vine);
    }
    
    this.forbiddenFruits = new THREE.Group();
    const fruitColors = [0xff3c00, 0x8a2be2];
    for (let i = 0; i < 9; i++) {
      const col = fruitColors[i % 2];
      const fruitMat = new THREE.MeshStandardMaterial({
        color: col,
        emissive: col,
        emissiveIntensity: 0.95,
        roughness: 0.3
      });
      const fruit = new THREE.Mesh(new THREE.SphereGeometry(0.24, 8, 8), fruitMat);
      const angle = (i * Math.PI * 2) / 9;
      fruit.position.set(
        Math.cos(angle) * 1.8,
        4.4 + Math.random() * 0.8,
        Math.sin(angle) * 1.8
      );
      this.forbiddenFruits.add(fruit);
    }
    this.centerTree.add(this.forbiddenFruits);

    // Glowing holy pillar / beacon above Tree of Knowledge
    const treeBeacon = new THREE.Mesh(
      new THREE.CylinderGeometry(0.12, 0.65, 14, 8),
      new THREE.MeshBasicMaterial({ color: 0xffe680, transparent: true, opacity: 0.35, blending: THREE.AdditiveBlending })
    );
    treeBeacon.position.y = 12.0;
    this.centerTree.add(treeBeacon);

    this.centerTree.position.set(0, this.getTerrainHeight(0, 0), 0);
    this.scene.add(this.centerTree);
    
    // --- Serpent (Wound below the canopy line for complete visibility) ---
    this.serpent = new THREE.Group();
    const serpentColors = [0x117a23, 0x111111, 0xffe600];
    const totalSegs = 28; // Tighter length to keep head below y=2.4 canopy line
    for (let i = 0; i < totalSegs; i++) {
      const scaleFactor = 1.0 - (i / totalSegs) * 0.65;
      const segment = new THREE.Mesh(
        new THREE.SphereGeometry(0.15 * scaleFactor, 8, 8),
        new THREE.MeshStandardMaterial({ 
          color: serpentColors[i % 3], 
          roughness: 0.25,
          flatShading: true
        })
      );
      const ang = i * 0.45;
      const segY = 0.5 + i * 0.05; // Head sits at 0.5 + 1.4 = 1.9 (below 2.4 foliage line)
      segment.position.set(Math.cos(ang) * 0.42, segY, Math.sin(ang) * 0.42);
      segment.castShadow = true;
      this.serpent.add(segment);
    }
    
    this.serpentHead = new THREE.Group();
    const skull = new THREE.Mesh(new THREE.BoxGeometry(0.24, 0.14, 0.32), new THREE.MeshStandardMaterial({ color: 0x0f521c, roughness: 0.3 }));
    const eyes = new THREE.Mesh(new THREE.SphereGeometry(0.045, 6, 6), new THREE.MeshBasicMaterial({ color: 0xff0000 }));
    eyes.position.set(0.09, 0.04, 0.1);
    const eyeR = eyes.clone(); eyeR.position.x = -0.09;
    
    const tongueStem = new THREE.Mesh(new THREE.BoxGeometry(0.02, 0.01, 0.18), new THREE.MeshBasicMaterial({ color: 0xff1111 }));
    tongueStem.position.set(0, -0.04, 0.22);
    
    const tongueLeft = new THREE.Mesh(new THREE.BoxGeometry(0.01, 0.01, 0.08), new THREE.MeshBasicMaterial({ color: 0xff1111 }));
    tongueLeft.position.set(-0.02, -0.04, 0.3);
    tongueLeft.rotation.y = 0.4;
    
    const tongueRight = tongueLeft.clone();
    tongueRight.position.x = 0.02;
    tongueRight.rotation.y = -0.4;
    
    this.serpentHead.add(skull, eyes, eyeR, tongueStem, tongueLeft, tongueRight);
    
    const headAngle = totalSegs * 0.45;
    this.serpentHead.position.set(Math.cos(headAngle) * 0.44, 0.5 + totalSegs * 0.05, Math.sin(headAngle) * 0.44);
    this.serpentHead.lookAt(-7.0, 0.5 + totalSegs * 0.05, 9.0);
    this.serpent.add(this.serpentHead);
    this.serpent.position.copy(this.centerTree.position);
    this.scene.add(this.serpent);
    
    // --- EAST GATE CHERUBIMS & FLAMING SWORD ---
    this.eastGateGroup = new THREE.Group();
    this.eastGateGroup.position.set(22, this.getTerrainHeight(22, 0), 0);
    this.eastGateGroup.visible = false; // Hidden until the driving out sequence
    
    const goldArmorMat = new THREE.MeshStandardMaterial({
      color: 0xffd700,
      metalness: 0.95,
      roughness: 0.1,
      emissive: 0xffb700,
      emissiveIntensity: 0.15
    });
    
    this.cherubimCharacters = [];
    for (let c = 0; c < 2; c++) {
      const cherubChar = new CharacterModel({
        name: `Cherub_${c + 1}`,
        character: 'cherub',
        gender: 'male',
        skinTone: 0xffdfa0,
        clothesColor: 0xd4af37,
        hairColor: 0xffd700,
        scale: 1.05
      });
      const cherubim = cherubChar.group;
      this.cherubimCharacters.push(cherubChar);
      
      // Large golden wings
      const wingL = new THREE.Mesh(new THREE.BoxGeometry(0.06, 1.6, 0.65), goldArmorMat);
      wingL.position.set(-0.4, 1.3, -0.2);
      wingL.rotation.y = 0.3;
      wingL.rotation.z = -0.25;
      
      const wingR = wingL.clone();
      wingR.position.x = 0.4;
      wingR.rotation.y = -0.3;
      wingR.rotation.z = 0.25;
      
      cherubim.add(wingL, wingR);
      cherubim.position.set(0, 0, c === 0 ? -2.8 : 2.8);
      cherubim.lookAt(0, 0, 0); // Looking inwards towards the path
      this.eastGateGroup.add(cherubim);
    }
    
    // Hovering Flaming Sword
    this.flamingSword = new THREE.Group();
    const blade = new THREE.Mesh(new THREE.BoxGeometry(0.08, 1.4, 0.24), new THREE.MeshStandardMaterial({
      color: 0xff3300,
      emissive: 0xff2200,
      emissiveIntensity: 3.0
    }));
    blade.position.y = 0.8;
    blade.castShadow = true;
    
    const hilt = new THREE.Mesh(new THREE.BoxGeometry(0.45, 0.08, 0.12), goldArmorMat);
    hilt.position.y = 0.1;
    this.flamingSword.add(blade, hilt);
    this.flamingSword.position.set(0, 1.5, 0);
    this.eastGateGroup.add(this.flamingSword);
    
    this.scene.add(this.eastGateGroup);
    
    // Eve (NPC Companion)
    this.eve = new THREE.Group();
    // Eve (Sculpted PBR CharacterModel)
    this.eveCharacter = new CharacterModel({
      name: 'Eve',
      gender: 'female',
      skinTone: 0xf2cbac,
      hairColor: 0xd4a373,
      clothesColor: 0x6b705c
    });
    this.eve = this.eveCharacter.group;
    this.eve.position.set(-7.0, this.getTerrainHeight(-7.0, 9.0), 9.0);
    this.eve.lookAt(0, this.eve.position.y, 0);
    this.eve.visible = false;
    this.eveActive = false; // Flag to control follow logic
    this.scene.add(this.eve);
    
    // Adam (Player CharacterModel)
    this.adamCharacter = new CharacterModel({
      name: 'Adam',
      gender: 'male',
      skinTone: 0xdcb896,
      hairColor: 0x2b1d0c,
      clothesColor: 0x3d5a80
    });
    this.adam = this.adamCharacter.group;
    this.adam.position.set(-9.0, this.getTerrainHeight(-9.0, 9.0), 9.0);
    this.adam.lookAt(0, this.adam.position.y, 0);
    this.scene.add(this.adam);
    
    // Animals: 5 Distinct Named Creatures (Genesis 2:19-20) + Ambient Animals
    this.animalGroup = new THREE.Group();
    
    this.buildWorldColliders();
    const interactableCreatures = [
      { type: 'dove', name: 'Dove', icon: '🕊️', speed: 0, highBeacon: false, meshFn: () => this.createDoveMesh() },
      { type: 'sheep', name: 'Lamb', icon: '🐑', speed: 0.16, highBeacon: false, meshFn: () => this.createLambMesh() },
      { type: 'lion', name: 'Lion', icon: '🦁', speed: 0.18, highBeacon: false, meshFn: () => this.createLionMesh() },
      { type: 'deer', name: 'Stag', icon: '🦌', speed: 0.20, highBeacon: true, meshFn: () => this.createStagMesh() },
      { type: 'ox', name: 'Ox', icon: '🐂', speed: 0.15, highBeacon: true, meshFn: () => this.createOxMesh() }
    ];
    this.questPositions = placeQuestCreatures({ seed:'eden-name-animals-v1', count:5, center:{x:-9,z:9}, spawn:{x:-9,y:this.getTerrainHeight(-9,9),z:9}, minDist:28, maxDist:75, minSeparation:30, getTerrainHeight:(x,z)=>this.getTerrainHeight(x,z), colliders:this.colliders, scene:this.scene, avoidCenterRadius:12 });

    interactableCreatures.forEach((spec, idx) => {
      const pos = this.questPositions[idx] || {x:-8+idx*3,z:7+idx*2};
      const animal = spec.meshFn();
      const ay = this.getTerrainHeight(pos.x, pos.z);
      animal.position.set(pos.x, ay, pos.z);
      animal.lookAt(-9.0, ay, 9.0);
      animal.scale.setScalar(spec.type === 'dove' ? 1.0 : 0.95);
      animal.userData = { id: 'named_animal_'+spec.type, type: spec.type, name: spec.name, icon: spec.icon, isInteractable: true, named: false, wanderAngle: Math.random()*Math.PI*2, speed: spec.speed, cuePlayed:false };
      this.attachBeacon(animal, spec.highBeacon);
      animal.visible = false;
      this.animalGroup.add(animal);
    });

    // 2. Ambient Animals in the wider garden (radius 18 to 110)
    for (let i = 0; i < 25; i++) {
      const typeRoll = i % 4;
      let animal;
      let speed = 0.2;
      let aType = 'sheep';

      if (typeRoll === 0) {
        animal = this.createLambMesh();
        speed = 0.22;
        aType = 'sheep';
      } else if (typeRoll === 1) {
        animal = this.createLionMesh();
        speed = 0.32;
        aType = 'lion';
      } else if (typeRoll === 2) {
        animal = this.createStagMesh();
        speed = 0.35;
        aType = 'deer';
      } else {
        animal = this.createOxMesh();
        speed = 0.18;
        aType = 'ox';
      }

      const angle = Math.random() * Math.PI * 2;
      const radius = 18 + Math.random() * 95;
      const ax = Math.cos(angle) * radius;
      const az = Math.sin(angle) * radius;
      const ay = this.getTerrainHeight(ax, az);

      animal.position.set(ax, ay, az);
      animal.lookAt(0, ay, 0);
      animal.scale.setScalar(0.8 + Math.random() * 0.25);
      animal.userData = { type: aType, wanderAngle: Math.random() * Math.PI * 2, speed: speed, isInteractable: false };
      this.animalGroup.add(animal);
    }
    this.scene.add(this.animalGroup);
    
    // Event listeners
    window.addEventListener('resize', this.onWindowResize.bind(this));
    
    this.renderer.domElement.addEventListener('mousedown', this.onMouseDown.bind(this));
    window.addEventListener('mouseup', this.onMouseUp.bind(this));
    window.addEventListener('mousemove', this.onMouseMove.bind(this));

    // Mobile touch & click raycast trigger for recording/naming creatures
    this.renderer.domElement.addEventListener('pointerdown', (e) => {
      this.pointerStartX = e.clientX;
      this.pointerStartY = e.clientY;
    });
    this.renderer.domElement.addEventListener('pointerup', (e) => {
      const moved = Math.hypot(e.clientX - (this.pointerStartX || 0), e.clientY - (this.pointerStartY || 0));
      if (moved < 12) {
        this.handleClickOrTap(e.clientX, e.clientY);
      }
    });
    
    window.addEventListener('keydown', e => {
      this.keys[e.code] = true;
      if (e.code === 'KeyV' && !e.repeat) {
        this.toggleCameraMode();
      } else if (e.code === 'KeyT' && !e.repeat) {
        this.triggerPlayerAction('talking');
      } else if (e.code === 'KeyP' && !e.repeat) {
        this.triggerPlayerAction('pray');
      } else if (e.code === 'KeyJ' && !e.repeat) {
        this.triggerPlayerAction('jump');
      } else if (e.code === 'KeyK' && !e.repeat) {
        this.triggerPlayerAction('kicking');
      } else if (e.code === 'KeyR' && !e.repeat) {
        this.triggerPlayerAction('angry');
      }
    });
    window.addEventListener('keyup', e => this.keys[e.code] = false);
  }

  triggerPlayerAction(animName) {
    if (this.adamCharacter && this.adamCharacter.playAnimation) {
      const isLooping = (animName === 'talking' || animName === 'pray' || animName === 'praying');
      this.adamCharacter.playAnimation(animName, { loop: isLooping, clampWhenFinished: !isLooping, force: true });
    }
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
  

  buildWorldColliders() {
    this.colliders.clear();
    if (this.treeGroup) this.treeGroup.children.forEach(obj => { const pos=new THREE.Vector3(); obj.getWorldPosition(pos); this.colliders.insert(pos.x,pos.z,0.9,obj); });
    if (this.organicTrees?.positions) this.organicTrees.positions.forEach(p=>this.colliders.insert(p.x,p.z,p.r||0.9,this.organicTrees));
    this.scene.traverse(obj => { if (obj.userData?.colliderRadius) { const pos=new THREE.Vector3(); obj.getWorldPosition(pos); this.colliders.insert(pos.x,pos.z,obj.userData.colliderRadius,obj); } });
    if (this.debugMode) { if(this.debugColliderGroup){this.scene.remove(this.debugColliderGroup);} this.debugColliderGroup=createColliderDebugGroup(this.colliders); this.scene.add(this.debugColliderGroup); }
    if (this.debugMode && this.animalGroup) {
      if (this.debugCreatureGroup) this.scene.remove(this.debugCreatureGroup);
      const pts = this.animalGroup.children.filter(a=>a.userData?.isInteractable).map(a=>({x:a.position.x,y:a.position.y,z:a.position.z}));
      this.debugCreatureGroup = createCreatureDebugMarkers(pts, 0xff4444);
      this.scene.add(this.debugCreatureGroup);
    }
  }
  checkCollision(x,z,r=0.45){ return resolveCircleCollisions(x,z,r,this.colliders,this.collisionQuery); }
  applyCameraObstacleAvoidance(desired,target){ const dir=new THREE.Vector3().subVectors(desired,target); const dist=dir.length(); if(dist<0.001) return desired; dir.normalize(); const ray=new THREE.Raycaster(target,dir,0.5,dist); const obs=[]; if(this.treeGroup) obs.push(this.treeGroup); if(this.organicTrees?.group) obs.push(this.organicTrees.group); const hits=ray.intersectObjects(obs,true); if(hits.length){ return target.clone().add(dir.multiplyScalar(Math.max(0.8,hits[0].distance-0.35))); } return desired; }
  getTerrainHeight(x, z) {
    const h = Math.sin(x * 0.012) * Math.cos(z * 0.012) * 5.0 + 
              Math.sin(x * 0.06 + z * 0.04) * 1.2;
    return h + this.ground.position.y;
  }
  
  checkCollision(newX, newZ) {
    // Tree of Knowledge center check
    const dist = Math.sqrt(newX * newX + newZ * newZ);
    if (dist < 1.35) return true;
    return false;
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
  
  get eveArmL() { return (this.eveCharacter && this.eveCharacter.joints && this.eveCharacter.joints.shoulderLeft) || this.eve; }
  get eveArmR() { return (this.eveCharacter && this.eveCharacter.joints && this.eveCharacter.joints.shoulderRight) || this.eve; }
  get adamArmL() { return (this.adamCharacter && this.adamCharacter.joints && this.adamCharacter.joints.shoulderLeft) || this.adam; }
  get adamArmR() { return (this.adamCharacter && this.adamCharacter.joints && this.adamCharacter.joints.shoulderRight) || this.adam; }
  get adamBody() { return (this.adamCharacter && this.adamCharacter.joints && this.adamCharacter.joints.hip) || this.adam; }

  coverThemselves() {
    if (this.eveArmL && this.eveArmL.rotation) gsap.to(this.eveArmL.rotation, { z: 0.65, x: -0.3, duration: 1.5 });
    if (this.eveArmR && this.eveArmR.rotation) gsap.to(this.eveArmR.rotation, { z: -0.65, x: -0.3, duration: 1.5 });
    
    if (this.adamArmL && this.adamArmL.rotation) gsap.to(this.adamArmL.rotation, { z: 0.65, x: -0.3, duration: 1.5 });
    if (this.adamArmR && this.adamArmR.rotation) gsap.to(this.adamArmR.rotation, { z: -0.65, x: -0.3, duration: 1.5 });
  }

  async animateHiding() {
    return new Promise(resolve => {
      this.movementEnabled = false;
      const hideX = 10.0;
      const hideZ = -10.0;
      const hideY = this.getTerrainHeight(hideX, hideZ);

      this.adam.lookAt(hideX, hideY, hideZ);
      this.eve.lookAt(hideX + 1.2, hideY, hideZ + 0.8);

      if (this.adamCharacter && this.adamCharacter.playAnimation) {
        this.adamCharacter.playAnimation('run', { force: true });
      }
      if (this.eveCharacter && this.eveCharacter.playAnimation) {
        this.eveCharacter.playAnimation('run', { force: true });
      }

      gsap.to(this.adam.position, {
        x: hideX,
        z: hideZ,
        duration: 3.5,
        ease: 'power1.inOut',
        onUpdate: () => {
          this.adam.position.y = this.getTerrainHeight(this.adam.position.x, this.adam.position.z) + 0.02;
        },
        onComplete: () => {
          if (this.adamCharacter && this.adamCharacter.playAnimation) {
            this.adamCharacter.playAnimation('idle', { force: true });
          }
        }
      });

      gsap.to(this.eve.position, {
        x: hideX + 1.4,
        z: hideZ + 1.0,
        duration: 3.5,
        ease: 'power1.inOut',
        onUpdate: () => {
          this.eve.position.y = this.getTerrainHeight(this.eve.position.x, this.eve.position.z);
        },
        onComplete: () => {
          if (this.eveCharacter && this.eveCharacter.playAnimation) {
            this.eveCharacter.playAnimation('idle', { force: true });
          }
          this.coverThemselves();
          resolve();
        }
      });

      if (this.camera) {
        gsap.to(this.camera.position, {
          x: hideX - 4.5,
          y: hideY + 3.2,
          z: hideZ + 8.0,
          duration: 3.8,
          onUpdate: () => {
            this.camera.lookAt(hideX + 0.7, hideY + 1.2, hideZ + 0.5);
          }
        });
      }
    });
  }

  async animateGodCalling() {
    return new Promise(resolve => {
      const hideX = 10.0;
      const hideZ = -10.0;
      const hideY = this.getTerrainHeight(hideX, hideZ);

      if (this.presenceLight) {
        this.presenceLight.position.set(hideX, hideY + 16, hideZ);
        if (this.presenceLight.target) {
          this.presenceLight.target.position.set(hideX + 0.7, hideY, hideZ + 0.5);
        }
        gsap.to(this.presenceLight, { intensity: 3.5, duration: 2.0 });
        gsap.to(this.presenceLight, { angle: Math.PI / 4, duration: 2.0, onComplete: resolve });
      } else {
        resolve();
      }
    });
  }

  async animateExpulsion() {
    return new Promise(resolve => {
      this.eastGateGroup.visible = true;
      const gateX = 22.0;
      const gateZ = 0.0;

      this.adam.lookAt(gateX, this.adam.position.y, gateZ - 0.5);
      this.eve.lookAt(gateX, this.eve.position.y, gateZ + 0.5);

      if (this.adamCharacter && this.adamCharacter.playAnimation) {
        this.adamCharacter.playAnimation('walk', { force: true });
      }
      if (this.eveCharacter && this.eveCharacter.playAnimation) {
        this.eveCharacter.playAnimation('walk', { force: true });
      }

      gsap.to(this.adam.position, {
        x: gateX,
        z: gateZ - 0.8,
        duration: 5.5,
        ease: 'power1.inOut',
        onUpdate: () => {
          this.adam.position.y = this.getTerrainHeight(this.adam.position.x, this.adam.position.z) + 0.02;
        },
        onComplete: () => {
          if (this.adamCharacter && this.adamCharacter.playAnimation) {
            this.adamCharacter.playAnimation('idle', { force: true });
          }
        }
      });

      gsap.to(this.eve.position, {
        x: gateX,
        z: gateZ + 0.8,
        duration: 5.5,
        ease: 'power1.inOut',
        onUpdate: () => {
          this.eve.position.y = this.getTerrainHeight(this.eve.position.x, this.eve.position.z);
        },
        onComplete: () => {
          if (this.eveCharacter && this.eveCharacter.playAnimation) {
            this.eveCharacter.playAnimation('idle', { force: true });
          }
          resolve();
        }
      });

      if (this.camera) {
        gsap.to(this.camera.position, {
          x: 16.0,
          y: 4.0,
          z: 7.0,
          duration: 5.5,
          onUpdate: () => {
            this.camera.lookAt(gateX, 1.6, gateZ);
          }
        });
      }
    });
  }
  
  triggerTheFall() {
    this.isFallen = true;
    
    gsap.to(this.scene.background, { r: 0.1, g: 0.09, b: 0.14, duration: 6.0, ease: 'power2.inOut' });
    gsap.to(this.scene.fog.color, { r: 0.1, g: 0.09, b: 0.14, duration: 6.0, ease: 'power2.inOut' });
    gsap.to(this.scene.fog, { density: 0.012, duration: 6.0, ease: 'power2.inOut' });
    
    gsap.to(this.hemiLight, { intensity: 0.25, duration: 5.5, ease: 'power2.out' });
    gsap.to(this.sunLight, { intensity: 0.15, duration: 5.5, ease: 'power2.out' });
    
    gsap.to(this.groundMat.color, { r: 92/255, g: 79/255, b: 64/255, duration: 5.5 });
    
    this.riversGroup.children.forEach(river => {
      gsap.to(river.material.color, { r: 24/255, g: 26/255, b: 31/255, duration: 5.0 });
    });
    
    this.foliageGroup.children.forEach(fol => {
      gsap.to(fol.scale, { x: 0.1, y: 0.01, z: 0.1, duration: 4.0, ease: 'power2.in' });
    });
    
    this.treeGroup.children.forEach(tree => {
      const leavesMesh = tree.children[1];
      if (leavesMesh && leavesMesh.material) {
        gsap.to(leavesMesh.material.color, { r: 85/255, g: 68/255, b: 51/255, duration: 5.0 });
      }
    });
    
    gsap.to(this.cLeavesMat.color, { r: 56/255, g: 39/255, b: 24/255, duration: 5.0 });
    gsap.to(this.cLeavesGoldMat.color, { r: 40/255, g: 32/255, b: 20/255, duration: 5.0 });
    
    this.forbiddenFruits.children.forEach(fruit => {
      gsap.to(fruit.material, { emissiveIntensity: 0.0, duration: 3.5 });
      gsap.to(fruit.material.color, { r: 0.15, g: 0.05, b: 0.1, duration: 4.0 });
    });
    
    this.animalGroup.children.forEach(animal => {
      animal.userData.speed *= 2.6;
      const angle = Math.atan2(animal.position.z, animal.position.x);
      animal.userData.wanderAngle = angle + (Math.random() - 0.5) * 0.5;
    });
  }
  
  unlockControls() {
    this.movementEnabled = true;
    this.targetYaw = Math.PI;
    this.targetPitch = -0.15;
  }
  
  async animateNamingAnimals() {
    return new Promise(resolve => {
      // Adam gestures/talks and raises his arm to point safely
      if (this.adamCharacter && this.adamCharacter.playAnimation) {
        this.adamCharacter.playAnimation('talking', { loop: true });
      }
      if (this.adamArmR && this.adamArmR.rotation) {
        gsap.to(this.adamArmR.rotation, { x: -1.2, z: -0.2, duration: 1.5 });
      }
      
      // Get a couple of animals from the scene
      const animalsToName = (this.animalGroup && this.animalGroup.children) ? this.animalGroup.children.slice(0, 3) : [];
      
      animalsToName.forEach((animal, index) => {
        // Move them towards Adam
        const targetX = this.adam.position.x + (Math.cos(index * 2) * 2.5);
        const targetZ = this.adam.position.z + (Math.sin(index * 2) * 2.5);
        
        gsap.to(animal.position, {
          x: targetX,
          z: targetZ,
          duration: 3.0 + index,
          onUpdate: () => {
            animal.position.y = this.getTerrainHeight(animal.position.x, animal.position.z);
            animal.lookAt(this.adam.position.x, animal.position.y, this.adam.position.z);
          }
        });
      });
      
      // Adam lowers arm and returns to idle
      setTimeout(() => {
        if (this.adamArmR && this.adamArmR.rotation) {
          gsap.to(this.adamArmR.rotation, { x: 0.1, z: 0, duration: 1.5 });
        }
        if (this.adamCharacter && this.adamCharacter.playAnimation) {
          this.adamCharacter.playAnimation('idle');
        }
        resolve();
      }, 5000);
    });
  }

  async animateDeepSleep() {
    return new Promise(resolve => {
      // Adam lies down / sleep pose
      if (this.adamCharacter && this.adamCharacter.playAnimation) {
        this.adamCharacter.playAnimation('female_laying', { loop: true });
      }
      if (this.adamBody && this.adamBody.rotation) {
        gsap.to(this.adamBody.rotation, { z: Math.PI / 2, duration: 2.5, ease: 'power2.inOut' });
      }
      if (this.adam && this.adam.position) {
        gsap.to(this.adam.position, { 
          y: this.getTerrainHeight(this.adam.position.x, this.adam.position.z) + 0.25, 
          duration: 2.5, 
          ease: 'power2.inOut',
          onComplete: resolve
        });
      } else {
        resolve();
      }
      
      // Dim the lights slightly to simulate deep sleep focus
      if (this.sunLight) {
        gsap.to(this.sunLight, { intensity: 0.6, duration: 2.5 });
      }
    });
  }

  async animateCreationOfEve() {
    return new Promise(resolve => {
      // Golden divine glow on Adam's side
      const glowGeo = new THREE.SphereGeometry(1.2, 32, 32);
      const glowMat = new THREE.MeshBasicMaterial({ color: 0xffeebb, transparent: true, opacity: 0.0, blending: THREE.AdditiveBlending });
      const glow = new THREE.Mesh(glowGeo, glowMat);
      if (this.adam) {
        glow.position.copy(this.adam.position);
        glow.position.y += 0.5;
      }
      this.scene.add(glow);

      gsap.to(glowMat, { opacity: 0.9, duration: 3.0, yoyo: true, repeat: 1 });
      gsap.to(glow.scale, { x: 2.5, y: 2.5, z: 2.5, duration: 6.0 });

      // After 3 seconds (peak of glow), Eve appears
      setTimeout(() => {
        if (this.eve && this.adam) {
          this.eve.position.set(this.adam.position.x + 1.8, this.getTerrainHeight(this.adam.position.x + 1.8, this.adam.position.z), this.adam.position.z);
          this.eve.lookAt(this.adam.position.x, this.eve.position.y, this.adam.position.z);
          this.eve.visible = true;
        }
        if (this.eveCharacter && this.eveCharacter.playAnimation) {
          this.eveCharacter.playAnimation('idle');
        }
        
        // Restore lights
        if (this.sunLight) {
          gsap.to(this.sunLight, { intensity: 1.45, duration: 3.0 });
        }
      }, 3000);
      
      // Cleanup glow and wake Adam up
      setTimeout(() => {
        this.scene.remove(glow);
        this.eveActive = true; // start following logic
        
        // Adam wakes up and stands
        if (this.adamCharacter && this.adamCharacter.playAnimation) {
          this.adamCharacter.playAnimation('idle');
        }
        if (this.adamBody && this.adamBody.rotation) {
          gsap.to(this.adamBody.rotation, { z: 0, duration: 2.5, ease: 'power2.out' });
        }
        if (this.adam && this.adam.position) {
          gsap.to(this.adam.position, { 
            y: this.getTerrainHeight(this.adam.position.x, this.adam.position.z) + 1.0, 
            duration: 2.5, 
            ease: 'power2.out',
            onComplete: resolve
          });
        } else {
          resolve();
        }
      }, 6000);
    });
  }
  
  update(time, dt) {
    const elapsed = time;
    
    // Wave animation on rivers
    this.riversGroup.children.forEach(river => {
      const riverPos = river.geometry.attributes.position;
      for (let i = 0; i < riverPos.count; i++) {
        const x = riverPos.getX(i);
        const z = riverPos.getZ(i);
        const wave = Math.sin(x * 0.04 + elapsed * 0.8) * Math.cos(z * 0.04 + elapsed * 0.7) * 0.18;
        riverPos.setY(i, wave);
      }
      river.geometry.computeVertexNormals();
      riverPos.needsUpdate = true;
    });
    
    // Pulse Knowledge fruits
    if (this.forbiddenFruits && !this.isFallen) {
      this.forbiddenFruits.children.forEach((fruit, idx) => {
        const scaleVal = 1.0 + Math.sin(elapsed * 2.5 + idx) * 0.12;
        fruit.scale.setScalar(scaleVal);
        fruit.material.emissiveIntensity = 0.85 + Math.sin(elapsed * 2.5 + idx) * 0.15;
      });
    }
    
    // Slither serpent
    if (this.serpent && !this.isFallen) {
      const totalSegs = 28;
      this.serpent.children.forEach((seg, idx) => {
        if (idx < totalSegs) {
          const ang = idx * 0.45 + Math.sin(elapsed * 2.0 - idx * 0.15) * 0.08;
          seg.position.x = Math.cos(ang) * 0.42;
          seg.position.z = Math.sin(ang) * 0.42;
        }
      });
      const headAngle = totalSegs * 0.45 + Math.sin(elapsed * 2.0 - totalSegs * 0.15) * 0.05;
      this.serpentHead.position.set(Math.cos(headAngle) * 0.44, 0.5 + totalSegs * 0.05, Math.sin(headAngle) * 0.44);
    }
    
    // Animal wanders, beacon animations, and proximity naming
    if (this.animalGroup.visible) {
      this.animalGroup.children.forEach((animal, idx) => {
        // Animate hovering beacon above interactable creatures
        if (animal.userData && animal.userData.beacon) {
          animal.userData.beacon.rotation.y = elapsed * 2.5;
          animal.userData.beacon.position.y = (animal.userData.type === 'dove' ? 1.05 : 1.35) + Math.sin(elapsed * 3.5 + idx) * 0.08;
        }

        // Proximity auto-naming when Adam walks close to an unnamed creature
        if (this.isNamingModeActive && this.adam && animal.userData && animal.userData.isInteractable && !animal.userData.named) {
          const dist = this.adam.position.distanceTo(animal.position);
          if (dist < 3.8) {
            this.nameAnimal(animal);
          }
        }

        const speed = animal.userData.speed || 0;
        if (speed > 0) {
          if (!this.isFallen && Math.random() < 0.015) {
            animal.userData.wanderAngle += (Math.random() - 0.5) * 2.0;
          }
          
          const dtMove = dt * speed;
          const dx = Math.sin(animal.userData.wanderAngle) * dtMove;
          const dz = Math.cos(animal.userData.wanderAngle) * dtMove;
          
          const newX = animal.position.x + dx;
          const newZ = animal.position.z + dz;
          
          const dist = Math.sqrt(newX * newX + newZ * newZ);
          if (dist > 3 && dist < 210) {
            animal.position.x = newX;
            animal.position.z = newZ;
            animal.position.y = this.getTerrainHeight(newX, newZ);
            animal.lookAt(newX + dx * 10, animal.position.y, newZ + dz * 10);
          } else {
            animal.userData.wanderAngle += Math.PI;
          }
        }
      });
    }
    
    // --- Companion Eve Follow System ---
    if (!this.isFallen && this.eveActive) {
      const distToAdam = this.eve.position.distanceTo(this.adam.position);
      
      if (distToAdam > 2.8) {
        this.eve.lookAt(this.adam.position.x, this.eve.position.y, this.adam.position.z);
        
        const walkSpeed = 1.6 * dt;
        const dir = new THREE.Vector3().subVectors(this.adam.position, this.eve.position);
        dir.y = 0;
        dir.normalize().multiplyScalar(walkSpeed);
        
        this.eve.position.add(dir);
        this.eve.position.y = this.getTerrainHeight(this.eve.position.x, this.eve.position.z);
        
        if (this.eveCharacter) {
          if (this.eveCharacter.mixer) {
            this.eveCharacter.playAnimation('walk');
          } else if (this.eveCharacter.joints) {
            const swing = Math.sin(elapsed * 8.5) * 0.4;
            if (this.eveCharacter.joints.hipLeft) this.eveCharacter.joints.hipLeft.rotation.x = swing;
            if (this.eveCharacter.joints.hipRight) this.eveCharacter.joints.hipRight.rotation.x = -swing;
          }
        }
      } else {
        this.eve.lookAt(this.adam.position.x, this.eve.position.y, this.adam.position.z);
        if (this.eveCharacter) {
          if (this.eveCharacter.mixer) {
            const active = this.eveCharacter.activeActionName;
            if (!active || !['talking', 'pray', 'praying', 'jump', 'kicking', 'angry'].includes(active)) {
              this.eveCharacter.playAnimation('idle');
            }
          }
        }
      }
    }
    
    // Move the divine presence light target
    if (this.presenceLight && this.presenceLight.intensity > 0) {
      this.presenceLight.target.position.x = Math.sin(elapsed * 1.5) * 4.5;
      this.presenceLight.target.position.z = Math.cos(elapsed * 1.5) * 4.5;
    }
    
    // Rotate Flaming Sword
    if (this.eastGateGroup.visible && this.flamingSword) {
      this.flamingSword.rotation.y += dt * 4.5; // rapid spin
      this.flamingSword.position.y = 1.5 + Math.sin(elapsed * 3.5) * 0.15; // float bobbing
    }
    
    // Smooth camera rotation
    this.yaw += (this.targetYaw - this.yaw) * 0.1;
    this.pitch += (this.targetPitch - this.pitch) * 0.1;
    
    // WASD / Arrow keys movement processing
    if (this.movementEnabled) {
      const joyDist = (this.joystickVector && this.joystickVector.lengthSq() > 0) ? this.joystickVector.length() : 0;
      const isRunning = !!(this.keys['ShiftLeft'] || this.keys['ShiftRight'] || this.keys['Shift'] || joyDist > 0.72);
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
        
        const newX = this.adam.position.x + move.x;
        const newZ = this.adam.position.z + move.z;
        
        const next=this.checkCollision(newX,newZ,0.45);
        this.adam.position.x=next.x; this.adam.position.z=next.z;
        this.adam.position.y = this.getTerrainHeight(this.adam.position.x, this.adam.position.z) + 0.02;
        
        const targetAngle = Math.atan2(move.x, move.z);
        this.adam.rotation.y = targetAngle;
        
        if (this.adamCharacter) {
          if (this.adamCharacter.playAnimation) {
            const targetAnim = isRunning ? 'run' : 'walk';
            if (this.adamCharacter.activeActionName !== targetAnim) {
              this.adamCharacter.playAnimation(targetAnim, { force: true });
            }
          } else if (this.adamCharacter.joints) {
            const swing = Math.sin(elapsed * (isRunning ? 14.0 : 9.0)) * 0.42;
            if (this.adamCharacter.joints.hipLeft) this.adamCharacter.joints.hipLeft.rotation.x = swing;
            if (this.adamCharacter.joints.hipRight) this.adamCharacter.joints.hipRight.rotation.x = -swing;
            if (this.adamCharacter.joints.shoulderLeft) this.adamCharacter.joints.shoulderLeft.rotation.x = -swing;
            if (this.adamCharacter.joints.shoulderRight) this.adamCharacter.joints.shoulderRight.rotation.x = swing;
          }
        }
      } else {
        if (this.adamCharacter) {
          if (this.adamCharacter.playAnimation) {
            const active = this.adamCharacter.activeActionName;
            if (active !== 'idle') {
              // Return to idle if we were moving, or if an action has concluded
              if (active === 'walk' || active === 'run' || active === 'talking' || (!['pray', 'praying', 'jump', 'kicking', 'angry'].includes(active) && !this.adamCharacter.isOneShotPlaying)) {
                this.adamCharacter.playAnimation('idle');
              }
            }
          } else if (this.adamCharacter.joints) {
            if (this.adamCharacter.joints.hipLeft) this.adamCharacter.joints.hipLeft.rotation.x *= 0.85;
            if (this.adamCharacter.joints.hipRight) this.adamCharacter.joints.hipRight.rotation.x *= 0.85;
          }
        }
      }
    } else {
      // Movement disabled: ensure Adam returns to idle if he was walking or running
      if (this.adamCharacter && this.adamCharacter.playAnimation) {
        const active = this.adamCharacter.activeActionName;
        if (active === 'walk' || active === 'run') {
          this.adamCharacter.playAnimation('idle');
        }
      }
    }
    
    if (this.isNamingModeActive && !this.questHintShown && this.questStartTime && (performance.now()-this.questStartTime>60000)) {
      const remaining = this.animalGroup?this.animalGroup.children.filter(a=>a.userData?.isInteractable && !a.userData.named):[];
      if (remaining.length && typeof window.showInstructionBanner==='function') {
        const nearest = remaining.sort((a,b)=>a.position.distanceTo(this.adam.position)-b.position.distanceTo(this.adam.position))[0];
        const dir=new THREE.Vector3().subVectors(nearest.position,this.adam.position); dir.y=0; dir.normalize();
        const camF=new THREE.Vector3(); this.camera.getWorldDirection(camF); camF.y=0; camF.normalize();
        const dot=camF.dot(dir); const cross=camF.x*dir.z-camF.z*dir.x;
        const hint = dot>0.5?'ahead':(dot<-0.5?'behind you':(cross>0?'to your right':'to your left'));
        window.showInstructionBanner('<span class="goal-tag">Hint</span> Listen closely... a creature stirs ' + hint + '.'); this.questHintShown=true;
      }
    }
    this._fpsAccum+=dt; this._fpsFrames++; if(this._fpsAccum>=0.5){ this._fps=Math.round(this._fpsFrames/this._fpsAccum); this._fpsAccum=0; this._fpsFrames=0; if(this.debugMode){ const found=this.animalGroup?this.animalGroup.children.filter(a=>a.userData?.isInteractable&&a.userData.named).length:0; updateDebugOverlay(['FPS: '+this._fps,'Quest: '+found+'/5','Colliders: '+(this.colliders?.cells?.size||0)+' cells']); }}
    // Update modular models
    if (this.grassField) this.grassField.update(elapsed);
    if (this.organicTrees) this.organicTrees.update(dt, elapsed);
    if (this.adamCharacter) this.adamCharacter.update(dt, elapsed);
    if (this.eveCharacter) this.eveCharacter.update(dt, elapsed);
    if (this.cherubimCharacters) this.cherubimCharacters.forEach(c => c.update(dt, elapsed));
    
    if (this.cameraMode === 'firstPerson') {
      this.adam.visible = false;
      const eyePos = new THREE.Vector3(this.adam.position.x, this.adam.position.y + 1.65, this.adam.position.z);
      this.camera.position.lerp(eyePos, 0.25);
      
      const forwardDir = new THREE.Vector3(
        -Math.sin(this.yaw) * Math.cos(this.pitch),
        -Math.sin(this.pitch),
        -Math.cos(this.yaw) * Math.cos(this.pitch)
      );
      const lookTarget = eyePos.clone().add(forwardDir.multiplyScalar(10.0));
      this.camera.lookAt(lookTarget);
    } else {
      this.adam.visible = true;
      const springArmDist = 5.0;
      const camOffset = new THREE.Vector3(
        Math.sin(this.yaw) * Math.cos(this.pitch) * springArmDist,
        Math.sin(this.pitch) * springArmDist + 2.2, // Elevated height to stay clear of grass
        Math.cos(this.yaw) * Math.cos(this.pitch) * springArmDist
      );
      
      const targetCamPos = this.adam.position.clone().add(camOffset);
      this.camera.position.lerp(targetCamPos, 0.15);
      
      const lookTarget = new THREE.Vector3(this.adam.position.x, this.adam.position.y + 1.4, this.adam.position.z);
      this.camera.lookAt(lookTarget);
    }
    
    if (this.postFX) {
      this.postFX.render();
    } else {
      
    // Safety: keep active player above terrain
    const _p = this.adam || this.noah;
    if (_p && this.getTerrainHeight) {
      const ty = this.getTerrainHeight(_p.position.x, _p.position.z);
      if (_p.position.y < ty - 2) _p.position.y = ty + 0.05;
      if (_p.position.y > ty + 8) _p.position.y = ty + 0.05;
    }
    this.renderer.render(this.scene, this.camera);
    }
  }

  createLionMesh() {
    const group = new THREE.Group();
    const bodyMat = new THREE.MeshStandardMaterial({ color: 0xd6993a, roughness: 0.8 });
    const body = new THREE.Mesh(new THREE.BoxGeometry(0.65, 0.55, 1.2), bodyMat);
    body.position.y = 0.65;
    body.castShadow = true;
    group.add(body);

    const head = new THREE.Mesh(new THREE.BoxGeometry(0.36, 0.36, 0.42), bodyMat);
    head.position.set(0, 0.95, 0.58);
    head.castShadow = true;
    group.add(head);

    const maneMat = new THREE.MeshStandardMaterial({ color: 0x4a2a14, roughness: 0.9 });
    const mane = new THREE.Mesh(new THREE.CylinderGeometry(0.44, 0.52, 0.62, 8), maneMat);
    mane.position.set(0, 0.95, 0.44);
    mane.rotation.x = Math.PI / 3;
    mane.castShadow = true;
    group.add(mane);

    const legGeo = new THREE.CylinderGeometry(0.08, 0.08, 0.55, 5);
    const legPositions = [[-0.25, 0.28, 0.38], [0.25, 0.28, 0.38], [-0.25, 0.28, -0.38], [0.25, 0.28, -0.38]];
    legPositions.forEach(pos => {
      const leg = new THREE.Mesh(legGeo, bodyMat);
      leg.position.set(...pos);
      group.add(leg);
    });

    const tail = new THREE.Mesh(new THREE.CylinderGeometry(0.03, 0.03, 0.6, 4), bodyMat);
    tail.position.set(0, 0.65, -0.7);
    tail.rotation.x = -Math.PI / 4;
    group.add(tail);
    return group;
  }

  createLambMesh() {
    const group = new THREE.Group();
    const woolMat = new THREE.MeshStandardMaterial({ color: 0xf5f5f5, roughness: 0.95, flatShading: true });
    const body = new THREE.Mesh(new THREE.SphereGeometry(0.48, 6, 6), woolMat);
    body.scale.set(1.3, 1.0, 1.0);
    body.position.y = 0.58;
    body.castShadow = true;
    group.add(body);

    const faceMat = new THREE.MeshStandardMaterial({ color: 0x2b2520, roughness: 0.9 });
    const head = new THREE.Mesh(new THREE.SphereGeometry(0.18, 5, 5), faceMat);
    head.position.set(0, 0.78, 0.55);
    group.add(head);

    const earL = new THREE.Mesh(new THREE.BoxGeometry(0.14, 0.04, 0.06), faceMat);
    earL.position.set(-0.18, 0.82, 0.52);
    earL.rotation.z = -0.3;
    const earR = new THREE.Mesh(new THREE.BoxGeometry(0.14, 0.04, 0.06), faceMat);
    earR.position.set(0.18, 0.82, 0.52);
    earR.rotation.z = 0.3;
    group.add(earL, earR);

    const legGeo = new THREE.CylinderGeometry(0.05, 0.05, 0.48, 4);
    const legPositions = [[-0.2, 0.24, 0.28], [0.2, 0.24, 0.28], [-0.2, 0.24, -0.28], [0.2, 0.24, -0.28]];
    legPositions.forEach(pos => {
      const leg = new THREE.Mesh(legGeo, faceMat);
      leg.position.set(...pos);
      group.add(leg);
    });
    return group;
  }

  createOxMesh() {
    const group = new THREE.Group();
    const oxMat = new THREE.MeshStandardMaterial({ color: 0x5a2d12, roughness: 0.85 });
    const body = new THREE.Mesh(new THREE.BoxGeometry(0.8, 0.75, 1.5), oxMat);
    body.position.y = 0.75;
    body.castShadow = true;
    group.add(body);

    const hump = new THREE.Mesh(new THREE.SphereGeometry(0.35, 5, 5), oxMat);
    hump.position.set(0, 1.15, 0.25);
    group.add(hump);

    const head = new THREE.Mesh(new THREE.BoxGeometry(0.42, 0.42, 0.48), oxMat);
    head.position.set(0, 0.95, 0.85);
    group.add(head);

    const hornMat = new THREE.MeshStandardMaterial({ color: 0xdfc99c, roughness: 0.4 });
    const hornL = new THREE.Mesh(new THREE.ConeGeometry(0.08, 0.42, 5), hornMat);
    hornL.position.set(-0.24, 1.25, 0.78);
    hornL.rotation.z = 0.65;
    hornL.rotation.x = -0.3;
    const hornR = new THREE.Mesh(new THREE.ConeGeometry(0.08, 0.42, 5), hornMat);
    hornR.position.set(0.24, 1.25, 0.78);
    hornR.rotation.z = -0.65;
    hornR.rotation.x = -0.3;
    group.add(hornL, hornR);

    const legGeo = new THREE.CylinderGeometry(0.09, 0.08, 0.65, 5);
    const legPositions = [[-0.3, 0.32, 0.5], [0.3, 0.32, 0.5], [-0.3, 0.32, -0.5], [0.3, 0.32, -0.5]];
    legPositions.forEach(pos => {
      const leg = new THREE.Mesh(legGeo, oxMat);
      leg.position.set(...pos);
      group.add(leg);
    });
    return group;
  }

  createStagMesh() {
    const group = new THREE.Group();
    const stagMat = new THREE.MeshStandardMaterial({ color: 0xb57845, roughness: 0.8 });
    const body = new THREE.Mesh(new THREE.BoxGeometry(0.52, 0.55, 1.15), stagMat);
    body.position.y = 0.75;
    body.castShadow = true;
    group.add(body);

    const neck = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.16, 0.55, 5), stagMat);
    neck.position.set(0, 1.05, 0.45);
    neck.rotation.x = -0.4;
    const head = new THREE.Mesh(new THREE.BoxGeometry(0.22, 0.22, 0.32), stagMat);
    head.position.set(0, 1.32, 0.58);
    group.add(neck, head);

    const antlerMat = new THREE.MeshStandardMaterial({ color: 0xd8ceb5, roughness: 0.7 });
    for (let s of [-1, 1]) {
      const beam = new THREE.Mesh(new THREE.CylinderGeometry(0.03, 0.04, 0.48, 4), antlerMat);
      beam.position.set(s * 0.14, 1.55, 0.52);
      beam.rotation.z = s * -0.4;
      const tine = new THREE.Mesh(new THREE.CylinderGeometry(0.02, 0.025, 0.22, 4), antlerMat);
      tine.position.set(s * 0.22, 1.65, 0.56);
      tine.rotation.z = s * -0.8;
      group.add(beam, tine);
    }

    const legGeo = new THREE.CylinderGeometry(0.05, 0.04, 0.75, 4);
    const legPositions = [[-0.2, 0.38, 0.42], [0.2, 0.38, 0.42], [-0.2, 0.38, -0.42], [0.2, 0.38, -0.42]];
    legPositions.forEach(pos => {
      const leg = new THREE.Mesh(legGeo, stagMat);
      leg.position.set(...pos);
      group.add(leg);
    });
    return group;
  }

  createDoveMesh() {
    const group = new THREE.Group();
    const rockMat = new THREE.MeshStandardMaterial({ color: 0x586354, roughness: 0.95 });
    const rock = new THREE.Mesh(new THREE.CylinderGeometry(0.38, 0.5, 0.45, 6), rockMat);
    rock.position.y = 0.22;
    rock.castShadow = true;
    group.add(rock);

    const doveMat = new THREE.MeshStandardMaterial({ color: 0xffffff, roughness: 0.6 });
    const body = new THREE.Mesh(new THREE.SphereGeometry(0.22, 6, 6), doveMat);
    body.position.set(0, 0.55, 0);
    body.scale.set(0.9, 0.85, 1.3);
    const head = new THREE.Mesh(new THREE.SphereGeometry(0.11, 5, 5), doveMat);
    head.position.set(0, 0.72, 0.16);

    const beak = new THREE.Mesh(new THREE.ConeGeometry(0.035, 0.1, 4), new THREE.MeshStandardMaterial({ color: 0xffcc00 }));
    beak.position.set(0, 0.7, 0.28);
    beak.rotation.x = Math.PI / 2;

    const wingL = new THREE.Mesh(new THREE.BoxGeometry(0.42, 0.03, 0.18), doveMat);
    wingL.position.set(-0.26, 0.6, 0);
    wingL.rotation.z = -0.25;
    const wingR = new THREE.Mesh(new THREE.BoxGeometry(0.42, 0.03, 0.18), doveMat);
    wingR.position.set(0.26, 0.6, 0);
    wingR.rotation.z = 0.25;
    group.add(body, head, beak, wingL, wingR);
    return group;
  }

  attachBeacon(animal, isHigh = false) {
    const beaconHolder = new THREE.Group();
    beaconHolder.position.y = isHigh ? 1.6 : 1.35;

    // 1. Tall 12-meter vertical golden pillar of light visible from afar
    const pillarGeo = new THREE.CylinderGeometry(0.3, 0.45, 12, 16, 1, true);
    const pillarMat = new THREE.MeshBasicMaterial({
      color: 0xffe680,
      transparent: true,
      opacity: 0.55,
      side: THREE.DoubleSide,
      blending: THREE.AdditiveBlending,
      depthWrite: false
    });
    const pillar = new THREE.Mesh(pillarGeo, pillarMat);
    pillar.position.y = 6.0;
    beaconHolder.add(pillar);

    // 2. Pulsing golden halo ring
    const ringGeo = new THREE.RingGeometry(0.55, 0.78, 16);
    const ringMat = new THREE.MeshBasicMaterial({
      color: 0xffd700,
      side: THREE.DoubleSide,
      transparent: true,
      opacity: 0.85
    });
    const ring = new THREE.Mesh(ringGeo, ringMat);
    ring.rotation.x = Math.PI / 2;
    ring.position.y = 2.2;
    beaconHolder.add(ring);

    // 3. Floating brilliant golden star octahedron
    const starGeo = new THREE.OctahedronGeometry(0.34);
    const starMat = new THREE.MeshStandardMaterial({
      color: 0xffea00,
      emissive: 0xffaa00,
      emissiveIntensity: 3.2,
      roughness: 0.15
    });
    const star = new THREE.Mesh(starGeo, starMat);
    star.position.y = 2.2;
    beaconHolder.add(star);

    animal.add(beaconHolder);
    animal.userData.beaconHolder = beaconHolder;
    animal.userData.beaconPillar = pillar;
    animal.userData.beaconStar = star;
    animal.userData.beaconRing = ring;
    animal.userData.beacon = star;
  }

  startNamingMode() {
    this.isNamingModeActive = true;
    this.namedCount = 0;
    this.questStartTime = performance.now();
    this.questHintShown = false;
    this.unlockControls();
    this.targetPitch = 0.22;
    if (this.animalGroup) {
      this.animalGroup.children.forEach(animal => {
        if (animal.userData && animal.userData.isInteractable) {
          animal.userData.named = false;
          if (animal.userData.beaconPillar) {
            animal.userData.beaconPillar.material.opacity = 0.55;
          }
        }
      });
    }
  }

  nameAnimal(animal) {
    if (!animal || !animal.userData || animal.userData.named || !this.isNamingModeActive) return;
    
    animal.userData.named = true;
    this.namedCount = (this.namedCount || 0) + 1;
    
    // Play naming chime sound
    if (typeof window.playNamingChime === 'function') {
      window.playNamingChime();
    }
    
    // Stop animal movement, orient towards Adam
    animal.userData.speed = 0;
    if (this.adam) {
      animal.lookAt(this.adam.position.x, animal.position.y, this.adam.position.z);
    }
    
    // Adam gestures towards animal
    this.pointAtAnimal(animal);
    
    // Fade out beacon pillar, turn star and ring green/gold celebration halo
    if (animal.userData.beaconPillar) {
      gsap.to(animal.userData.beaconPillar.material, { opacity: 0, duration: 0.8 });
    }
    if (animal.userData.beaconStar) {
      animal.userData.beaconStar.material.color.setHex(0x55ff77);
      animal.userData.beaconStar.material.emissive.setHex(0x22ee44);
      animal.userData.beaconStar.material.emissiveIntensity = 2.5;
    }
    if (animal.userData.beaconRing) {
      animal.userData.beaconRing.material.color.setHex(0x55ff77);
    }

    // Spawn 3D golden pill name tag sprite
    this.spawnAnimalNameTag(animal);
    
    // Speech bubble from Adam
    const speechBubbleEl = document.getElementById('speech-bubble');
    if (speechBubbleEl) {
      speechBubbleEl.innerHTML = `<strong>Adam</strong><br><em>"I name thee ${animal.userData.icon} ${animal.userData.name}!"</em>`;
      speechBubbleEl.style.display = 'block';
      setTimeout(() => {
        if (speechBubbleEl && this.namedCount < 5) speechBubbleEl.style.display = 'none';
      }, 3000);
    }
    
    // Update Goal HUD banner
    if (typeof window.showInstructionBanner === 'function') {
      if (this.namedCount < 5) {
        window.showInstructionBanner(`<span class="goal-tag">🎯 GOAL</span> Walk through Eden and name 5 creatures (<span id="named-count">${this.namedCount}</span>/5) &mdash; ${animal.userData.icon} <strong>${animal.userData.name}</strong> recorded!`);
      } else {
        window.showInstructionBanner(`<span class="goal-tag">✨ COMPLETED</span> <strong>All 5 creatures named!</strong><br><span style="font-size:12px;opacity:0.9">"And Adam gave names to all... but for Adam there was not found an help meet for him."</span>`);
        
        // Wait 2 seconds, then transition to falling asleep story scene!
        setTimeout(() => {
          this.isNamingModeActive = false;
          if (typeof window.hideInstructionBanner === 'function') {
            window.hideInstructionBanner();
          }
          if (speechBubbleEl) speechBubbleEl.style.display = 'none';
          if (window.orchestrator && typeof window.orchestrator.next === 'function') {
            window.orchestrator.next();
          }
        }, 2000);
      }
    }
  }

  pointAtAnimal(animal) {
    if (!this.adam) return;
    this.adam.lookAt(animal.position.x, this.adam.position.y, animal.position.z);
    if (this.adamArmR && this.adamArmR.rotation) {
      gsap.to(this.adamArmR.rotation, { 
        x: -Math.PI / 2.2, 
        z: -0.2, 
        duration: 0.45, 
        yoyo: true, 
        repeat: 1,
        ease: 'power2.out' 
      });
    }
    if (this.adamCharacter && this.adamCharacter.playAnimation) {
      this.adamCharacter.playAnimation('talking');
      setTimeout(() => {
        if (this.adamCharacter && this.adamCharacter.playAnimation) {
          this.adamCharacter.playAnimation('idle');
        }
      }, 1200);
    }
  }

  spawnAnimalNameTag(animal) {
    const canvas = document.createElement('canvas');
    canvas.width = 256;
    canvas.height = 100;
    const ctx = canvas.getContext('2d');
    
    // Draw rounded background pill with golden border
    ctx.fillStyle = 'rgba(24, 16, 5, 0.94)';
    ctx.strokeStyle = '#f5c842';
    ctx.lineWidth = 4;
    ctx.beginPath();
    ctx.roundRect(8, 8, 240, 84, 20);
    ctx.fill();
    ctx.stroke();
    
    // Icon and Name
    ctx.font = 'bold 36px serif';
    ctx.fillStyle = '#ffffff';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.shadowColor = 'rgba(0,0,0,0.9)';
    ctx.shadowBlur = 6;
    ctx.fillText(`${animal.userData.icon} ${animal.userData.name}`, 128, 50);
    
    const texture = new THREE.CanvasTexture(canvas);
    const spriteMat = new THREE.SpriteMaterial({ map: texture, transparent: true, depthTest: true, depthWrite: false });
    const sprite = new THREE.Sprite(spriteMat);
    sprite.scale.set(0.2, 0.08, 0.2);
    sprite.position.set(0, animal.userData.type === 'dove' ? 0.95 : 1.35, 0);
    animal.add(sprite);
    
    // Animate sprite scale popping in with crisp proportion
    gsap.to(sprite.scale, { x: 1.05, y: 0.42, z: 1.0, duration: 0.45, ease: 'back.out(2)' });
  }

  raycastAnimal(clientX, clientY) {
    if (!this.animalGroup || !this.camera || !this.renderer) return null;
    const rect = this.renderer.domElement.getBoundingClientRect();
    const mouse = new THREE.Vector2(
      ((clientX - rect.left) / rect.width) * 2 - 1,
      -((clientY - rect.top) / rect.height) * 2 + 1
    );
    const raycaster = new THREE.Raycaster();
    raycaster.setFromCamera(mouse, this.camera);
    const intersects = raycaster.intersectObjects(this.animalGroup.children, true);
    if (intersects.length > 0) {
      let topObj = intersects[0].object;
      while (topObj.parent && topObj.parent !== this.animalGroup) {
        topObj = topObj.parent;
      }
      if (topObj && topObj.userData && topObj.userData.isInteractable) {
        return topObj;
      }
    }
    return null;
  }

  handleClickOrTap(clientX, clientY) {
    if (!this.isNamingModeActive) return false;
    const animal = this.raycastAnimal(clientX, clientY);
    if (animal && !animal.userData.named) {
      this.nameAnimal(animal);
      return true;
    }
    return false;
  }

  onWindowResize = () => {
    this.width = window.innerWidth;
    this.height = window.innerHeight;
    this.camera.aspect = this.width / this.height;
    this.camera.updateProjectionMatrix();
    this.renderer.setSize(this.width, this.height);
    if (this.postFX) this.postFX.setSize(this.width, this.height);
  };
}

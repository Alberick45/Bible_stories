import * as THREE from 'three';
import { orchestrator } from './scenes/SceneOrchestrator.js';
import { ttsEngine } from './tts/TTSEngine.js';
import { makeCacheKey } from './scenes/SceneData.js';
const SCENE_LOADERS = {
  creation: () => import('./chapters/genesis/creation-scene.js'),
  eden: () => import('./chapters/genesis/eden-scene.js'),
  cainabel: () => import('./chapters/genesis/cain-abel-scene.js'),
  noah: () => import('./chapters/genesis/noah-scene.js'),
  babel: () => import('./chapters/genesis/babel-scene.js'),
  abram: () => import('./chapters/genesis/abram-scene.js'),
  moriah: () => import('./chapters/genesis/moriah-scene.js'),
  bethel: () => import('./chapters/genesis/bethel-scene.js'),
};
async function createScene(sceneName, container) {
  const loader = SCENE_LOADERS[sceneName];
  if (!loader) throw new Error('Unknown scene: ' + sceneName);
  const mod = await loader();
  const Ctor = mod.CreationScene || mod.EdenScene || mod.CainAbelScene || mod.NoahScene || mod.BabelScene || mod.AbramScene || mod.MoriahScene || mod.BethelScene || Object.values(mod)[0];
  return new Ctor(container);
}
import { preloadSceneAssets } from './models/index.js';
import { stormAudio } from './audio/StormSoundEngine.js';
import gsap from 'gsap';

// Global variables for backward compatibility
window.activeSceneName = 'creation';
window.sceneEngine = null;
window.currentSequenceId = 0;
window.currentSpeed = 1;
window.isCinematicActive = false;

// DOM Elements
const canvasWrap = document.getElementById('canvas-wrap');
const narrationEl = document.getElementById('narration');
const hintEl = document.getElementById('continue-hint');
const nextBtn = document.getElementById('next-btn');
const orientationModal = document.getElementById('orientation-modal');
const portraitOptBtn = document.getElementById('portrait-opt-btn');
const orientationToggleBtn = document.getElementById('orientation-toggle-btn');
const dayLabelEl = document.getElementById('day-label');
const veilEl = document.getElementById('veil');
const movementHintEl = document.getElementById('movement-hint');
const scriptureLabelEl = document.getElementById('scripture-label');
const scrollPanelEl = document.getElementById('scroll-panel');
const closeScrollBtn = document.getElementById('close-scroll');
const scrollTitleEl = document.getElementById('scroll-title');
const scrollContentEl = document.getElementById('scroll-content');
const speechBubbleEl = document.getElementById('speech-bubble');
const speedToggleBtn = document.getElementById('speed-toggle-btn');
const skipBtn = document.getElementById('skip-btn');
const actionBarEl = document.getElementById('action-bar');
const joystickZoneEl = document.getElementById('joystick-zone');

// Hub elements
const hubToggleBtn = document.getElementById('hub-toggle-btn');
const hubPanelEl = document.getElementById('hub-panel');
const closeHubBtn = document.getElementById('close-hub');
const eraButtons = document.querySelectorAll('.era-btn, .era-card');

// Audio states
let audioContext = null;
let windGain = null;
let lowpassFilter = null;
let soundIntervals = [];

// Interactive checks
let interactiveInterval = null;

// Speech bubble target tracking
let bubbleTargetObject = null;

// ==========================================
// Sound & SFX Helpers
// ==========================================

function initWindAudio() {
  if (audioContext) return;
  
  const AudioCtx = window.AudioContext || window.webkitAudioContext;
  audioContext = new AudioCtx();
  
  // Create noise source
  const bufferSize = audioContext.sampleRate * 2.0; // 2 seconds
  const buffer = audioContext.createBuffer(1, bufferSize, audioContext.sampleRate);
  const data = buffer.getChannelData(0);
  for (let i = 0; i < bufferSize; i++) {
    data[i] = Math.random() * 2.0 - 1.0;
  }
  
  const noise = audioContext.createBufferSource();
  noise.buffer = buffer;
  noise.loop = true;
  
  // Filter for wind frequency
  lowpassFilter = audioContext.createBiquadFilter();
  lowpassFilter.type = 'lowpass';
  lowpassFilter.frequency.value = 350;
  lowpassFilter.Q.value = 1.0;
  
  windGain = audioContext.createGain();
  windGain.gain.value = 0.03;
  
  noise.connect(lowpassFilter);
  lowpassFilter.connect(windGain);
  windGain.connect(audioContext.destination);
  
  noise.start();
}

window.adjustWindIntensity = function(gainVal, freqVal, duration = 3) {
  if (!windGain || !lowpassFilter || !audioContext) return;
  const now = audioContext.currentTime;
  
  windGain.gain.setValueAtTime(windGain.gain.value, now);
  windGain.gain.exponentialRampToValueAtTime(Math.max(0.001, gainVal), now + duration);
  
  lowpassFilter.frequency.setValueAtTime(lowpassFilter.frequency.value, now);
  lowpassFilter.frequency.exponentialRampToValueAtTime(Math.max(50, freqVal), now + duration);
};

function startAmbientSoundLoops() {
  initWindAudio();
  
  const birdInterval = setInterval(() => {
    if (window.enableBirdSounds && audioContext) {
      playSyntheticBirdChirp();
    }
  }, 3500);
  
  const animalInterval = setInterval(() => {
    if (window.enableAnimalSounds && audioContext) {
      playSyntheticAnimalBleat();
    }
  }, 6200);
  
  soundIntervals.push(birdInterval, animalInterval);
}

function playSyntheticBirdChirp() {
  const osc = audioContext.createOscillator();
  const gainNode = audioContext.createGain();
  
  osc.type = 'sine';
  osc.connect(gainNode);
  gainNode.connect(audioContext.destination);
  
  const now = audioContext.currentTime;
  osc.frequency.setValueAtTime(1200, now);
  osc.frequency.exponentialRampToValueAtTime(2600, now + 0.08);
  osc.frequency.exponentialRampToValueAtTime(1400, now + 0.15);
  
  gainNode.gain.setValueAtTime(0, now);
  gainNode.gain.linearRampToValueAtTime(0.015, now + 0.02);
  gainNode.gain.exponentialRampToValueAtTime(0.001, now + 0.15);
  
  osc.start(now);
  osc.stop(now + 0.16);
}

function playSyntheticAnimalBleat() {
  const osc = audioContext.createOscillator();
  const gainNode = audioContext.createGain();
  
  osc.type = 'sawtooth';
  osc.connect(gainNode);
  gainNode.connect(audioContext.destination);
  
  const now = audioContext.currentTime;
  osc.frequency.setValueAtTime(220, now);
  osc.frequency.linearRampToValueAtTime(180, now + 0.35);
  
  gainNode.gain.setValueAtTime(0, now);
  gainNode.gain.linearRampToValueAtTime(0.012, now + 0.05);
  gainNode.gain.exponentialRampToValueAtTime(0.001, now + 0.4);
  
  osc.start(now);
  osc.stop(now + 0.45);
}

window.playQuestCue = function(kind='animal') {
  if (!audioContext) { const A = window.AudioContext || window.webkitAudioContext; if (A) audioContext = new A(); }
  if (!audioContext) return;
  if (audioContext.state === 'suspended') audioContext.resume();
  const now = audioContext.currentTime;
  const osc = audioContext.createOscillator();
  const gain = audioContext.createGain();
  osc.type = 'triangle';
  osc.frequency.setValueAtTime(kind==='bird'?1200:420, now);
  osc.frequency.exponentialRampToValueAtTime(kind==='bird'?900:260, now+0.18);
  gain.gain.setValueAtTime(0.0001, now);
  gain.gain.exponentialRampToValueAtTime(0.015, now+0.02);
  gain.gain.exponentialRampToValueAtTime(0.0001, now+0.22);
  osc.connect(gain); gain.connect(audioContext.destination);
  osc.start(now); osc.stop(now+0.24);
};

window.playNamingChime = function() {
  if (!audioContext) {
    const AudioCtx = window.AudioContext || window.webkitAudioContext;
    if (AudioCtx) audioContext = new AudioCtx();
  }
  if (!audioContext) return;
  if (audioContext.state === 'suspended') {
    audioContext.resume();
  }
  
  const notes = [523.25, 659.25, 783.99, 1046.50]; // C5, E5, G5, C6 (sacred major triad arpeggio)
  const now = audioContext.currentTime;
  
  notes.forEach((freq, idx) => {
    const osc = audioContext.createOscillator();
    const gainNode = audioContext.createGain();
    
    osc.type = 'sine';
    osc.frequency.setValueAtTime(freq, now + idx * 0.08);
    
    gainNode.gain.setValueAtTime(0, now + idx * 0.08);
    gainNode.gain.linearRampToValueAtTime(0.06, now + idx * 0.08 + 0.02);
    gainNode.gain.exponentialRampToValueAtTime(0.0001, now + idx * 0.08 + 0.85);

    osc.connect(gainNode);
    gainNode.connect(audioContext.destination);

    osc.start(now + idx * 0.08);
    osc.stop(now + idx * 0.08 + 0.9);
  });
};

function destroyActiveScene() {
  soundIntervals.forEach(id => clearInterval(id));
  soundIntervals = [];
  clearInterval(interactiveInterval);
  stormAudio.stopStorm();

  window.enableBirdSounds = false;
  window.enableAnimalSounds = false;
  bubbleTargetObject = null;
  if (speechBubbleEl) speechBubbleEl.style.display = 'none';
  if (narrationEl) narrationEl.classList.remove('show');
  if (hintEl) hintEl.classList.remove('show');
  if (nextBtn) nextBtn.classList.remove('show');
  if (actionBarEl) actionBarEl.classList.remove('show');
  if (joystickZoneEl) joystickZoneEl.classList.remove('show');
  if (movementHintEl) movementHintEl.classList.remove('show');
  if (scriptureLabelEl) scriptureLabelEl.classList.remove('show');

  if (window.sceneEngine) {
    if (typeof window.sceneEngine.destroy === 'function') {
      try { window.sceneEngine.destroy(); } catch (_) {}
    }
    window.removeEventListener('resize', window.sceneEngine.onWindowResize);
    window.sceneEngine.scene.traverse(node => {
      if (node.isMesh) {
        if (node.geometry) node.geometry.dispose();
        if (node.material) {
          if (Array.isArray(node.material)) {
            node.material.forEach(m => m.dispose());
          } else {
            node.material.dispose();
          }
        }
      }
    });
    if (window.sceneEngine.renderer) {
      window.sceneEngine.renderer.dispose();
      canvasWrap.innerHTML = '';
    }
    window.sceneEngine = null;
  }
}

function loadScriptureScroll(title, contentHTML, labelText) {
  if (scrollTitleEl) scrollTitleEl.innerHTML = title;
  if (scrollContentEl) scrollContentEl.innerHTML = contentHTML;
  if (scriptureLabelEl && labelText) scriptureLabelEl.innerHTML = labelText;
}

// ==========================================
// Scene Orchestration & Gameplay Sync
// ==========================================

async function loadScene(sceneName) {
  window.currentSequenceId++;
  const thisSeqId = window.currentSequenceId;

  // Fade screen to black
  veilEl.style.transition = 'background 0.4s ease';
  veilEl.style.background = '#000000';

  const sceneTitles = {
    creation: 'Creation',
    eden: 'Garden of Eden',
    cainabel: 'Cain & Abel',
    noah: 'Noah\'s Ark',
    babel: 'Tower of Babel',
    abram: 'Call of Abram & The Covenant',
    moriah: 'Mount Moriah Sacrifice',
    bethel: 'Jacob\'s Ladder at Bethel'
  };
  const title = sceneTitles[sceneName] || sceneName;

  const sceneLoaderEl = document.getElementById('scene-loader');
  const sceneLoaderTextEl = document.getElementById('scene-loader-text');
  if (sceneLoaderTextEl) sceneLoaderTextEl.textContent = `Entering ${title}...`;
  if (sceneLoaderEl) sceneLoaderEl.classList.add('show');

  if (window.showCameraToast) {
    window.showCameraToast(`Entering ${title}...`);
  }

  // Preload assets for this target scene while veil is dark
  try {
    await preloadSceneAssets(sceneName);
  } catch (e) {
    console.warn('[loadScene] Preload warning:', e);
  }

  if (thisSeqId !== window.currentSequenceId) {
    if (sceneLoaderEl) sceneLoaderEl.classList.remove('show');
    return;
  }

  destroyActiveScene();
  window.activeSceneName = sceneName;

  // Highlight timeline hub
  eraButtons.forEach(btn => {
    if (btn.getAttribute('data-scene') === sceneName) {
      btn.classList.add('active');
    } else {
      btn.classList.remove('active');
    }
  });

  // Populate scripture scroll content
  setupScriptureContent(sceneName);

  // Setup rendering tick loop
  let lastTime = 0;
  function tick(timestamp) {
    if (thisSeqId !== window.currentSequenceId || !window.sceneEngine) return;
    const elapsed = timestamp * 0.001;
    const dt = lastTime ? Math.min(elapsed - lastTime, 0.1) : 0.016;
    lastTime = elapsed;
    
    // Project speech bubbles above character models
    if (bubbleTargetObject && window.sceneEngine) {
      const tempV = new THREE.Vector3();
      bubbleTargetObject.getWorldPosition(tempV);
      tempV.y += (bubbleTargetObject === window.sceneEngine.serpentHead) ? 0.45 : 1.85;
      tempV.project(window.sceneEngine.camera);
      
      const pxX = (tempV.x * 0.5 + 0.5) * window.innerWidth;
      let pxY = (tempV.y * -0.5 + 0.5) * window.innerHeight;
      if (pxY < 80) pxY = 80;
      
      speechBubbleEl.style.left = `${pxX}px`;
      speechBubbleEl.style.top = `${pxY}px`;
    }
    
    window.sceneEngine.update(elapsed, dt);
    requestAnimationFrame(tick);
  }

  // Instantiation
  try {
    const engine = await createScene(sceneName, canvasWrap);
    if (thisSeqId !== window.currentSequenceId) {
      // A newer loadScene superseded this one while the chunk loaded: discard this engine
      try { engine.renderer && engine.renderer.dispose(); if (engine.renderer && engine.renderer.domElement.parentNode) engine.renderer.domElement.parentNode.removeChild(engine.renderer.domElement); } catch (_) {}
      return;
    }
    window.sceneEngine = engine;
  } catch (e) {
    console.error('[loadScene] Failed to create scene:', e);
    if (sceneLoaderEl) sceneLoaderEl.classList.remove('show');
    return;
  }

  if (window.sceneEngine) {
    if (typeof window.sceneEngine.setZoom === 'function') {
      window.sceneEngine.setZoom(globalZoomLevel);
    } else if (window.sceneEngine.camera) {
      window.sceneEngine.camera.fov = 55 / globalZoomLevel;
      window.sceneEngine.camera.updateProjectionMatrix();
    }
    window.sceneEngine.update(0, 0.016);
    requestAnimationFrame(tick);

    // Boot orchestrator for this chapter
    orchestrator.startChapter(sceneName);
  }

  setTimeout(() => {
    if (thisSeqId !== window.currentSequenceId) return;
    if (sceneLoaderEl) sceneLoaderEl.classList.remove('show');
    veilEl.style.transition = 'background 1.0s ease';
    veilEl.style.background = 'rgba(0,0,0,0)';
  }, 100);
}

window.loadScene = loadScene;
window.orchestrator = orchestrator;

// Proximity monitor loops for interactive gameplay checkpoints

// Generic "gather N items" phase. Final-goal intervals stay gated until all items are collected.
let collectInterval = null;
function startCollectPhase(scene, player, { label, noun, instruction }) {
  clearInterval(collectInterval);
  const engine = window.sceneEngine;
  const items = engine && engine.collectibles;
  if (!items || !items.length) return;
  const total = items.length;
  let got = 0;
  const banner = () => showInstructionBanner(`<span class="goal-tag">🎯 GOAL</span> ${label} (<span id="collect-count">${got}</span>/${total})`);
  banner();
  collectInterval = setInterval(() => {
    const eng = window.sceneEngine;
    const pl = eng && (eng.player || eng.playerGroup || (scene.chapterId === 'cainabel' && eng.cain));
    if (!eng || eng !== engine || !pl) { clearInterval(collectInterval); return; }
    for (const it of items) {
      if (it.userData.collected) continue;
      if (Math.hypot(pl.position.x - it.position.x, pl.position.z - it.position.z) < 2.3) {
        it.userData.collected = true;
        it.visible = false;
        got++;
        if (window.playNamingChime) window.playNamingChime();
        if (window.showCameraToast) window.showCameraToast(`${noun} gathered (${got}/${total})`);
        banner();
        if (got >= total) {
          clearInterval(collectInterval);
          showInstructionBanner(instruction);
        }
      }
    }
  }, 120);
}
const collectionPending = () => {
  const items = window.sceneEngine && window.sceneEngine.collectibles;
  return !!(items && items.some(c => !c.userData.collected));
};

function setupInteractiveGameplay(scene) {
  clearInterval(collectInterval);
  clearInterval(interactiveInterval);
  window.isCinematicActive = false;
  
  if (skipBtn) skipBtn.style.display = 'none';
  if (speedToggleBtn) speedToggleBtn.style.display = 'none';
  if (nextBtn) nextBtn.classList.remove('show');
  if (actionBarEl) actionBarEl.classList.add('show');
  if (joystickZoneEl) joystickZoneEl.classList.add('show');

  if (scene.chapterId === 'creation') {
    window.sceneEngine.unlockControls();
    movementHintEl.classList.add('show');
    scriptureLabelEl.classList.add('show');

    if (scene.action === 'find_animals' || scene.action === 'name_animals') {
      if (window.sceneEngine && typeof window.sceneEngine.startFindingMode === 'function') {
        window.sceneEngine.startFindingMode();
      } else if (window.sceneEngine && typeof window.sceneEngine.startNamingMode === 'function') {
        window.sceneEngine.startNamingMode();
      }
    }
  } 
  else if (scene.chapterId === 'eden') {
    window.sceneEngine.unlockControls();
    movementHintEl.classList.add('show');
    scriptureLabelEl.classList.add('show');

    if (scene.action === 'name_animals') {
      if (window.sceneEngine && typeof window.sceneEngine.startNamingMode === 'function') {
        window.sceneEngine.startNamingMode();
      }
    } else {
      interactiveInterval = setInterval(() => {
        if (!window.sceneEngine || !window.sceneEngine.adam) return;
        const adamPos = window.sceneEngine.adam.position;
        const distanceToTree = Math.sqrt(adamPos.x * adamPos.x + adamPos.z * adamPos.z);
        if (distanceToTree < 3.8) {
          clearInterval(interactiveInterval);
          if (window.sceneEngine) {
            window.sceneEngine.movementEnabled = false;
            if (window.sceneEngine.keys) window.sceneEngine.keys = {};
            if (window.sceneEngine.joystickVector) window.sceneEngine.joystickVector.set(0, 0);
            if (window.sceneEngine.adamCharacter && window.sceneEngine.adamCharacter.playAnimation) {
              window.sceneEngine.adamCharacter.playAnimation('idle');
            }
          }
          movementHintEl.classList.remove('show');
          orchestrator.next(); // Go to next narrative line (The Fall)
        }
      }, 150);
    }
  } 
  else if (scene.chapterId === 'cainabel') {
    window.sceneEngine.unlockControls();
    movementHintEl.classList.add('show');
    scriptureLabelEl.classList.add('show');

    startCollectPhase(scene, window.sceneEngine.cain, {
      label: 'Gather the fruit of the ground for your offering',
      noun: 'Fruit basket',
      instruction: '<span class="goal-tag">🎯 GOAL</span> Carry your offering to the altar',
    });

    interactiveInterval = setInterval(() => {
      if (!window.sceneEngine || !window.sceneEngine.cain) return;
      if (collectionPending()) return;
      const cPos = window.sceneEngine.cain.position;
      const dist = Math.sqrt((cPos.x + 2.8) * (cPos.x + 2.8) + cPos.z * cPos.z);
      if (dist < 3.0) {
        clearInterval(interactiveInterval);
        movementHintEl.classList.remove('show');
        orchestrator.next();
      }
    }, 150);
  } 
  else if (scene.chapterId === 'noah') {
    if (window.sceneEngine) {
      if (typeof window.sceneEngine.completeArk === 'function') {
        window.sceneEngine.completeArk();
      }
      if (window.sceneEngine.noah) {
        const nPos = window.sceneEngine.noah.position;
        if (Math.abs(nPos.x) < 7.5 && Math.abs(nPos.z) < 16.5) {
          nPos.set(14.0, window.sceneEngine.getTerrainHeight(14.0, 6.0), 6.0);
          window.sceneEngine.noah.lookAt(7.0, nPos.y, 0.0);
        }
      }
      window.sceneEngine.unlockControls();
    }
    movementHintEl.classList.add('show');
    scriptureLabelEl.classList.add('show');

    interactiveInterval = setInterval(() => {
      if (!window.sceneEngine || !window.sceneEngine.noah) return;
      const engine = window.sceneEngine;
      if (engine.questPairs) {
        let herded = 0;
        engine.questPairs.forEach(pair => {
          const px = (pair.male.position.x + pair.female.position.x) / 2;
          const pz = (pair.male.position.z + pair.female.position.z) / 2;
          const dNoah = Math.hypot(engine.noah.position.x - px, engine.noah.position.z - pz);
          if (dNoah < 14 && !pair.cuePlayed) { pair.cuePlayed=true; pair.male.visible=true; pair.female.visible=true; if(typeof window.playQuestCue==='function') window.playQuestCue('animal'); }
          if (dNoah < 6.5 && !pair.herded) { pair.herded=true; pair.male.userData.herded=true; pair.female.userData.herded=true; }
          const target = pair.herded ? {x:0,z:0} : (dNoah < 8 ? {x:6.5,z:0} : null);
          [pair.male,pair.female].forEach((a,idx)=>{
            if (target) {
              const tx=target.x + (idx?0.8:-0.2), tz=target.z + (idx?0.6:-0.6);
              const dx=tx-a.position.x, dz=tz-a.position.z; const dd=Math.hypot(dx,dz);
              if (dd>0.6) { a.position.x += (dx/dd)*0.08; a.position.z += (dz/dd)*0.08; a.position.y = engine.getTerrainHeight(a.position.x,a.position.z); a.lookAt(tx,a.position.y,tz); if (typeof engine.animateFaunaWalk === 'function') engine.animateFaunaWalk(a, gsap.ticker.time); }
              if (pair.herded && Math.hypot(a.position.x, a.position.z) < 3.5) a.visible = false;
            }
          });
          if (pair.herded) herded++;
        });
        const el = document.getElementById('quest-counter'); if (el) el.textContent = herded + '/5';
        if (herded >= 5) {
          clearInterval(interactiveInterval);
          movementHintEl.classList.remove('show');
          engine.movementEnabled = false; if (engine.keys) engine.keys={}; if (engine.joystickVector) engine.joystickVector.set(0,0);
          if (engine.noahCharacter?.playAnimation) engine.noahCharacter.playAnimation('idle');
          orchestrator.next();
        }
        return;
      }
      const nPos = window.sceneEngine.noah.position;
      const distToAnimals = Math.sqrt((nPos.x - 10.0) * (nPos.x - 10.0) + nPos.z * nPos.z);
      if (distToAnimals < 4.8) { clearInterval(interactiveInterval); movementHintEl.classList.remove('show'); if (window.sceneEngine) { window.sceneEngine.movementEnabled = false; if (window.sceneEngine.keys) window.sceneEngine.keys = {}; if (window.sceneEngine.joystickVector) window.sceneEngine.joystickVector.set(0, 0); if (window.sceneEngine.noahCharacter?.playAnimation) window.sceneEngine.noahCharacter.playAnimation('idle'); } orchestrator.next(); }
    }, 150);
  } 
  else if (scene.chapterId === 'babel') {
    if (window.sceneEngine && typeof window.sceneEngine.prepareInteractiveBabel === 'function') {
      window.sceneEngine.prepareInteractiveBabel();
    } else if (window.sceneEngine) {
      window.sceneEngine.unlockControls();
    }

    movementHintEl.classList.add('show');
    scriptureLabelEl.classList.add('show');

    // Keep next button visible so user is never blocked
    if (nextBtn) {
      nextBtn.classList.add('show');
      nextBtn.style.opacity = '1';
      nextBtn.style.pointerEvents = 'auto';
    }

    let visitedCount = 0;
    const requiredCount = 3;
    const instructionEl = document.getElementById('tutorial-instruction');
    if (instructionEl) {
      instructionEl.innerHTML = `<span class="goal-tag">🎯 GOAL</span> Walk among the builders of Shinar at the foundation of the Tower (<span id="babel-count">0</span>/${requiredCount}). Approach 3 builders to hear their confounded tongues.`;
    }

    interactiveInterval = setInterval(() => {
      if (!window.sceneEngine) return;
      const player = window.sceneEngine.player || window.sceneEngine.builder || window.sceneEngine.nimrod;
      if (!player) return;

      const workers = window.sceneEngine.workers || [];
      const pPos = player.position;

      for (let i = 0; i < workers.length; i++) {
        const w = workers[i];
        if (!w || !w.visible || w.userData.hasInteracted) continue;

        const dist = Math.hypot(pPos.x - w.position.x, pPos.z - w.position.z);
        if (dist < 5.0) {
          w.userData.hasInteracted = true;
          visitedCount++;

          const countSpan = document.getElementById('babel-count');
          if (countSpan) countSpan.textContent = visitedCount;

          // Turn worker to face player and show speech bubble
          w.lookAt(pPos.x, w.position.y, pPos.z);
          bubbleTargetObject = w;
          if (speechBubbleEl) {
            speechBubbleEl.innerHTML = `<strong>Builder of Shinar (${w.userData.lang || 'Confounded'})</strong><br><em>"${w.userData.phrase || 'Quid agis?!'}"</em>`;
            speechBubbleEl.style.display = 'block';
            setTimeout(() => {
              if (bubbleTargetObject === w && speechBubbleEl) {
                speechBubbleEl.style.display = 'none';
                bubbleTargetObject = null;
              }
            }, 3500);
          }

          if (window.showCameraToast) {
            window.showCameraToast(`Confounded tongue heard! (${visitedCount}/${requiredCount})`);
          }

          if (visitedCount >= requiredCount) {
            clearInterval(interactiveInterval);
            if (window.showCameraToast) {
              window.showCameraToast('✨ All tongues confounded! (3/3) The builders scatter abroad.');
            }
            // Keep movement enabled so the user is never frozen!
            if (window.sceneEngine) {
              window.sceneEngine.movementEnabled = true;
            }
            setTimeout(() => {
              movementHintEl.classList.remove('show');
              if (typeof window.showChapterCompleteModal === 'function') {
                window.showChapterCompleteModal('babel');
              } else {
                orchestrator.next();
              }
            }, 1800);
            break;
          }
        }
      }
    }, 150);
  }
  else if (scene.chapterId === 'abram') {
    if (window.sceneEngine && typeof window.sceneEngine.unlockControls === 'function') {
      window.sceneEngine.unlockControls();
    }
    movementHintEl.classList.add('show');
    scriptureLabelEl.classList.add('show');

    let visitedStars = 0;
    const requiredStars = 3;

    interactiveInterval = setInterval(() => {
      if (!window.sceneEngine) return;
      const player = window.sceneEngine.player || window.sceneEngine.abram;
      if (!player) return;

      const pPos = player.position;
      const waypoints = window.sceneEngine.starWaypoints || [];

      for (let i = 0; i < waypoints.length; i++) {
        const wp = waypoints[i];
        if (!wp || wp.userData.visited) continue;

        const dist = Math.hypot(pPos.x - wp.position.x, pPos.z - wp.position.z);
        if (dist < 4.2) {
          wp.userData.visited = true;
          visitedStars++;

          const countSpan = document.getElementById('abram-count');
          if (countSpan) countSpan.textContent = visitedStars;

          bubbleTargetObject = wp;
          if (speechBubbleEl) {
            speechBubbleEl.innerHTML = `<strong>Promise of God</strong><br><em>${wp.userData.promiseText}</em>`;
            speechBubbleEl.style.display = 'block';
            setTimeout(() => {
              if (bubbleTargetObject === wp && speechBubbleEl) {
                speechBubbleEl.style.display = 'none';
                bubbleTargetObject = null;
              }
            }, 4500);
          }

          if (window.playNamingChime) window.playNamingChime();

          if (window.showCameraToast) {
            window.showCameraToast(`Gazed upon star promise (${visitedStars}/${requiredStars})`);
          }

          if (visitedStars >= requiredStars) {
            clearInterval(interactiveInterval);
            if (window.showCameraToast) {
              window.showCameraToast('✨ "So shall thy seed be." Abram believed in the LORD!');
            }
            if (window.sceneEngine) window.sceneEngine.movementEnabled = true;
            setTimeout(() => {
              movementHintEl.classList.remove('show');
              if (typeof window.showChapterCompleteModal === 'function') {
                window.showChapterCompleteModal('abram');
              } else {
                orchestrator.next();
              }
            }, 2000);
            break;
          }
        }
      }
    }, 150);
  }
  else if (scene.chapterId === 'moriah') {
    if (window.sceneEngine && typeof window.sceneEngine.unlockControls === 'function') {
      window.sceneEngine.unlockControls();
    }
    movementHintEl.classList.add('show');
    scriptureLabelEl.classList.add('show');
    startCollectPhase(scene, null, { label: 'Gather wood for the burnt offering', noun: 'Wood', instruction: scene.instruction });

    interactiveInterval = setInterval(() => {
      if (!window.sceneEngine) return;
      const player = window.sceneEngine.player || window.sceneEngine.abraham;
      if (!player) return;

      const pPos = player.position;
      if (collectionPending()) return;
      const distToAltar = Math.hypot(pPos.x - 0, pPos.z - (-4.0));
      const distToRam = Math.hypot(pPos.x - (-4.5), pPos.z - (-4.5));

      if (distToAltar < 4.8 || distToRam < 4.8) {
        clearInterval(interactiveInterval);
        if (window.sceneEngine.celestialRay) {
          window.sceneEngine.celestialRay.material.opacity = 0.32;
        }
        if (window.playNamingChime) window.playNamingChime();

        if (speechBubbleEl) {
          speechBubbleEl.innerHTML = `<strong>Angel of the LORD</strong><br><em>"Lay not thine hand upon the lad... for now I know that thou fearest God."</em>`;
          speechBubbleEl.style.display = 'block';
          bubbleTargetObject = player;
          setTimeout(() => {
            if (speechBubbleEl) speechBubbleEl.style.display = 'none';
            bubbleTargetObject = null;
          }, 4500);
        }

        if (window.showCameraToast) {
          window.showCameraToast('✨ Jehovah-jireh: The LORD hath provided!');
        }

        if (window.sceneEngine) window.sceneEngine.movementEnabled = true;
        setTimeout(() => {
          movementHintEl.classList.remove('show');
          if (typeof window.showChapterCompleteModal === 'function') {
            window.showChapterCompleteModal('moriah');
          } else {
            orchestrator.next();
          }
        }, 2500);
      }
    }, 150);
  }
  else if (scene.chapterId === 'bethel') {
    if (window.sceneEngine && typeof window.sceneEngine.unlockControls === 'function') {
      window.sceneEngine.unlockControls();
    }
    movementHintEl.classList.add('show');
    scriptureLabelEl.classList.add('show');
    startCollectPhase(scene, null, { label: 'Gather three stones of that place for thy pillow', noun: 'Stone', instruction: scene.instruction });

    interactiveInterval = setInterval(() => {
      if (!window.sceneEngine) return;
      const player = window.sceneEngine.player || window.sceneEngine.playerGroup;
      if (!player) return;

      const pPos = player.position;
      if (collectionPending()) return;
      const distToPillar = Math.hypot(pPos.x - 0, pPos.z - (-4.0));

      if (distToPillar < 4.8) {
        clearInterval(interactiveInterval);
        if (window.playNamingChime) window.playNamingChime();

        if (speechBubbleEl) {
          speechBubbleEl.innerHTML = `<strong>Jacob</strong><br><em>"Surely the LORD is in this place; and I knew it not. This is none other but the house of God, and this is the gate of heaven!"</em>`;
          speechBubbleEl.style.display = 'block';
          bubbleTargetObject = player;
          setTimeout(() => {
            if (speechBubbleEl) speechBubbleEl.style.display = 'none';
            bubbleTargetObject = null;
          }, 5000);
        }

        if (window.showCameraToast) {
          window.showCameraToast('✨ Gate of Heaven beheld at Bethel!');
        }

        if (window.sceneEngine) window.sceneEngine.movementEnabled = true;
        setTimeout(() => {
          movementHintEl.classList.remove('show');
          if (typeof window.showChapterCompleteModal === 'function') {
            window.showChapterCompleteModal('bethel');
          } else {
            orchestrator.next();
          }
        }, 3000);
      }
    }, 150);
  }
}

// Render current narrative subtitles and speech bubble positions
function handleSceneChange(scene) {
  if (scene.type === 'interactive') {
    if (narrationEl) narrationEl.classList.remove('show');
    if (speechBubbleEl) speechBubbleEl.style.display = 'none';
    if (hintEl) hintEl.classList.remove('show');
    if (nextBtn) nextBtn.classList.remove('show');
    if (actionBarEl) actionBarEl.classList.add('show');
    if (joystickZoneEl) joystickZoneEl.classList.add('show');
    if (speedToggleBtn) speedToggleBtn.style.display = 'none';
    if (skipBtn) skipBtn.style.display = 'none';
    bubbleTargetObject = null;
    
    // Display interactive instruction in top tutorial box
    showInstructionBanner(scene.instruction);
    return;
  }

  // Narrative scene
  hideInstructionBanner();
  
  window.isCinematicActive = true;
  if (hintEl) {
    hintEl.classList.add('show');
  }
  if (nextBtn) {
    nextBtn.classList.add('show');
  }
  if (actionBarEl) {
    actionBarEl.classList.remove('show');
  }
  if (joystickZoneEl) {
    joystickZoneEl.classList.remove('show');
  }

  if (speedToggleBtn) {
    speedToggleBtn.style.display = 'inline-flex';
  }

  if (skipBtn) {
    const skipText = skipBtn.querySelector('.skip-text');
    if (!skipText) {
      skipBtn.innerHTML = '<span class="skip-icon">⏭</span> <span class="skip-text">Skip<span class="skip-full"> Intro</span></span>';
    }
    skipBtn.style.display = 'inline-flex';
  }

  const characterName = scene.character || 'Narrator';
  const subtitleHtml = scene.subtitle ? `<span class="scene-subtitle">${scene.subtitle}</span>` : '';
  const isNarrator = (characterName.toLowerCase() === 'narrator' || characterName.toLowerCase() === 'god');
  
  if (isNarrator) {
    if (speechBubbleEl) speechBubbleEl.style.display = 'none';
    bubbleTargetObject = null;

    if (narrationEl) {
      narrationEl.innerHTML = scene.text + subtitleHtml;
      narrationEl.classList.add('show');
    }
  } else {
    if (narrationEl) narrationEl.classList.remove('show');

    if (speechBubbleEl) {
      speechBubbleEl.innerHTML = `<strong>${characterName}</strong><br>${scene.text}${subtitleHtml}`;
      speechBubbleEl.style.display = 'block';
    }

    // Set bubble targets
    const charName = characterName.toLowerCase();
    if (charName === 'serpent') {
      bubbleTargetObject = window.sceneEngine.serpentHead;
    } else if (charName === 'eve') {
      bubbleTargetObject = window.sceneEngine.eve;
    } else if (charName === 'adam') {
      bubbleTargetObject = window.sceneEngine.adam;
    } else if (charName === 'noah') {
      bubbleTargetObject = window.sceneEngine.noah;
    } else if (charName === 'nimrod' || charName === 'builder') {
      bubbleTargetObject = window.sceneEngine.builder;
    } else if (charName === 'worker') {
      bubbleTargetObject = window.sceneEngine.workers ? window.sceneEngine.workers[0] : null;
    } else if (charName === 'abram') {
      bubbleTargetObject = window.sceneEngine.abram || window.sceneEngine.player;
    } else if (charName === 'abraham') {
      bubbleTargetObject = window.sceneEngine.abraham || window.sceneEngine.player;
    } else if (charName === 'isaac') {
      bubbleTargetObject = window.sceneEngine.isaac;
    } else if (charName === 'jacob') {
      bubbleTargetObject = window.sceneEngine.playerGroup || window.sceneEngine.player;
    }
  }
}

function showInstructionBanner(text) {
  const instructionBanner = document.getElementById('instruction-banner') || createInstructionBanner();
  instructionBanner.innerHTML = text;
  instructionBanner.classList.add('show');
}

function hideInstructionBanner() {
  const instructionBanner = document.getElementById('instruction-banner');
  if (instructionBanner) {
    instructionBanner.classList.remove('show');
  }
}

window.showInstructionBanner = showInstructionBanner;
window.hideInstructionBanner = hideInstructionBanner;

function createInstructionBanner() {
  const div = document.createElement('div');
  div.id = 'instruction-banner';
  div.className = 'instruction-banner';
  document.body.appendChild(div);
  return div;
}

const SCRIPTURE_TEXTS = {
  creation: {
    label: 'Genesis 1:1 &mdash; 2:7',
    title: `Genesis 1:1 &ndash; 2:7 <span style="font-weight:400;opacity:.6">(KJV)</span>`,
    content: `
      <p><span class="verse-num">1:1</span>In the beginning God created the heaven and the earth.</p>
      <p><span class="verse-num">1:2</span>And the earth was without form, and void; and darkness was upon the face of the deep. And the Spirit of God moved upon the face of the waters.</p>
      <p><span class="verse-num">1:3</span>And God said, Let there be light: and there was light.</p>
      <p><span class="verse-num">1:4</span>And God saw the light, that it was good: and God divided the light from the darkness.</p>
      <p><span class="verse-num">1:9-13</span>And God said, Let the waters under the heaven be gathered together unto one place, and let the dry land appear: and it was so. And God called the dry land Earth; and the gathering together of the waters called he Seas: and God saw that it was good.</p>
      <p><span class="verse-num">1:26-27</span>And God said, Let us make man in our image, after our likeness: and let them have dominion over the fish of the sea, and over the fowl of the air... So God created man in his own image, in the image of God created he him; male and female created he them.</p>
      <p><span class="verse-num">2:7</span>And the LORD God formed man of the dust of the ground, and breathed into his nostrils the breath of life; and man became a living soul.</p>
    `
  },
  eden: {
    label: 'Genesis 2:8 &mdash; 3:24',
    title: `Genesis 2:8 &ndash; 3:24 <span style="font-weight:400;opacity:.6">(KJV)</span>`,
    content: `
      <p><span class="verse-num">2:8-9</span>And the LORD God planted a garden eastward in Eden; and there he put the man whom he had formed. And out of the ground made the LORD God to grow every tree that is pleasant to the sight, and good for food; the tree of life also in the midst of the garden, and the tree of knowledge of good and evil.</p>
      <p><span class="verse-num">2:15-17</span>And the LORD God took the man, and put him into the garden of Eden to dress it and to keep it. And the LORD God commanded the man, saying, Of every tree of the garden thou mayest freely eat: But of the tree of the knowledge of good and evil, thou shalt not eat of it: for in the day that thou eatest thereof thou shalt surely die.</p>
      <p><span class="verse-num">2:19-22</span>And out of the ground the LORD God formed every beast of the field, and every fowl of the air; and brought them unto Adam to see what he would call them... And the LORD God caused a deep sleep to fall upon Adam... and he took one of his ribs, and closed up the flesh instead thereof; And the rib, which the LORD God had taken from man, made he a woman.</p>
      <p><span class="verse-num">3:1-6</span>Now the serpent was more subtil than any beast of the field which the LORD God had made. And he said unto the woman, Yea, hath God said, Ye shall not eat of every tree of the garden?... And when the woman saw that the tree was good for food, and that it was pleasant to the eyes... she took of the fruit thereof, and did eat, and gave also unto her husband with her; and he did eat.</p>
      <p><span class="verse-num">3:23-24</span>Therefore the LORD God sent him forth from the garden of Eden, to till the ground from whence he was taken. So he drove out the man; and he placed at the east of the garden of Eden Cherubims, and a flaming sword which turned every way, to keep the way of the tree of life.</p>
    `
  },
  cainabel: {
    label: 'Genesis 4:1 &mdash; 16',
    title: `Genesis 4:1 &ndash; 16 <span style="font-weight:400;opacity:.6">(KJV)</span>`,
    content: `
      <p><span class="verse-num">4:1-2</span>And Adam knew Eve his wife; and she conceived, and bare Cain... And she again bare his brother Abel. And Abel was a keeper of sheep, but Cain was a tiller of the ground.</p>
      <p><span class="verse-num">4:3-5</span>And in process of time it came to pass, that Cain brought of the fruit of the ground an offering unto the LORD. And Abel, he also brought of the firstlings of his flock and of the fat thereof. And the LORD had respect unto Abel and to his offering: But unto Cain and to his offering he had not respect. And Cain was very wroth, and his countenance fell.</p>
      <p><span class="verse-num">4:8-10</span>And Cain talked with Abel his brother: and it came to pass, when they were in the field, that Cain rose up against Abel his brother, and slew him. And the LORD said unto Cain, Where is Abel thy brother? And he said, I know not: Am I my brother's keeper? And he said, What hast thou done? the voice of thy brother's blood crieth unto me from the ground.</p>
      <p><span class="verse-num">4:15-16</span>And the LORD set a mark upon Cain, lest any finding him should kill him. And Cain went out from the presence of the LORD, and dwelt in the land of Nod, on the east of Eden.</p>
    `
  },
  noah: {
    label: 'Genesis 6:5 &mdash; 9:17',
    title: `Genesis 6:5 &ndash; 9:17 <span style="font-weight:400;opacity:.6">(KJV)</span>`,
    content: `
      <p><span class="verse-num">6:5-8</span>And God saw that the wickedness of man was great in the earth... But Noah found grace in the eyes of the LORD.</p>
      <p><span class="verse-num">6:14-19</span>Make thee an ark of gopher wood... And of every living thing of all flesh, two of every sort shalt thou bring into the ark, to keep them alive with thee; they shall be male and female.</p>
      <p><span class="verse-num">7:11-12</span>In the six hundredth year of Noah's life... were all the fountains of the great deep broken up, and the windows of heaven were opened. And the rain was upon the earth forty days and forty nights.</p>
      <p><span class="verse-num">8:10-11</span>And he stayed yet other seven days; and again he sent forth the dove out of the ark; And the dove came in to him in the evening; and, lo, in her mouth was an olive leaf pluckt off: so Noah knew that the waters were abated from off the earth.</p>
      <p><span class="verse-num">9:12-13</span>And God said, This is the token of the covenant which I make between me and you... I do set my bow in the cloud, and it shall be for a token of a covenant between me and the earth.</p>
    `
  },
  babel: {
    label: 'Genesis 11:1 &mdash; 9',
    title: `Genesis 11:1 &ndash; 9 <span style="font-weight:400;opacity:.6">(KJV)</span>`,
    content: `
      <p><span class="verse-num">11:1-4</span>And the whole earth was of one language, and of one speech... And they said, Go to, let us build us a city and a tower, whose top may reach unto heaven; and let us make us a name, lest we be scattered abroad upon the face of the whole earth.</p>
      <p><span class="verse-num">11:5-7</span>And the LORD came down to see the city and the tower, which the children of men builded. And the LORD said, Behold, the people is one, and they have all one language... Go to, let us go down, and there confound their language, that they may not understand one another's speech.</p>
      <p><span class="verse-num">11:8-9</span>So the LORD scattered them abroad from thence upon the face of all the earth: and they left off to build the city. Therefore is the name of it called Babel; because the LORD did there confound the language of all the earth.</p>
    `
  },
  abram: {
    label: 'Genesis 12:1 &mdash; 15:6',
    title: `Genesis 12:1 &ndash; 15:6 <span style="font-weight:400;opacity:.6">(KJV)</span>`,
    content: `
      <p><span class="verse-num">12:1-3</span>Now the LORD had said unto Abram, Get thee out of thy country, and from thy kindred, and from thy father's house, unto a land that I will shew thee: And I will make of thee a great nation, and I will bless thee, and make thy name great; and thou shalt be a blessing: And I will bless them that bless thee, and curse him that curseth thee: and in thee shall all families of the earth be blessed.</p>
      <p><span class="verse-num">12:7</span>And the LORD appeared unto Abram, and said, Unto thy seed will I give this land: and there builded he an altar unto the LORD, who appeared unto him.</p>
      <p><span class="verse-num">15:1</span>After these things the word of the LORD came unto Abram in a vision, saying, Fear not, Abram: I am thy shield, and thy exceeding great reward.</p>
      <p><span class="verse-num">15:5-6</span>And he brought him forth abroad, and said, Look now toward heaven, and tell the stars, if thou be able to number them: and he said unto him, So shall thy seed be. And he believed in the LORD; and he counted it to him for righteousness.</p>
    `
  },
  moriah: {
    label: 'Genesis 22:1 &mdash; 19',
    title: `Genesis 22:1 &ndash; 19 <span style="font-weight:400;opacity:.6">(KJV)</span>`,
    content: `
      <p><span class="verse-num">22:1-2</span>And it came to pass after these things, that God did tempt Abraham... Take now thy son, thine only son Isaac, whom thou lovest, and get thee into the land of Moriah; and offer him there for a burnt offering upon one of the mountains which I will tell thee of.</p>
      <p><span class="verse-num">22:7-8</span>And Isaac spake unto Abraham his father, and said, My father... behold the fire and the wood: but where is the lamb for a burnt offering? And Abraham said, My son, God will provide himself a lamb for a burnt offering: so they went both of them together.</p>
      <p><span class="verse-num">22:9-10</span>And they came to the place which God had told him of; and Abraham built an altar there, and laid the wood in order, and bound Isaac his son, and laid him on the altar upon the wood.</p>
      <p><span class="verse-num">22:11-14</span>And the angel of the LORD called unto him out of heaven, and said, Abraham, Abraham! And he said, Here am I. And he said, Lay not thine hand upon the lad, neither do thou any thing unto him: for now I know that thou fearest God, seeing thou hast not withheld thy son, thine only son from me. And Abraham lifted up his eyes, and looked, and behold behind him a ram caught in a thicket by his horns: and Abraham went and took the ram, and offered him up for a burnt offering in the stead of his son. And Abraham called the name of that place Jehovah-jireh: as it is said to this day, In the mount of the LORD it shall be seen.</p>
    `
  },
  bethel: {
    label: 'Genesis 28:10 &mdash; 22',
    title: `Genesis 28:10 &ndash; 22 <span style="font-weight:400;opacity:.6">(KJV)</span>`,
    content: `
      <p><span class="verse-num">28:10-12</span>And Jacob went out from Beersheba, and went toward Haran. And he lighted upon a certain place, and tarried there all night, because the sun was set; and he took of the stones of that place, and put them for his pillows, and lay down in that place to sleep. And he dreamed, and behold a ladder set up on the earth, and the top of it reached to heaven: and behold the angels of God ascending and descending on it.</p>
      <p><span class="verse-num">28:13-15</span>And, behold, the LORD stood above it, and said, I am the LORD God of Abraham thy father, and the God of Isaac: the land whereon thou liest, to thee will I give it, and to thy seed; And thy seed shall be as the dust of the earth... and in thy seed shall all the families of the earth be blessed. And, behold, I am with thee, and will keep thee in all places whither thou goest.</p>
      <p><span class="verse-num">28:16-19</span>And Jacob awaked out of his sleep, and he said, Surely the LORD is in this place; and I knew it not. And he was afraid, and said, How dreadful is this place! this is none other but the house of God, and this is the gate of heaven. And Jacob rose up early in the morning, and took the stone that he had put for his pillows, and set it up for a pillar, and poured oil upon the top of it. And he called the name of that place Bethel.</p>
    `
  }
};

function showChapterCompleteModal(chapterId) {
  let modal = document.getElementById('chapter-complete-modal');
  if (!modal) {
    modal = document.createElement('div');
    modal.id = 'chapter-complete-modal';
    modal.className = 'chapter-complete-modal';
    document.body.appendChild(modal);
  }

  const chapterMeta = {
    creation: { title: 'Creation Finished', next: 'eden', nextTitle: 'Eden & The Fall' },
    eden: { title: 'Eden & The Fall Completed', next: 'cainabel', nextTitle: 'Cain & Abel' },
    cainabel: { title: 'Cain & Abel Completed', next: 'noah', nextTitle: "Noah's Ark" },
    noah: { title: "The Ark Rests & Covenant Sealed", next: 'babel', nextTitle: 'Tower of Babel' },
    babel: { title: 'Tower of Babel Confounded', next: 'abram', nextTitle: 'The Call of Abram & Covenant' },
    abram: { title: 'The Covenant of Stars Confirmed', next: 'moriah', nextTitle: 'Mount Moriah Sacrifice' },
    moriah: { title: 'The Ram Provided on Moriah', next: 'bethel', nextTitle: "Jacob's Ladder at Bethel" },
    bethel: { title: 'The Gate of Heaven Beheld', next: null, nextTitle: 'Return to Hub' }
  };

  const info = chapterMeta[chapterId] || { title: 'Chapter Complete', next: null, nextTitle: 'Return to Hub' };

  modal.innerHTML = `
    <div class="complete-modal-card">
      <div class="complete-crown">👑</div>
      <h3 class="complete-title">${info.title}</h3>
      <p class="complete-sub">You have walked through this holy passage of scripture.</p>
      <div class="complete-actions">
        ${info.next ? `<button id="btn-modal-next" class="complete-btn primary">Proceed to ${info.nextTitle} &rarr;</button>` : `<button id="btn-modal-hub" class="complete-btn primary">Open Timeline Hub</button>`}
        <button id="btn-modal-roam" class="complete-btn secondary">Explore & Free Roam</button>
      </div>
    </div>
  `;

  modal.classList.add('show');

  const nextBtn = document.getElementById('btn-modal-next');
  if (nextBtn) {
    nextBtn.onclick = () => {
      modal.classList.remove('show');
      loadScene(info.next);
    };
  }

  const hubBtn = document.getElementById('btn-modal-hub');
  if (hubBtn) {
    hubBtn.onclick = () => {
      modal.classList.remove('show');
      if (hubPanelEl) hubPanelEl.classList.add('show');
    };
  }

  const roamBtn = document.getElementById('btn-modal-roam');
  if (roamBtn) {
    roamBtn.onclick = () => {
      modal.classList.remove('show');
      if (window.sceneEngine && typeof window.sceneEngine.unlockControls === 'function') {
        window.sceneEngine.unlockControls();
      }
    };
  }
}
window.showChapterCompleteModal = showChapterCompleteModal;

function setupScriptureContent(sceneName) {
  const scripture = SCRIPTURE_TEXTS[sceneName] || SCRIPTURE_TEXTS.creation;
  loadScriptureScroll(scripture.title, scripture.content, scripture.label);
}

// ==========================================
// DOM Initialization Hooks
// ==========================================

document.addEventListener('DOMContentLoaded', () => {
  // Orientation guidance & mode system
  initOrientationManager();

  // Mobile virtual stick
  initTouchControls();
  
  // Custom instruction banner setup
  createInstructionBanner();

  // Camera Toast Notification System
  let cameraToastTimeout = null;
  window.showCameraToast = function(text) {
    let toastEl = document.getElementById('camera-toast');
    if (!toastEl) {
      toastEl = document.createElement('div');
      toastEl.id = 'camera-toast';
      toastEl.style.cssText = 'position:fixed;top:80px;left:50%;transform:translateX(-50%);background:rgba(18,24,38,0.9);color:#e2d4b7;border:1px solid rgba(212,175,55,0.5);padding:8px 22px;border-radius:20px;font-family:"Cinzel",serif;font-size:13px;letter-spacing:1px;z-index:9999;pointer-events:none;transition:opacity 0.3s ease;box-shadow:0 4px 15px rgba(0,0,0,0.5);text-transform:uppercase;';
      document.body.appendChild(toastEl);
    }
    toastEl.textContent = text;
    toastEl.style.opacity = '1';
    clearTimeout(cameraToastTimeout);
    cameraToastTimeout = setTimeout(() => {
      toastEl.style.opacity = '0';
    }, 2200);
  };

  // Non-blocking interrupt listeners (Space, Enter, Click on narration or hint) & Camera toggle (V)
  window.addEventListener('keydown', (e) => {
    if (e.code === 'Space' || e.code === 'Enter') {
      if (orchestrator.isPlaying) {
        e.preventDefault();
        orchestrator.interrupt();
      }
    } else if (e.code === 'KeyV' && !e.repeat) {
      if (window.sceneEngine && typeof window.sceneEngine.toggleCameraMode === 'function') {
        window.sceneEngine.toggleCameraMode();
      }
    } else if (e.code === 'KeyT' && !e.repeat) {
      triggerActivePlayerAnimation('talking');
    } else if (e.code === 'KeyP' && !e.repeat) {
      triggerActivePlayerAnimation('pray');
    } else if (e.code === 'KeyJ' && !e.repeat) {
      triggerActivePlayerAnimation('jump');
    } else if (e.code === 'KeyK' && !e.repeat) {
      triggerActivePlayerAnimation('kicking');
    } else if (e.code === 'KeyR' && !e.repeat) {
      triggerActivePlayerAnimation('angry');
    } else if (e.code === 'KeyL' && !e.repeat) {
      triggerActivePlayerAnimation('male_laying');
    }
  });

  // Action bar buttons click handler
  document.querySelectorAll('.action-btn').forEach(btn => {
    btn.addEventListener('click', (e) => {
      e.stopPropagation();
      const actionName = btn.getAttribute('data-action');
      if (actionName) {
        triggerActivePlayerAnimation(actionName);
      }
    });
  });

  function triggerActivePlayerAnimation(animName) {
    if (!window.sceneEngine) return;
    if (typeof window.sceneEngine.triggerPlayerAction === 'function') {
      window.sceneEngine.triggerPlayerAction(animName);
    } else {
      const char = window.sceneEngine.adamCharacter || window.sceneEngine.eveCharacter || window.sceneEngine.cainCharacter || window.sceneEngine.noahCharacter || window.sceneEngine.builderCharacter;
      if (char && char.playAnimation) {
        const isLooping = (animName === 'talking' || animName === 'pray' || animName === 'praying');
        char.playAnimation(animName, { loop: isLooping, clampWhenFinished: !isLooping, force: true });
      }
    }
  }

  if (nextBtn) {
    const triggerNext = (e) => {
      e.stopPropagation();
      e.preventDefault();
      orchestrator.interrupt();
    };
    nextBtn.addEventListener('click', triggerNext);
    nextBtn.addEventListener('touchstart', triggerNext, { passive: false });
  }

  if (hintEl) {
    hintEl.addEventListener('click', (e) => {
      e.stopPropagation();
      orchestrator.interrupt();
    });
  }

  if (narrationEl) {
    narrationEl.addEventListener('click', (e) => {
      e.stopPropagation();
      orchestrator.interrupt();
    });
  }

  // Speed controls
  if (speedToggleBtn) {
    speedToggleBtn.addEventListener('click', (e) => {
      e.stopPropagation();
      window.currentSpeed = window.currentSpeed === 1 ? 2 : 1;
      const speedValEl = speedToggleBtn.querySelector('.speed-val');
      if (speedValEl) {
        speedValEl.textContent = `${window.currentSpeed}x`;
      } else {
        speedToggleBtn.innerHTML = `<span class="speed-prefix">Speed: </span><span class="speed-val">${window.currentSpeed}x</span>`;
      }

      if (window.currentSpeed === 2) {
        speedToggleBtn.classList.add('active');
      } else {
        speedToggleBtn.classList.remove('active');
      }
      
      // Update TTS engine rate for upcoming speech
      if (ttsEngine && typeof ttsEngine.setSpeedMultiplier === 'function') {
        ttsEngine.setSpeedMultiplier(window.currentSpeed);
      }

      // Update active playing speech audio buffer rate in real-time
      if (orchestrator && orchestrator.sync && typeof orchestrator.sync.setPlaybackRate === 'function') {
        orchestrator.sync.setPlaybackRate(window.currentSpeed);
      }

      // Update global animation timeline rate
      gsap.globalTimeline.timeScale(window.currentSpeed);
    });
  }

  // Skip buttons
  if (skipBtn) {
    skipBtn.addEventListener('click', (e) => {
      e.stopPropagation();
      orchestrator.skip();
    });
  }

  // Timeline Hub
  hubToggleBtn.addEventListener('click', () => {
    hubPanelEl.classList.add('show');
  });
  closeHubBtn.addEventListener('click', () => {
    hubPanelEl.classList.remove('show');
  });
  
  eraButtons.forEach(btn => {
    btn.addEventListener('click', (e) => {
      e.stopPropagation();
      const targetScene = btn.getAttribute('data-scene');
      if (targetScene && !btn.classList.contains('disabled')) {
        hubPanelEl.classList.remove('show');
        loadScene(targetScene);
      }
    });
  });

  closeScrollBtn.addEventListener('click', (e) => {
    e.stopPropagation();
    scrollPanelEl.classList.remove('show');
  });
  scriptureLabelEl.addEventListener('click', () => {
    scrollPanelEl.classList.add('show');
  });

  // Book opening & progress loading triggers
  const beginBtn = document.getElementById('begin-btn');
  const bookContainer = document.getElementById('book-container');
  const bookCover = document.getElementById('book-cover');
  const loadingText = document.getElementById('loading-text');
  const crossGoldFill = document.querySelector('.cross-gold-fill');

  function updateCrossProgress(p) {
    const clipBottom = document.getElementById('clip-bottom');
    const clipCenter = document.getElementById('clip-center');
    const clipLeftArm = document.getElementById('clip-left-arm');
    const clipRightArm = document.getElementById('clip-right-arm');
    const clipTop = document.getElementById('clip-top');
    
    if (!clipBottom) return;
    
    clipBottom.setAttribute('height', '0');
    clipCenter.setAttribute('height', '0');
    clipLeftArm.setAttribute('width', '0');
    clipLeftArm.setAttribute('x', '44');
    clipRightArm.setAttribute('width', '0');
    clipTop.setAttribute('height', '0');
    clipTop.setAttribute('y', '44');

    if (p <= 50) {
      const pct = p / 50;
      const h = pct * 84;
      clipBottom.setAttribute('y', (140 - h).toString());
      clipBottom.setAttribute('height', h.toString());
    } else {
      clipBottom.setAttribute('y', '56');
      clipBottom.setAttribute('height', '84');
      
      if (p <= 55) {
        const pct = (p - 50) / 5;
        const h = pct * 12;
        clipCenter.setAttribute('y', (56 - h).toString());
        clipCenter.setAttribute('height', h.toString());
      } else {
        clipCenter.setAttribute('y', '44');
        clipCenter.setAttribute('height', '12');
        
        if (p <= 85) {
          const pct = (p - 55) / 30;
          const w = pct * 34;
          clipLeftArm.setAttribute('x', (44 - w).toString());
          clipLeftArm.setAttribute('width', w.toString());
          clipRightArm.setAttribute('width', w.toString());
        } else {
          clipLeftArm.setAttribute('x', '10');
          clipLeftArm.setAttribute('width', '34');
          clipRightArm.setAttribute('width', '34');
          
          const pct = (p - 85) / 15;
          const h = pct * 34;
          clipTop.setAttribute('y', (44 - h).toString());
          clipTop.setAttribute('height', h.toString());
        }
      }
    }
  }

  const loadingPhrases = [
    { threshold: 0, text: "Opening the Scriptures..." },
    { threshold: 15, text: "Preparing the World..." },
    { threshold: 30, text: "Illuminating the Pages..." },
    { threshold: 45, text: "Loading Sacred Music..." },
    { threshold: 60, text: "Preparing Characters..." },
    { threshold: 75, text: "Bringing History to Life..." },
    { threshold: 90, text: "Preparing Your Journey..." }
  ];

  const handleBegin = () => {
    // 1. Start Orchestrator initialization
    orchestrator.onLoadingProgress = (percent, label) => {
      updateCrossProgress(percent);
      loadingText.textContent = label;
    };

    orchestrator.onSceneChanged = (scene) => {
      handleSceneChange(scene);
    };

    orchestrator.onInteractiveStart = (scene) => {
      setupInteractiveGameplay(scene);
    };

    let orchestratorReady = false;
    let modelsReady = false;

    // Start background loading and pre-generation immediately
    orchestrator.init()
      .then(() => orchestrator.prepareFirstScene('creation'))
      .then(() => {
        orchestratorReady = true;
      })
      .catch(err => {
        console.error('[Boot] Orchestrator init error:', err);
        orchestratorReady = true; // Proceed anyway in fallback mode
      });

    // Start 3D model & animation preloading for initial scene
    preloadSceneAssets('creation', (ratio, loaded, total) => {
      console.log(`[Boot] Preloaded 3D assets: ${loaded}/${total}`);
    })
      .then(() => {
        modelsReady = true;
      })
      .catch(err => {
        console.error('[Boot] Model preloader error:', err);
        modelsReady = true; // Proceed anyway with sculpted fallbacks
      });

    // Run book opening animation immediately
    setTimeout(() => {
      startAmbientSoundLoops();
      playProceduralLeatherCreak();
      setTimeout(playProceduralPageRustle, 120);

      const isPortrait = document.body.classList.contains('portrait-mode') || window.innerHeight > window.innerWidth;
      const transX = isPortrait ? '0px' : '-25%';
      const zoomX = isPortrait ? '0px' : '-350px';

      const wrapper = document.querySelector('.book-wrapper');
      if (wrapper) wrapper.style.transform = `translateZ(180px) translateX(${transX})`;

      setTimeout(() => {
        if (bookCover) bookCover.style.transform = isPortrait ? 'rotateY(-130deg)' : 'rotateY(-115deg)';
        if (bookContainer) bookContainer.classList.add('book-opened');
      }, 250);

      setTimeout(() => {
        if (wrapper) wrapper.style.transform = `translateZ(420px) translateX(${transX})`;
      }, 1200);

      // Start progress bar animation on the loader screen inside the book
      setTimeout(() => {
        let progress = 0;
        const progressInterval = setInterval(() => {
          progress += Math.floor(Math.random() * 6) + 3;

          if (progress >= 100) {
            progress = 100;
            clearInterval(progressInterval);
            updateCrossProgress(100);
            loadingText.textContent = "Illuminated";

            // Final completion sequence and zoom into 3D canvas
            setTimeout(() => {
              if (crossGoldFill) crossGoldFill.classList.add('glow-active');
              
              setTimeout(() => {
                if (wrapper) {
                  wrapper.style.transition = 'transform 2.5s cubic-bezier(0.25, 1, 0.3, 1)';
                  wrapper.style.transform = `translateZ(1800px) translateX(${zoomX})`;
                }
                if (bookContainer) {
                  bookContainer.style.transition = 'opacity 2.2s cubic-bezier(0.25, 1, 0.3, 1), visibility 2.2s';
                  bookContainer.style.opacity = '0';
                  setTimeout(() => { bookContainer.style.visibility = 'hidden'; }, 2200);
                }

                // Load first scene
                loadScene('creation');
              }, 1200);
            }, 1000);
          } else {
            // Hold progress at 90% if audio or 3D models are not yet fully ready
            if (progress >= 90 && (!orchestratorReady || !modelsReady)) {
              progress = 90;
              if (!modelsReady) {
                loadingText.textContent = "Loading Sacred Characters & World...";
              } else {
                loadingText.textContent = "Awakening Divine Voices...";
              }
              updateCrossProgress(90);
              return;
            }

            // Update cross clip segments
            updateCrossProgress(progress);
            
            // Set thematic loading phrases
            let activePhrase = loadingPhrases[0].text;
            for (let i = 0; i < loadingPhrases.length; i++) {
              if (progress >= loadingPhrases[i].threshold) {
                activePhrase = loadingPhrases[i].text;
              }
            }
            loadingText.textContent = activePhrase;
          }
        }, 120);
      }, 1900);

    }, 200);
  };

  beginBtn.addEventListener('click', handleBegin);
  beginBtn.addEventListener('touchstart', (e) => {
    e.preventDefault();
    handleBegin();
  });
});

// Mobile virtual joystick helpers with simultaneous dual-touch steering
function initTouchControls() {
  const joystickZone = document.getElementById('joystick-zone');
  const joystickBase = document.getElementById('joystick-base');
  const joystickKnob = document.getElementById('joystick-knob');
  
  if (!joystickZone || !joystickBase || !joystickKnob) return;
  
  let joystickActive = false;
  let joystickTouchId = null;
  let joystickStartPos = { x: 0, y: 0 };

  let cameraTouchId = null;
  let cameraSwipeStart = { x: 0, y: 0 };
  let isCameraSwiping = false;

  const handleJoystickStart = (clientX, clientY, touchId) => {
    const rect = joystickBase.getBoundingClientRect();
    joystickStartPos = {
      x: rect.left + rect.width / 2,
      y: rect.top + rect.height / 2
    };
    joystickActive = true;
    joystickTouchId = touchId;
  };

  const handleJoystickMove = (clientX, clientY) => {
    if (!joystickActive || !window.sceneEngine) return;
    const dx = clientX - joystickStartPos.x;
    const dy = clientY - joystickStartPos.y;
    const dist = Math.hypot(dx, dy);
    const maxRadius = 35;
    
    let moveX = dx;
    let moveY = dy;
    
    if (dist > maxRadius) {
      moveX = (dx / dist) * maxRadius;
      moveY = (dy / dist) * maxRadius;
    }
    
    joystickKnob.style.transform = `translate(${moveX}px, ${moveY}px)`;
    
    if (window.sceneEngine.joystickVector) {
      window.sceneEngine.joystickVector.x = moveX / maxRadius;
      window.sceneEngine.joystickVector.y = -moveY / maxRadius;
    }
  };

  const handleJoystickEnd = () => {
    joystickActive = false;
    joystickTouchId = null;
    joystickKnob.style.transform = 'translate(0px, 0px)';
    if (window.sceneEngine && window.sceneEngine.joystickVector) {
      window.sceneEngine.joystickVector.set(0, 0);
    }
  };

  // Touch Events on Window for Multi-Touch (Simultaneous Steer + Look)
  window.addEventListener('touchstart', (e) => {
    for (let i = 0; i < e.changedTouches.length; i++) {
      const touch = e.changedTouches[i];
      const target = touch.target;
      
      // Check if touch is within joystick zone
      if (target && target.closest('#joystick-zone')) {
        if (joystickTouchId === null) {
          handleJoystickStart(touch.clientX, touch.clientY, touch.identifier);
        }
        continue;
      }
      
      // Ignore touch if interacting with other HUD controls
      if (target && (
        target.closest('#action-bar') || 
        target.closest('#next-btn') || 
        target.closest('#top-bar') || 
        target.closest('#hub-panel') || 
        target.closest('#scroll-panel') || 
        target.closest('#orientation-modal') ||
        target.closest('#book-container')
      )) {
        continue;
      }
      
      // Assign camera rotation touch (e.g. right thumb)
      if (cameraTouchId === null) {
        cameraTouchId = touch.identifier;
        cameraSwipeStart = { x: touch.clientX, y: touch.clientY };
        isCameraSwiping = true;
      }
    }
  }, { passive: false });

  window.addEventListener('touchmove', (e) => {
    for (let i = 0; i < e.changedTouches.length; i++) {
      const touch = e.changedTouches[i];
      
      // 1. Process joystick movement
      if (touch.identifier === joystickTouchId && joystickActive) {
        handleJoystickMove(touch.clientX, touch.clientY);
        if (e.cancelable) e.preventDefault();
      }
      
      // 2. Process camera rotation
      if (touch.identifier === cameraTouchId && isCameraSwiping) {
        if (window.sceneEngine && window.sceneEngine.movementEnabled) {
          const dx = touch.clientX - cameraSwipeStart.x;
          const dy = touch.clientY - cameraSwipeStart.y;
          
          if (typeof window.sceneEngine.targetYaw === 'number') {
            window.sceneEngine.targetYaw -= dx * 0.005;
          }
          if (typeof window.sceneEngine.targetPitch === 'number') {
            window.sceneEngine.targetPitch -= dy * 0.005;
            window.sceneEngine.targetPitch = Math.max(-Math.PI / 4, Math.min(Math.PI / 4, window.sceneEngine.targetPitch));
          }
          cameraSwipeStart = { x: touch.clientX, y: touch.clientY };
        }
        if (e.cancelable) e.preventDefault();
      }
    }
  }, { passive: false });

  const handleTouchEndOrCancel = (e) => {
    for (let i = 0; i < e.changedTouches.length; i++) {
      const touch = e.changedTouches[i];
      if (touch.identifier === joystickTouchId) {
        handleJoystickEnd();
      }
      if (touch.identifier === cameraTouchId) {
        cameraTouchId = null;
        isCameraSwiping = false;
      }
    }
  };

  window.addEventListener('touchend', handleTouchEndOrCancel, { passive: true });
  window.addEventListener('touchcancel', handleTouchEndOrCancel, { passive: true });

  // Mouse / Pointer Events for desktop testing
  joystickZone.addEventListener('pointerdown', (e) => {
    if (e.pointerType === 'touch') return;
    joystickZone.setPointerCapture(e.pointerId);
    handleJoystickStart(e.clientX, e.clientY, 'mouse-joystick');
  });

  joystickZone.addEventListener('pointermove', (e) => {
    if (e.pointerType === 'touch') return;
    handleJoystickMove(e.clientX, e.clientY);
  });

  joystickZone.addEventListener('pointerup', (e) => {
    if (e.pointerType === 'touch') return;
    try { joystickZone.releasePointerCapture(e.pointerId); } catch (_) {}
    handleJoystickEnd();
  });

  joystickZone.addEventListener('pointercancel', (e) => {
    if (e.pointerType === 'touch') return;
    handleJoystickEnd();
  });
}

// Orientation guidance modal & layout toggle system
let orientationInitialized = false;
function initOrientationManager() {
  if (orientationInitialized) return;
  orientationInitialized = true;

  const modal = document.getElementById('orientation-modal');
  const portraitBtn = document.getElementById('portrait-opt-btn');
  const toggleBtn = document.getElementById('orientation-toggle-btn');

  const isMobile = /Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(navigator.userAgent) || 
                   ('ontouchstart' in window && window.innerWidth < 1024) || 
                   (window.matchMedia && window.matchMedia('(max-width: 900px)').matches);

  function updateToggleUI(isPortrait) {
    if (!toggleBtn) return;
    const symEl = toggleBtn.querySelector('.orient-sym');
    const textEl = toggleBtn.querySelector('.orient-text');
    if (isPortrait) {
      if (symEl) symEl.textContent = '🔄';
      if (textEl) textEl.innerHTML = '<span class="orient-short">Land</span><span class="orient-rest">scape</span>';
    } else {
      if (symEl) symEl.textContent = '📱';
      if (textEl) textEl.innerHTML = '<span class="orient-short">Port</span><span class="orient-rest">rait</span>';
    }
  }

  function setMode(mode) {
    if (mode === 'portrait') {
      document.body.classList.add('portrait-mode');
      updateToggleUI(true);
    } else {
      document.body.classList.remove('portrait-mode');
      updateToggleUI(false);
    }
    if (window.sceneEngine && typeof window.sceneEngine.onWindowResize === 'function') {
      window.sceneEngine.onWindowResize();
    }
  }

  // Show orientation recommendation prompt on mobile if device is currently in portrait
  const isPortraitNow = window.innerHeight > window.innerWidth;
  if (isMobile && isPortraitNow) {
    if (modal) {
      modal.classList.add('show');
    }
  }

  if (portraitBtn) {
    portraitBtn.addEventListener('click', (e) => {
      e.stopPropagation();
      setMode('portrait');
      if (modal) {
        modal.classList.remove('show');
      }
    });
  }

  if (toggleBtn) {
    toggleBtn.addEventListener('click', (e) => {
      e.stopPropagation();
      const currentIsPortrait = document.body.classList.contains('portrait-mode') || window.innerHeight > window.innerWidth;
      setMode(currentIsPortrait ? 'landscape' : 'portrait');
    });
  }

  const handleOrientationOrResize = () => {
    const isLandscape = window.innerWidth > window.innerHeight;
    if (isLandscape) {
      if (modal) modal.classList.remove('show');
      document.body.classList.remove('portrait-mode');
      updateToggleUI(false);
    } else {
      if (document.body.classList.contains('portrait-mode')) {
        updateToggleUI(true);
      }
    }
    if (window.sceneEngine && typeof window.sceneEngine.onWindowResize === 'function') {
      window.sceneEngine.onWindowResize();
    }
  };

  window.addEventListener('resize', handleOrientationOrResize);
  window.addEventListener('orientationchange', () => {
    setTimeout(handleOrientationOrResize, 180);
  });
}

// Particle dust background drifts
function initAmbientDust() {
  const canvas = document.getElementById('ambient-dust');
  if (!canvas) return;
  const ctx = canvas.getContext('2d');
  
  let width = (canvas.width = window.innerWidth);
  let height = (canvas.height = window.innerHeight);
  
  window.addEventListener('resize', () => {
    width = (canvas.width = window.innerWidth);
    height = (canvas.height = window.innerHeight);
  });
  
  const particles = Array.from({ length: 30 }, () => ({
    x: Math.random() * width,
    y: Math.random() * height,
    size: Math.random() * 1.6 + 0.4,
    speedX: (Math.random() - 0.5) * 0.15,
    speedY: (Math.random() - 0.25) * 0.25 - 0.05,
    alpha: Math.random() * 0.45 + 0.1,
    fadeSpeed: Math.random() * 0.006 + 0.002,
    direction: Math.random() > 0.5 ? 1 : -1
  }));
  
  function animate() {
    ctx.clearRect(0, 0, width, height);
    
    particles.forEach(p => {
      p.x += p.speedX;
      p.y += p.speedY;
      p.alpha += p.fadeSpeed * p.direction;
      
      if (p.alpha > 0.6) {
        p.direction = -1;
      } else if (p.alpha < 0.1) {
        p.direction = 1;
      }
      
      if (p.x < 0) p.x = width;
      if (p.x > width) p.x = 0;
      if (p.y < 0) p.y = height;
      if (p.y > height) p.y = 0;
      
      ctx.beginPath();
      ctx.arc(p.x, p.y, p.size, 0, Math.PI * 2);
      ctx.fillStyle = `rgba(235, 218, 172, ${p.alpha})`;
      ctx.fill();
    });
    
    requestAnimationFrame(animate);
  }
  
  animate();
}

function playProceduralLeatherCreak() {
  if (!audioContext) return;
  const now = audioContext.currentTime;
  const sampleRate = audioContext.sampleRate;
  
  const bufferSize = sampleRate * 0.9;
  const buffer = audioContext.createBuffer(1, bufferSize, sampleRate);
  const data = buffer.getChannelData(0);
  let lastOut = 0.0;
  
  for (let i = 0; i < bufferSize; i++) {
    const white = Math.random() * 2 - 1;
    lastOut = (lastOut + 0.04 * white) / 1.04;
    const pitchMod = Math.sin(i * 0.005);
    data[i] = lastOut * (0.85 + 0.15 * pitchMod);
  }
  
  const noiseNode = audioContext.createBufferSource();
  noiseNode.buffer = buffer;
  const filter = audioContext.createBiquadFilter();
  filter.type = 'bandpass';
  filter.Q.value = 5.0;
  const gainNode = audioContext.createGain();
  
  noiseNode.connect(filter);
  filter.connect(gainNode);
  gainNode.connect(audioContext.destination);
  
  filter.frequency.setValueAtTime(65, now);
  filter.frequency.exponentialRampToValueAtTime(260, now + 0.35);
  filter.frequency.linearRampToValueAtTime(110, now + 0.85);
  
  gainNode.gain.setValueAtTime(0.0, now);
  gainNode.gain.linearRampToValueAtTime(0.08, now + 0.15);
  gainNode.gain.exponentialRampToValueAtTime(0.001, now + 0.85);
  
  noiseNode.start(now);
  noiseNode.stop(now + 0.9);
}

function playProceduralPageRustle() {
  if (!audioContext) return;
  const now = audioContext.currentTime;
  const sampleRate = audioContext.sampleRate;
  
  const bufferSize = sampleRate * 1.3;
  const buffer = audioContext.createBuffer(1, bufferSize, sampleRate);
  const data = buffer.getChannelData(0);
  for (let i = 0; i < bufferSize; i++) {
    data[i] = Math.random() * 2 - 1;
  }
  
  const noiseNode = audioContext.createBufferSource();
  noiseNode.buffer = buffer;
  const filter = audioContext.createBiquadFilter();
  filter.type = 'bandpass';
  filter.Q.value = 1.8;
  const gainNode = audioContext.createGain();
  
  noiseNode.connect(filter);
  filter.connect(gainNode);
  gainNode.connect(audioContext.destination);
  
  filter.frequency.setValueAtTime(2800, now);
  filter.frequency.exponentialRampToValueAtTime(7000, now + 0.45);
  filter.frequency.exponentialRampToValueAtTime(3200, now + 1.25);
  
  gainNode.gain.setValueAtTime(0.0, now);
  gainNode.gain.linearRampToValueAtTime(0.024, now + 0.2);
  gainNode.gain.exponentialRampToValueAtTime(0.0001, now + 1.25);
  
  noiseNode.start(now);
  noiseNode.stop(now + 1.3);
}

window.swapCharacterSkin = async function(charName, skinKey) {
  if (!window.sceneEngine) return;
  const lowerName = charName.toLowerCase();
  let targetModel = null;

  if (lowerName === 'adam' && window.sceneEngine.adamCharacter) {
    targetModel = window.sceneEngine.adamCharacter;
  } else if (lowerName === 'eve' && window.sceneEngine.eveCharacter) {
    targetModel = window.sceneEngine.eveCharacter;
  } else if (lowerName === 'cain' && window.sceneEngine.cainCharacter) {
    targetModel = window.sceneEngine.cainCharacter;
  } else if (lowerName === 'abel' && window.sceneEngine.abelCharacter) {
    targetModel = window.sceneEngine.abelCharacter;
  } else if (lowerName === 'noah' && window.sceneEngine.noahCharacter) {
    targetModel = window.sceneEngine.noahCharacter;
  } else if (lowerName === 'builder' && window.sceneEngine.builderCharacter) {
    targetModel = window.sceneEngine.builderCharacter;
  }

  if (targetModel) {
    await targetModel.swapSkin(skinKey);
    console.log(`[SkinSwap] Swapped '${charName}' to '${skinKey}'`);
  } else {
    console.warn(`[SkinSwap] Character '${charName}' not found in active scene.`);
  }
};

function initActionBarListeners() {
  const actionBtns = document.querySelectorAll('.action-btn');
  actionBtns.forEach(btn => {
    btn.addEventListener('click', () => {
      const animName = btn.getAttribute('data-action');
      if (window.sceneEngine && window.sceneEngine.triggerPlayerAction) {
        window.sceneEngine.triggerPlayerAction(animName);
      } else if (window.sceneEngine) {
        const char = window.sceneEngine.adamCharacter || window.sceneEngine.cainCharacter || window.sceneEngine.noahCharacter || window.sceneEngine.builderCharacter;
        if (char && char.playAnimation) {
          char.playAnimation(animName, { loop: false, clampWhenFinished: true });
        }
      }
    });
  });
}

let globalZoomLevel = 1.0;

window.updateZoomUI = function(level) {
  globalZoomLevel = level;
  const zoomText = document.getElementById('zoom-value-text');
  if (zoomText) {
    zoomText.textContent = `${Math.round(level * 100)}%`;
  }
};

window.setZoom = function(level) {
  globalZoomLevel = Math.max(0.5, Math.min(2.5, level));
  if (window.sceneEngine && typeof window.sceneEngine.setZoom === 'function') {
    window.sceneEngine.setZoom(globalZoomLevel);
  } else if (window.sceneEngine && window.sceneEngine.camera) {
    window.sceneEngine.camera.fov = 55 / globalZoomLevel;
    window.sceneEngine.camera.updateProjectionMatrix();
  }
  window.updateZoomUI(globalZoomLevel);
};

window.zoomIn = function(delta = 0.15) {
  window.setZoom(globalZoomLevel + delta);
};

window.zoomOut = function(delta = 0.15) {
  window.setZoom(globalZoomLevel - delta);
};

window.resetZoom = function() {
  window.setZoom(1.0);
};

function initZoomControls() {
  const zoomInBtn = document.getElementById('zoom-in-btn');
  const zoomOutBtn = document.getElementById('zoom-out-btn');
  const zoomIndicatorBtn = document.getElementById('zoom-indicator-btn');

  if (zoomInBtn) zoomInBtn.addEventListener('click', (e) => { e.stopPropagation(); window.zoomIn(); });
  if (zoomOutBtn) zoomOutBtn.addEventListener('click', (e) => { e.stopPropagation(); window.zoomOut(); });
  if (zoomIndicatorBtn) zoomIndicatorBtn.addEventListener('click', (e) => { e.stopPropagation(); window.resetZoom(); });

  // Mouse wheel zoom across canvas
  window.addEventListener('wheel', (e) => {
    const target = e.target;
    if (target && (target.closest('#canvas-wrap') || target.tagName === 'CANVAS')) {
      if (!target.closest('#hub-panel') && !target.closest('#scroll-panel')) {
        e.preventDefault();
        const delta = e.deltaY < 0 ? 0.12 : -0.12;
        window.setZoom(globalZoomLevel + delta);
      }
    }
  }, { passive: false });

  // Keyboard zoom shortcuts
  window.addEventListener('keydown', (e) => {
    if (e.target && (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA')) return;
    if ((e.code === 'Equal' || e.code === 'NumpadAdd') && !e.repeat) {
      window.zoomIn();
    } else if ((e.code === 'Minus' || e.code === 'NumpadSubtract') && !e.repeat) {
      window.zoomOut();
    } else if (e.code === 'Digit0' && !e.repeat) {
      window.resetZoom();
    }
  });
}

window.addEventListener('load', () => {
  initAmbientDust();
  initTouchControls();
  initActionBarListeners();
  initZoomControls();
});

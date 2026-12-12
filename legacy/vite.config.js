import { defineConfig } from 'vite';
import fs from 'node:fs';
import path from 'node:path';

// Local FBX models are fallbacks only: AssetRegistry tries the Hugging Face CDN first.
// Bundling them would add ~292 MB to dist, so they are opt-in for offline demos.
const LOCAL_MODEL_FALLBACKS = [
  'male/adam_black.fbx',
  'male/adam_white.fbx',
  'female/eve_white.fbx',
  'male/man1.fbx',
  'male/man2.fbx',
  'male/old_guy1.fbx',
  'male/swordsman.fbx',
  'female/megan_black.fbx',
];

function copyRuntimePublicAssets() {
  return {
    name: 'copy-runtime-public-assets',
    apply: 'build',
    writeBundle() {
      const includeLocalModels = process.env.OFFLINE_ASSETS === '1';
      const publicRoot = path.resolve('legacy/public');
      const outRoot = path.resolve('dist-legacy');

      const copyFile = (relativePath) => {
        const source = path.join(publicRoot, relativePath);
        const destination = path.join(outRoot, relativePath);
        if (!fs.existsSync(source)) {
          this.warn(`[runtime-assets] Missing public asset: ${relativePath}`);
          return 0;
        }
        fs.mkdirSync(path.dirname(destination), { recursive: true });
        fs.copyFileSync(source, destination);
        return 1;
      };

      let copied = 0;
      const movesDir = path.join(publicRoot, 'animation', 'movements');
      if (fs.existsSync(movesDir)) {
        for (const entry of fs.readdirSync(movesDir)) {
          if (entry.toLowerCase().endsWith('.fbx')) {
            copied += copyFile(path.join('animation', 'movements', entry));
          }
        }
      }

      if (includeLocalModels) {
        for (const model of LOCAL_MODEL_FALLBACKS) {
          copied += copyFile(path.join('models', 'characters', model));
        }
        console.log('[runtime-assets] Bundled local FBX fallbacks (OFFLINE_ASSETS=1).');
      } else {
        console.log('[runtime-assets] Skipped local FBX fallbacks; set OFFLINE_ASSETS=1 for an offline build.');
      }

      console.log(`[runtime-assets] Copied ${copied} runtime public file(s).`);
    }
  };
}

export default defineConfig({
  root: path.resolve('legacy'),
  publicDir: path.resolve('legacy/public'),
  base: '/legacy/',
  plugins: [copyRuntimePublicAssets()],
  resolve: {
    alias: {
      // Force Vite to bypass package exports and load the specific minified ESM file directly
      'onnxruntime-web': path.resolve('node_modules/onnxruntime-web/dist/ort.all.min.mjs'),
    },
  },
  optimizeDeps: {
    include: [
      'three',
      'three/addons/loaders/GLTFLoader.js',
      'three/addons/loaders/FBXLoader.js',
      'three/addons/utils/SkeletonUtils.js',
      'three/addons/postprocessing/EffectComposer.js',
      'three/addons/postprocessing/RenderPass.js',
      'three/addons/postprocessing/UnrealBloomPass.js',
      'three/addons/postprocessing/OutputPass.js'
    ],
    // Exclude these from pre-bundling — they are WASM-heavy and self-contained
    exclude: ['onnxruntime-web', 'kokoro-js', '@realtimex/piper-tts-web'],
  },
  build: {
    outDir: path.resolve('dist-legacy'),
    emptyOutDir: true,
    copyPublicDir: false,
    chunkSizeWarningLimit: 100000, // 100MB — TTS models are huge
    rollupOptions: {
      output: {
        manualChunks(id) {
          if (id.includes('node_modules/three/')) return 'vendor-three';
          if (id.includes('node_modules/gsap/')) return 'vendor-gsap';
        },
      },
    },
    commonjsOptions: {
      transformMixedEsModules: true,
    },
  },
  server: {
    fs: { allow: [path.resolve('.')] },
    // Required for SharedArrayBuffer (WASM threading)
    headers: {
      'Cross-Origin-Embedder-Policy': 'require-corp',
      'Cross-Origin-Opener-Policy': 'same-origin',
    },
  },
  worker: {
    format: 'es',
  },
});

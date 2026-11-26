export const CHARACTER_CONFIG = {
  narrator: { voice: 'af_heart', speed: 0.95 },
  god: { voice: 'am_echo', speed: 0.82 },
  adam: { voice: 'am_adam', speed: 0.90 },
  eve: { voice: 'af_bella', speed: 0.95 },
  serpent: { voice: 'am_michael', speed: 0.78 },
  cain: { voice: 'am_michael', speed: 0.92 },
  abel: { voice: 'am_onyx', speed: 0.92 },
  noah: { voice: 'am_michael', speed: 0.92 },
  nimrod: { voice: 'am_michael', speed: 0.92 },
  builder: { voice: 'am_michael', speed: 0.92 },
  worker: { voice: 'am_michael', speed: 0.92 },
  abram: { voice: 'am_michael', speed: 0.92 },
  abraham: { voice: 'am_michael', speed: 0.92 },
  isaac: { voice: 'am_onyx', speed: 0.94 },
  angel: { voice: 'af_bella', speed: 0.90 },
  jacob: { voice: 'am_michael', speed: 0.92 }
};

export function makeCacheKey(text, voice, modelVersion = 'kokoro-q4-v2') {
  const str = `${text}::${voice}::${modelVersion}`;
  let hash = 0x811c9dc5;
  for (let i = 0; i < str.length; i++) {
    hash ^= str.charCodeAt(i);
    hash = Math.imul(hash, 0x01000193);
  }
  return (hash >>> 0).toString(16);
}

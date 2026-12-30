// The name of a line's voice file: a hash of its text and voice, so editing a line asks for a new recording.
export function makeCacheKey(text, voice, modelVersion = 'kokoro-q4-v2') {
  const str = `${text}::${voice}::${modelVersion}`;
  let hash = 0x811c9dc5;
  for (let i = 0; i < str.length; i++) {
    hash ^= str.charCodeAt(i);
    hash = Math.imul(hash, 0x01000193);
  }
  return (hash >>> 0).toString(16);
}

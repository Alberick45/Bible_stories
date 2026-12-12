import { readFileSync, writeFileSync } from 'node:fs';
const lines = readFileSync(process.argv[2], 'utf8').split(/\r?\n/);
const COUNTS = [22,25,22,31,23,30,25,32,35,29,10,51,22,31,27,36,16,27,25,26,36,31,33,18,40,37,21,43,46,38,18,35,23,35,35,38,29,31,43,38];
const start = lines.findIndex((l) => /^Exodus 1 1\. /.test(l));
const end = lines.findIndex((l, i) => i > start && /^Leviticus 1 1\. /.test(l));
const out = {}; let cur = 0;
const put = (c, v, t) => { (out[c] ||= {})[v] = t.trim(); };
for (let i = start; i < end; i++) {
  const l = lines[i].trim();
  let m = l.match(/^Exodus (\d+) (\d+)\. (.*)$/);
  if (m) { cur = +m[1]; put(cur, +m[2], m[3]); continue; }
  m = l.match(/^(\d+)\. (.*)$/);
  if (m) {
    const v = +m[1];
    let c = cur;
    // a verse that already exists, or beyond the chapter's length, belongs to the previous chapter (columns interleave at page breaks)
    if ((out[c] && out[c][v]) || v > COUNTS[c - 1]) c = c - 1;
    put(c, v, m[2]);
  } else if (l && !/^\d+$/.test(l) && l !== 'EXODUS' && cur) {
    // wrapped continuation of the previous verse
    const c = out[cur]; const last = Math.max(...Object.keys(c).map(Number)); c[last] += ' ' + l;
  }
}
let bad = 0;
COUNTS.forEach((n, i) => { const c = i + 1; for (let v = 1; v <= n; v++) if (!out[c]?.[v]) { bad++; console.log('missing', c, v); } });
console.log('missing total', bad);
writeFileSync(process.argv[3], JSON.stringify(out, null, 0));

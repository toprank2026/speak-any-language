// Downloads stroke data (Make Me a Hanzi via hanzi-writer-data, Arphic Public License)
// for every Han character used in assets/content/<lang>/*.json (+ any extra chars given as args).
//
//   node tool/fetch_strokes.mjs            -> scan content
//   node tool/fetch_strokes.mjs 火山水      -> also fetch these characters
//
// Output: assets/strokes/zh/<codepoint-hex>.json  ({"strokes":[...],"medians":[...]})
import { readFileSync, writeFileSync, existsSync, mkdirSync, readdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const contentDir = join(root, 'assets', 'content', 'zh');
const outDir = join(root, 'assets', 'strokes', 'zh');
const CDN = 'https://cdn.jsdelivr.net/npm/hanzi-writer-data@2.0.1/';
const HAN = /\p{Script=Han}/gu;

mkdirSync(outDir, { recursive: true });

const chars = new Set();
if (existsSync(contentDir)) {
  for (const f of readdirSync(contentDir).filter((f) => f.endsWith('.json'))) {
    const text = readFileSync(join(contentDir, f), 'utf8');
    for (const m of text.matchAll(HAN)) chars.add(m[0]);
  }
}
for (const arg of process.argv.slice(2)) for (const m of arg.matchAll(HAN)) chars.add(m[0]);

const hex = (c) => c.codePointAt(0).toString(16);
const todo = [...chars].filter((c) => !existsSync(join(outDir, `${hex(c)}.json`)));
console.log(`characters: ${chars.size}, already present: ${chars.size - todo.length}, to fetch: ${todo.length}`);

const missing = [];
let done = 0;
async function fetchOne(c) {
  for (let attempt = 1; attempt <= 3; attempt++) {
    try {
      const res = await fetch(CDN + encodeURIComponent(c) + '.json');
      if (res.status === 404) { missing.push(c); return; }
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      const data = await res.json();
      writeFileSync(join(outDir, `${hex(c)}.json`), JSON.stringify({ strokes: data.strokes, medians: data.medians }));
      done++;
      return;
    } catch (e) {
      if (attempt === 3) { missing.push(c); console.error(`failed ${c}: ${e.message}`); }
    }
  }
}

const queue = [...todo];
await Promise.all(Array.from({ length: 8 }, async () => { while (queue.length) await fetchOne(queue.shift()); }));
console.log(`fetched: ${done}`);
if (missing.length) console.log(`missing (${missing.length}): ${missing.join('')}`);

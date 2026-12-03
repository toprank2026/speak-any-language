// Visual QA for the illustration library.
//   node tool/contact_sheet.mjs                          -> all SVGs  -> tool/out/contact_sheet.html
//   node tool/contact_sheet.mjs --out=batch_a man woman  -> only these keys -> tool/out/batch_a.html
// Every SVG is rendered at 160 px and 48 px on colored tiles.
import { readFileSync, writeFileSync, readdirSync, mkdirSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const dir = join(root, 'assets', 'illustrations');
const outDir = join(root, 'tool', 'out');
mkdirSync(outDir, { recursive: true });

const args = process.argv.slice(2);
const outName = (args.find((a) => a.startsWith('--out=')) ?? '--out=contact_sheet').slice(6);
const wanted = args.filter((a) => !a.startsWith('--out='));
const all = existsSync(dir) ? readdirSync(dir).filter((f) => f.endsWith('.svg')).map((f) => f.slice(0, -4)).sort() : [];
const keys = wanted.length ? wanted : all;
const tints = ['#DDF3FC', '#FFF3CC', '#E2F7E8', '#FFE7D6', '#FFE3E4', '#ECE8FF', '#D9F6F3', '#F3E6DA', '#FFE6EE'];

const cards = keys.map((k, i) => {
  const f = join(dir, `${k}.svg`);
  if (!existsSync(f)) return `<div class="card missing">${k}<br>missing</div>`;
  const svg = readFileSync(f, 'utf8');
  const kb = (Buffer.byteLength(svg) / 1024).toFixed(1);
  const bad = /<(text|style|linearGradient|radialGradient|filter|mask|clipPath|image|use|defs)\b/.test(svg) ? ' ⚠ forbidden element' : '';
  const src = 'data:image/svg+xml;utf8,' + encodeURIComponent(svg);
  return `<div class="card" style="background:${tints[i % tints.length]}"><img src="${src}" class="big"><img src="${src}" class="small">` +
    `<div class="cap">${k} <span>${kb} KB${bad}</span></div></div>`;
}).join('\n');

writeFileSync(join(outDir, `${outName}.html`),
  `<!doctype html><meta charset="utf-8"><title>Illustrations (${keys.length})</title><style>
body{font-family:sans-serif;background:#FFFAF2;margin:10px}.grid{display:flex;flex-wrap:wrap;gap:8px}
.card{width:172px;border-radius:14px;padding:6px;position:relative}.big{width:160px;height:160px;display:block}
.small{width:48px;height:48px;position:absolute;right:6px;top:6px;background:#fff;border-radius:8px}
.cap{font-size:12px;text-align:center}.cap span{color:#5B6478;font-size:10px}.missing{background:#FFE3E4;height:120px}</style>
<div class="grid">${cards}</div>`);
console.log(`contact sheet (${keys.length}): ${join(outDir, `${outName}.html`)}`);

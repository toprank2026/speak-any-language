// Pictogram helper.
//   node tool/pictograms.mjs guides   -> tool/pictogram_guides/<key>.svg (glyph in light grey, exact app position)
//   node tool/pictograms.mjs preview  -> tool/out/pictograms_preview.html (illustration | illustration + ink glyph)
import { readFileSync, writeFileSync, existsSync, mkdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
export const PICTOGRAMS = [
  ['一', 'pic_one'], ['二', 'pic_two'], ['三', 'pic_three'], ['上', 'pic_up'], ['下', 'pic_down'],
  ['中', 'pic_middle'], ['大', 'pic_big'], ['小', 'pic_small'], ['人', 'pic_person'], ['天', 'pic_sky'],
  ['日', 'pic_sun'], ['月', 'pic_moon'], ['明', 'pic_bright'], ['山', 'pic_mountain'], ['火', 'pic_fire'],
  ['炎', 'pic_flame'], ['水', 'pic_water'], ['木', 'pic_tree'], ['林', 'pic_woods'], ['森', 'pic_forest'],
  ['土', 'pic_earth'], ['石', 'pic_stone'], ['田', 'pic_field'], ['雨', 'pic_rain'], ['云', 'pic_cloud'],
  ['竹', 'pic_bamboo'], ['米', 'pic_rice'], ['女', 'pic_woman'], ['子', 'pic_child'], ['好', 'pic_good'],
  ['从', 'pic_follow'], ['众', 'pic_crowd'], ['休', 'pic_rest'], ['男', 'pic_man'], ['口', 'pic_mouth'],
  ['品', 'pic_goods'], ['目', 'pic_eye'], ['耳', 'pic_ear'], ['手', 'pic_hand'], ['心', 'pic_heart'],
  ['力', 'pic_strength'], ['马', 'pic_horse'], ['鱼', 'pic_fish'], ['鸟', 'pic_bird'], ['牛', 'pic_ox'],
  ['羊', 'pic_sheep'], ['门', 'pic_door'], ['车', 'pic_vehicle'], ['刀', 'pic_knife'], ['尖', 'pic_sharp'],
];
export const GLYPH_TRANSFORM = 'translate(20 160.625) scale(0.15625 -0.15625)';

const strokesOf = (c) => {
  const f = join(root, 'assets', 'strokes', 'zh', `${c.codePointAt(0).toString(16)}.json`);
  return existsSync(f) ? JSON.parse(readFileSync(f, 'utf8')).strokes : null;
};
const glyphGroup = (strokes, fill, opacity) =>
  `<g id="glyph" transform="${GLYPH_TRANSFORM}" fill="${fill}" opacity="${opacity}">${strokes.map((d) => `<path d="${d}"/>`).join('')}</g>`;

const mode = process.argv[2] ?? 'guides';
if (mode === 'guides') {
  const dir = join(root, 'tool', 'pictogram_guides');
  mkdirSync(dir, { recursive: true });
  for (const [c, key] of PICTOGRAMS) {
    const s = strokesOf(c);
    if (!s) { console.error(`no strokes for ${c}`); continue; }
    writeFileSync(join(dir, `${key}.svg`),
      `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200">` +
      `<rect x="20" y="20" width="160" height="160" fill="none" stroke="#C9CED6" stroke-dasharray="4 4"/>` +
      glyphGroup(s, '#C9CED6', 0.9) + `</svg>`);
  }
  console.log(`guides written to ${dir}`);
} else {
  const outDir = join(root, 'tool', 'out');
  mkdirSync(outDir, { recursive: true });
  const cards = PICTOGRAMS.map(([c, key]) => {
    const f = join(root, 'assets', 'illustrations', `${key}.svg`);
    const s = strokesOf(c);
    if (!existsSync(f)) return `<div class="card missing"><b>${c}</b> ${key}<br>missing</div>`;
    const svg = readFileSync(f, 'utf8');
    const inner = svg.replace(/^[\s\S]*?<svg[^>]*>/, '').replace(/<\/svg>\s*$/, '');
    const overlay = s ? glyphGroup(s, '#1F2A44', 0.92) : '';
    return `<div class="card"><div class="row">` +
      `<svg viewBox="0 0 200 200" class="tile">${inner}</svg>` +
      `<svg viewBox="0 0 200 200" class="tile">${inner}${overlay}</svg>` +
      `</div><div class="cap"><b>${c}</b> ${key}</div></div>`;
  }).join('\n');
  writeFileSync(join(outDir, 'pictograms_preview.html'),
    `<!doctype html><meta charset="utf-8"><title>Pictograms</title><style>
body{font-family:sans-serif;background:#FFFAF2;margin:12px}.grid{display:flex;flex-wrap:wrap;gap:10px}
.card{background:#fff;border-radius:12px;padding:6px;box-shadow:0 1px 3px #0002}.row{display:flex;gap:6px}
.tile{width:150px;height:150px;background:#FFF3CC;border-radius:10px}.cap{font-size:12px;text-align:center;margin-top:4px}
.missing{width:306px;height:170px;display:flex;align-items:center;justify-content:center;color:#D93A40}</style>
<div class="grid">${cards}</div>`);
  console.log(`preview: ${join(outDir, 'pictograms_preview.html')}`);
}

// Validates assets/content/zh/*.json against docs/CONTENT_GUIDE.md.
//   node tool/validate_content.mjs            -> all files present
//   node tool/validate_content.mjs phrases    -> only phrases.json
// Exit code 1 when errors are found. Warnings (e.g. illustration not drawn yet) never fail.
import { readFileSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const guide = readFileSync(join(root, 'docs', 'CONTENT_GUIDE.md'), 'utf8');
const catalogue = new Set(
  [...guide.slice(guide.indexOf('## 6.')).matchAll(/`([a-z][a-z0-9_]*)`/g)].map((m) => m[1]),
);
const COLORS = new Set(['sky', 'sun', 'grass', 'flame', 'coral', 'plum', 'teal', 'earth', 'rose']);
const HAN = /\p{Script=Han}/gu;
const SYLLABLE = /^[a-zāáǎàēéěèīíǐìōóǒòūúǔùǖǘǚǜü]+$/;
const TONED = /[āáǎàēéěèīíǐìōóǒòūúǔùǖǘǚǜ]/g;

const errors = [];
const warnings = [];
const err = (p, m) => errors.push(`${p}: ${m}`);
const ids = new Map();

const hanCount = (s) => (s.match(HAN) ?? []).length;
function checkPinyin(path, text, pinyin) {
  if (typeof pinyin !== 'string') return err(path, 'pinyin missing');
  const n = hanCount(text);
  if (n === 0) { if (pinyin !== '') err(path, `non-Han token "${text}" must have empty pinyin`); return; }
  const syl = pinyin.trim() === '' ? [] : pinyin.trim().split(' ');
  if (pinyin !== pinyin.trim() || /\s{2,}/.test(pinyin)) err(path, `pinyin spacing "${pinyin}"`);
  if (syl.length !== n) err(path, `"${text}" has ${n} Han chars but pinyin "${pinyin}" has ${syl.length} syllables`);
  for (const s of syl) {
    const l = s.toLowerCase();
    if (!SYLLABLE.test(l)) err(path, `bad syllable "${s}" in "${pinyin}"`);
    if ((l.match(TONED) ?? []).length > 1) err(path, `more than one tone mark in "${s}"`);
    if (/[1-5]/.test(s)) err(path, `tone number in "${s}"`);
  }
}
function checkLocalized(path, obj, langs) {
  if (!obj || typeof obj !== 'object') return err(path, 'missing localized text');
  for (const l of langs) if (typeof obj[l] !== 'string' || !obj[l].trim()) err(path, `missing "${l}"`);
  if (obj.ar && !/[؀-ۿ]/.test(obj.ar)) err(path, `"ar" is not Arabic: ${obj.ar}`);
}
function checkId(path, id, scope) {
  if (typeof id !== 'string' || !/^[a-z0-9_]+$/.test(id)) return err(path, `bad id "${id}"`);
  const key = `${scope}:${id}`;
  if (ids.has(key)) err(path, `duplicate id "${id}" (also at ${ids.get(key)})`);
  ids.set(key, path);
}
function checkIllustration(path, key) {
  if (!catalogue.has(key)) return err(path, `illustration "${key}" is not in the catalogue`);
  if (!existsSync(join(root, 'assets', 'illustrations', `${key}.svg`))) warnings.push(`${path}: "${key}.svg" not drawn yet`);
}
function checkArt(path, art) {
  if (!art) return; // optional: falls back to glyph
  switch (art.type) {
    case 'illustration': return checkIllustration(path, art.key);
    case 'color': if (!/^#[0-9A-Fa-f]{6}$/.test(art.value)) err(path, `bad color ${art.value}`); return;
    case 'number': if (!Number.isInteger(art.value) || art.value < 0) err(path, `bad number ${art.value}`); return;
    case 'clock': if (!(art.h >= 0 && art.h <= 23 && art.m >= 0 && art.m <= 59)) err(path, 'bad clock'); return;
    case 'weekday': if (!(art.value >= 1 && art.value <= 7)) err(path, 'bad weekday'); return;
    case 'month': if (!(art.value >= 1 && art.value <= 12)) err(path, 'bad month'); return;
    case 'glyph': return;
    default: err(path, `unknown art type "${art.type}"`);
  }
}
function checkTokens(path, tokens) {
  if (!Array.isArray(tokens) || tokens.length === 0) return err(path, 'tokens missing');
  tokens.forEach((t, i) => {
    if (!Array.isArray(t) || t.length !== 2 || typeof t[0] !== 'string' || !t[0]) return err(`${path}.tokens[${i}]`, 'token must be [text, pinyin]');
    checkPinyin(`${path}.tokens[${i}]`, t[0], t[1]);
  });
  if (hanCount(tokens.map((t) => t[0]).join('')) === 0) err(path, 'sentence has no Chinese');
}
function checkWord(path, w, scope) {
  checkId(path, w.id, scope);
  if (typeof w.text !== 'string' || hanCount(w.text) === 0) err(path, `text "${w.text}" has no Chinese`);
  checkPinyin(path, w.text ?? '', w.pinyin);
  checkLocalized(`${path}.meaning`, w.meaning, ['en', 'ar']);
  checkArt(`${path}.art`, w.art);
  if (w.hsk !== undefined && !(Number.isInteger(w.hsk) && w.hsk >= 1 && w.hsk <= 6)) err(path, 'bad hsk');
  if (w.example) { checkTokens(`${path}.example`, w.example.tokens); checkLocalized(`${path}.example.meaning`, w.example.meaning, ['en', 'ar']); }
}
function checkSentence(path, s, scope) {
  checkId(path, s.id, scope);
  checkTokens(path, s.tokens);
  checkLocalized(`${path}.meaning`, s.meaning, ['en', 'ar']);
  if (s.note) checkLocalized(`${path}.note`, s.note, ['en', 'ar']);
}
function checkCategories(file, data, itemCheck, prefix) {
  if (!Array.isArray(data.categories) || !data.categories.length) return err(file, 'categories missing');
  let total = 0;
  data.categories.forEach((c, ci) => {
    const p = `${file}.categories[${ci}:${c.id}]`;
    checkId(p, c.id, `${file}-cat`);
    checkLocalized(`${p}.title`, c.title, ['en', 'ar', 'zh']);
    checkIllustration(`${p}.icon`, c.icon);
    if (!COLORS.has(c.color)) err(p, `bad color token "${c.color}"`);
    if (!Array.isArray(c.items) || !c.items.length) return err(p, 'items missing');
    c.items.forEach((it, ii) => itemCheck(`${p}.items[${ii}]`, it, prefix));
    total += c.items.length;
  });
  console.log(`${file}: ${data.categories.length} categories, ${total} items`);
}

const only = process.argv[2];
const load = (name) => {
  const f = join(root, 'assets', 'content', 'zh', `${name}.json`);
  if (!existsSync(f) || (only && only !== name)) return null;
  try { return JSON.parse(readFileSync(f, 'utf8')); } catch (e) { err(name, `invalid JSON: ${e.message}`); return null; }
};

const vocab = load('vocabulary');
if (vocab) checkCategories('vocabulary', vocab, checkWord, 'vocab');
const phrases = load('phrases');
if (phrases) checkCategories('phrases', phrases, checkSentence, 'phrase');

const chars = load('characters');
if (chars) {
  const groups = new Set((chars.groups ?? []).map((g) => g.id));
  (chars.groups ?? []).forEach((g, i) => { checkLocalized(`characters.groups[${i}].title`, g.title, ['en', 'ar', 'zh']); if (!COLORS.has(g.color)) err(`characters.groups[${i}]`, 'bad color'); });
  const seen = new Set();
  (chars.characters ?? []).forEach((c, i) => {
    const p = `characters[${i}:${c.char}]`;
    if (typeof c.char !== 'string' || hanCount(c.char) !== 1 || [...c.char].length !== 1) err(p, 'char must be one Han character');
    if (seen.has(c.char)) err(p, 'duplicate char'); seen.add(c.char);
    checkPinyin(p, c.char ?? '', c.pinyin);
    checkLocalized(`${p}.meaning`, c.meaning, ['en', 'ar']);
    checkLocalized(`${p}.story`, c.story, ['en', 'ar']);
    if (!groups.has(c.group)) err(p, `unknown group "${c.group}"`);
    if (!COLORS.has(c.color)) err(p, `bad color "${c.color}"`);
    if (!String(c.illustration).startsWith('pic_')) err(p, 'illustration must be a pic_* key');
    checkIllustration(`${p}.illustration`, c.illustration);
    (c.components ?? []).forEach((x) => { if (hanCount(x) !== 1) err(p, `bad component "${x}"`); });
    if (!Array.isArray(c.compounds) || c.compounds.length < 1) err(p, 'compounds missing');
    (c.compounds ?? []).forEach((w, j) => { checkPinyin(`${p}.compounds[${j}]`, w.text ?? '', w.pinyin); checkLocalized(`${p}.compounds[${j}].meaning`, w.meaning, ['en', 'ar']); });
  });
  console.log(`characters: ${(chars.characters ?? []).length} characters`);
}

const course = load('course');
if (course) {
  let lessons = 0, words = 0, sentences = 0;
  (course.levels ?? []).forEach((lv, li) => {
    const lp = `course.levels[${li}:${lv.id}]`;
    checkId(lp, lv.id, 'level'); checkLocalized(`${lp}.title`, lv.title, ['en', 'ar', 'zh']);
    (lv.units ?? []).forEach((u, ui) => {
      const up = `${lp}.units[${ui}:${u.id}]`;
      checkId(up, u.id, 'unit'); checkLocalized(`${up}.title`, u.title, ['en', 'ar', 'zh']);
      if (u.description) checkLocalized(`${up}.description`, u.description, ['en', 'ar', 'zh']);
      checkIllustration(`${up}.icon`, u.icon);
      if (!COLORS.has(u.color)) err(up, `bad color "${u.color}"`);
      (u.lessons ?? []).forEach((l, i) => {
        const p = `${up}.lessons[${i}:${l.id}]`;
        checkId(p, l.id, 'lesson'); checkLocalized(`${p}.title`, l.title, ['en', 'ar', 'zh']);
        (l.words ?? []).forEach((w, j) => checkWord(`${p}.words[${j}]`, w, `lw-${l.id}`));
        (l.sentences ?? []).forEach((s, j) => checkSentence(`${p}.sentences[${j}]`, s, `ls-${l.id}`));
        if (!(l.words ?? []).length) err(p, 'lesson without words');
        lessons++; words += (l.words ?? []).length; sentences += (l.sentences ?? []).length;
      });
    });
  });
  console.log(`course: ${(course.levels ?? []).length} levels, ${lessons} lessons, ${words} words, ${sentences} sentences`);
}

const uniqWarn = [...new Set(warnings)];
if (uniqWarn.length) console.log(`\n${uniqWarn.length} warnings (first 15):\n  ${uniqWarn.slice(0, 15).join('\n  ')}`);
if (errors.length) { console.log(`\n${errors.length} ERRORS:\n  ${errors.slice(0, 80).join('\n  ')}`); process.exit(1); }
console.log('\nOK — no errors');

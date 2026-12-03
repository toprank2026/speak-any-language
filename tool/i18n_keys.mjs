// Lists every translation key used in lib/ (literal `'key'.tr` / `.trParams`, plus known dynamic keys),
// and — if lib/app/translations exists — reports keys missing from any language map.
import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join } from 'node:path';

const walk = (d) => readdirSync(d).flatMap((f) => (statSync(join(d, f)).isDirectory() ? walk(join(d, f)) : [join(d, f)]));
const files = walk('lib').filter((f) => f.endsWith('.dart') && !f.includes(join('app', 'translations')));
const used = new Set();
for (const f of files) {
  const src = readFileSync(f, 'utf8');
  for (const m of src.matchAll(/'([a-z][a-z0-9_]*)'\s*\.\s*tr(?:Params)?\b/g)) used.add(m[1]);
}
const dynamic = [
  ...['zh', 'en', 'fr', 'de', 'es', 'ja', 'ko'].map((c) => `lang_${c}`),
  ...[1, 2, 3, 4, 5, 6, 7].map((n) => `wd_${n}`),
  ...[1, 2, 3, 4, 5].map((n) => `praise_${n}`),
  'goal_casual', 'goal_regular', 'goal_serious', 'goal_intense',
  'level_new', 'level_new_sub', 'level_some', 'level_some_sub', 'level_conv', 'level_conv_sub',
  'tab_learn', 'tab_phrasebook', 'tab_draw', 'tab_review', 'tab_me',
];
dynamic.forEach((k) => used.add(k));
const keys = [...used].sort();

const dir = 'lib/app/translations';
if (!existsSync(dir)) {
  console.log(keys.join('\n'));
  console.log(`\n${keys.length} keys`);
} else {
  let bad = 0;
  for (const lang of ['en', 'ar', 'zh']) {
    const src = readFileSync(join(dir, `${lang}.dart`), 'utf8');
    const defined = new Set([...src.matchAll(/^\s*'([a-z][a-z0-9_]*)'\s*:/gm)].map((m) => m[1]));
    const missing = keys.filter((k) => !defined.has(k));
    const unused = [...defined].filter((k) => !used.has(k));
    if (missing.length) { bad++; console.log(`${lang}: MISSING ${missing.join(', ')}`); }
    if (unused.length) console.log(`${lang}: unused ${unused.join(', ')}`);
    // @params must match English
    console.log(`${lang}: ${defined.size} defined`);
  }
  console.log(bad ? 'FAIL' : `OK — ${keys.length} keys in all languages`);
  process.exit(bad ? 1 : 0);
}

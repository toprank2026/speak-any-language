# Speak Any — Product & Technical Plan

> Learn languages by **seeing**, **drawing** and **saying** them.
> Target language #1: **Mandarin Chinese**. Interface languages: **English · العربية · 中文**.
> Platform now: **Android APK (Flutter)**. Web version later from the same codebase.

---

## 1. What we took from the three reference apps (and made our own)

| Reference | What we borrow (as an idea) | Our own take |
|---|---|---|
| Phrasebook app (Speak English!) | Two big sections — **Phrases** (everyday topics) and **Vocabulary** (themed word lists); ★ favorites; global search; works offline | "Phrasebook" tab: colorful topic list → paginated item list, pinyin over every character, one-tap audio (TTS), favorites, search by hanzi / pinyin (with or without tones) / meaning |
| Level-based course (HelloChinese) | HSK-style **levels → units → lessons**, game-like exercises, pinyin above characters, stroke writing, sentence building, tones | "Learn" tab: winding roadmap with shaped lesson nodes, 9 exercise types generated from each lesson's words & sentences, XP, streaks, stars |
| Picture method (Chineasy) | Flat, bright, card-based visual language; characters explained as **pictures**; stroke-order writing; spaced-repetition review | "Draw" tab: 50 pictogram "building blocks" — an original SVG illustration per character with the real character strokes drawn on top, morph from picture → character, stroke animation, trace-to-write practice. Every word in the app has SVG art |

Nothing is copied: own name (**Speak Any**), own mascot (**Mo**, an ink drop), own palette, own illustrations.

## 2. Feature map

```
Splash ─► Onboarding (UI language → target language → level → daily goal)
        └► Home (bottom navigation)
            ├─ Learn       roadmap: Level ▸ Unit banner ▸ lesson nodes ▸ Lesson player ▸ Results
            ├─ Phrasebook  Phrases | Vocabulary ▸ category (paginated) ▸ item sheet; Search; Favorites
            ├─ Draw        building-block grid (paginated, filter) ▸ character detail ▸ writing practice
            ├─ Review      SRS flashcards (Again/Hard/Good/Easy), tone trainer, listening & writing drills
            └─ Me          stats, weekly XP chart, settings (UI language, course, goal, pinyin, tone colors, voice speed), reset, licenses
```

### Lesson engine — exercise types
1. **New word card** – art + animated strokes + pinyin + meaning + audio
2. **Pick the meaning** – see hanzi, choose meaning (picture options)
3. **Pick the character** – see meaning/picture, choose hanzi
4. **Listening** – hear it, choose hanzi
5. **Match pairs** – hanzi ↔ meaning
6. **Tone choice** – hear a syllable, choose mā / má / mǎ / mà
7. **Build the sentence** – arrange word tiles (always LTR, even in Arabic UI)
8. **Sentence listening** – hear a sentence, choose its meaning
9. **Write it** – trace the character stroke by stroke (stroke matcher)

Wrong answers are re-queued once; stars from accuracy (≥90% ★★★, ≥70% ★★, else ★); XP = 10 + 5×stars.

## 3. Architecture (GetX, feature-first, language-pluggable)

```
lib/
 ├─ main.dart                      bootstrap: init GetxServices, runApp
 ├─ app/                           GetMaterialApp, routes, theme, translations (merged from modules)
 ├─ core/
 │   ├─ languages/                 LanguageSpec + LanguageRegistry (zh live; en/fr/de/es/ja/ko "soon")
 │   ├─ models/                    LocalizedText, ArtSpec, Word, Phrase, Category, Course…, Pictogram
 │   ├─ pagination/                PageResult<T>, PagingController<T> (GetX), PagedListView/GridView
 │   ├─ services/                  Storage(SharedPreferences) · Settings · Content · Progress · SRS
 │   │                              · Favorites · TTS · Strokes
 │   ├─ art/                       IllustrationFactory (runtime SVG for colors/numbers/clocks/calendars)
 │   ├─ hanzi/                     SVG path parser, stroke painter/animator, stroke matcher
 │   └─ widgets/                   design-system components (chunky buttons, cards, ArtView, HanziView, RubyText…)
 └─ modules/<feature>/             binding · controller · view · widgets · <feature>_strings.dart
```

* **State management / DI / routing / i18n:** GetX (`GetxService`, `Bindings`, `Obx`, named routes, `Translations`).
* **Persistence:** `shared_preferences` behind `StorageService`; every progress key is namespaced by target language (`progress.zh`, `srs.zh`, `favorites.zh`).
* **Pagination:** repositories return `PageResult<T>`; a generic `PagingController<T>` drives infinite scroll for phrase/vocabulary lists, search, favorites and the character grid. The local asset data source can be swapped for a REST API (web version / cloud content) without touching UI.
* **Audio:** `flutter_tts` (zh-CN voice; normal & slow speed). Works on Android and web.
* **Drawings:** `flutter_svg` for the illustration library (+ runtime-generated SVG); characters are drawn from **stroke path data** (Make Me a Hanzi / hanzi-writer-data, Arphic Public License) with a custom painter — animated stroke order and trace-to-write.
* **RTL:** Arabic UI flips the layout; Chinese text areas (sentence tiles, ruby text) are pinned LTR.
* **Web-ready:** no `dart:io`; every package supports web.

### Adding a new target language later (e.g. French)
1. Add `assets/content/fr/` with the same JSON schema (`course.json`, `vocabulary.json`, `phrases.json`).
2. Flip `available: true` for `fr` in `LanguageRegistry` (features: `hasCharacters: false`, `hasTones: false`, `ttsLocale: fr-FR`).
3. Illustrations are language-agnostic (`assets/illustrations/<concept>.svg`) and are reused as-is.
The Draw tab and tone/writing exercises hide themselves automatically for languages without characters/tones.

## 4. Content plan (Chinese course)

| Dataset | File | Size |
|---|---|---|
| Course | `assets/content/zh/course.json` | 3 levels · 13 units · ~40 lessons · ~180 words · ~50 sentences |
| Building blocks | `assets/content/zh/characters.json` | 50 pictogram characters with stories & compounds |
| Phrasebook – phrases | `assets/content/zh/phrases.json` | ~15 topics · ~250 phrases (word-segmented, pinyin per character) |
| Phrasebook – vocabulary | `assets/content/zh/vocabulary.json` | ~19 topics · ~330 words |
| Illustrations | `assets/illustrations/*.svg` | ~270 original flat SVGs (50 pictograms + concepts) |
| Stroke data | `assets/strokes/zh/<codepoint>.json` | every Han character used anywhere |

Schemas and the illustration catalogue live in [`CONTENT_GUIDE.md`](CONTENT_GUIDE.md); `tool/validate_content.mjs` checks every file.

## 5. Design system (inspired by flat picture-book style)

* Palette: Sky `#33B5E5` (primary) · Sun `#FFC93C` · Grass `#4CC06E` · Flame `#FF8A3D` · Coral `#FF5A5F` · Plum `#8E7CF0` · Teal `#20C5B5` · Ink `#1F2A44` · Paper `#FFFAF2`.
* Tone colors: 1 red · 2 green · 3 blue · 4 purple · neutral grey.
* Type: Poppins (Latin & pinyin), Tajawal (Arabic), system CJK for hanzi.
* Shapes: 24px rounded cards, chunky 3-D buttons, landscape hills on the roadmap, circle/diamond/hexagon lesson nodes.

## 6. Milestones

1. **Research & plan** — reference study via Chrome, this document. ✅
2. **Foundation** — project, dependencies, theme, fonts, translations, services, models, pagination.
3. **Content pipeline** — schemas, course, phrasebook, characters, illustration library, stroke data, validator.
4. **Features** — onboarding, roadmap, lesson engine, phrasebook, draw/writing, review (SRS), profile/settings.
5. **QA & release** — `flutter analyze`, unit tests, visual QA, release APK.
6. **Next** — web build, more HSK levels, speech recognition, cloud sync/accounts, more target languages.

# Speak Any

Learn languages by seeing, hearing and drawing them. **Chinese** is the first course; the app
interface speaks **English, Arabic (RTL) and Chinese**. Built with Flutter for Android (a web
build is planned).

| Tab | What it does |
|---|---|
| **Learn** | A level roadmap (3 levels → 13 units → 41 lessons). Lessons mix 9 exercise types: new word, picture / meaning / character / listening choice, match pairs, tones, build a sentence, sentence meaning, and stroke-order writing. Stars, XP, streaks, placement. |
| **Phrases** | Phrasebook: 15 phrase sections (248 phrases) and 19 vocabulary topics (311 words) with pinyin, audio, favorites, search (characters, toneless pinyin or meaning in any UI language) and infinite-scroll pagination. |
| **Draw** | 50 picture characters: each SVG picture morphs into its character, with stroke animation, a picture story, components, compounds and trace-to-write practice. |
| **Review** | Spaced-repetition flashcards (SM-2 style) and drills: mixed, listening, tones, writing. |
| **Me** | Stats, weekly XP chart, interface language, course, daily goal, pinyin / tone colors, speech speed, licenses, reset. |

## Run

```bash
flutter pub get
flutter run                      # debug on a connected device
flutter build apk --release      # build/app/outputs/flutter-apk/app-release.apk
flutter test                     # unit + content tests
```

Pronunciation uses the phone's text-to-speech engine (Google Speech Services with a Chinese voice).

## Architecture

```
lib/
  app/        bootstrap (DI), routes + typed route args, theme, translations (en/ar/zh)
  core/
    languages/   LanguageRegistry: target-language specs + feature flags (characters, tones)
    models/      content models (Word, Sentence, Lesson, Pictogram, LocalizedText…)
    services/    Storage (SharedPreferences), Settings, Content (+ swappable ContentSource),
                 repositories (paginated phrasebook/search/characters), Progress, SRS,
                 Favorites, TTS, Stroke data
    pagination/  Paginator<T> + PageResult<T> (source-agnostic infinite scroll)
    hanzi/       stroke data parser, painter (animated strokes), stroke matcher
    art/         generated SVG art (colors, numbers, clocks, calendars) + mascot
    widgets/     design system (chunky buttons, cards, ruby pinyin, art, writing board…)
  modules/    feature-first GetX modules: splash, onboarding, home, learn, lesson,
              phrasebook, characters, review, profile (controller + binding + view)
assets/
  content/<lang>/   course.json, vocabulary.json, phrases.json, characters.json
  illustrations/    language-agnostic SVG pictures (shared by every course)
  strokes/zh/       stroke data per character (Make Me a Hanzi, Arphic PL)
tool/               content validator, course builder, stroke fetcher, i18n checker, icon renderer
```

State management, DI and routing use **GetX**; persistence uses **SharedPreferences** (progress,
SRS cards and favorites are namespaced per course).

## Add a course (e.g. French)

1. Write `assets/content/fr/*.json` following `docs/CONTENT_GUIDE.md` (same schema as `zh`),
   and add the folder to `pubspec.yaml`.
2. Set `available: true` for `fr` in `lib/core/languages/language_registry.dart`.
   Feature flags hide what does not apply (no Draw tab or tone drills for French).
3. `node tool/validate_content.mjs` and `flutter test`.

## Add an interface language

Create `lib/app/translations/<code>.dart` with the same keys as `en.dart`, register it in
`app_translations.dart` and `UiLanguages.all`, add the code to every `LocalizedText` in the
content, then run `node tool/i18n_keys.mjs`.

## Content tools

```bash
node tool/validate_content.mjs [vocabulary|phrases|characters|course]
node tool/build_course.mjs          # regenerates course.json
node tool/fetch_strokes.mjs         # downloads stroke data for every character in the content
node tool/i18n_keys.mjs             # checks translation keys in all UI languages
flutter test tool/render_icons_test.dart && dart run flutter_launcher_icons
```

## Credits

Stroke data: Make Me a Hanzi / hanzi-writer-data (Arphic Public License). Fonts: Poppins and
Tajawal (SIL OFL). All illustrations and the mascot "Mo" are original to this project.

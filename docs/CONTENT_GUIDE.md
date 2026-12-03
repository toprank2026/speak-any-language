# Speak Any — Content & Illustration Guide (the contract)

Everything under `assets/` must follow this guide. `node tool/validate_content.mjs` enforces it.

---

## 1. Language rules

### Chinese / pinyin
* **Simplified Chinese**, natural modern Mandarin (mainland usage).
* Pinyin uses **tone marks** (ā á ǎ à · ē é ě è · ī í ǐ ì · ō ó ǒ ò · ū ú ǔ ù · ǖ ǘ ǚ ǜ · ü), never tone numbers.
* **Exactly one syllable per Han character, separated by single spaces**: `"nǐ hǎo"`, `"Zhōng guó"`, `"xiè xie"`, `"nǚ ér"`.
  The app joins syllables itself (`xièxie`, `nǚ'ér`) and aligns each syllable above its character.
* Neutral tone has no mark: `xiè xie`, `mā ma`, `bà ba`, `gē ge`, `míng zi`, `ma`, `de`, `le`, `ne`, `ba`.
* Tone sandhi: write **一** and **不** with the changed tone as commonly taught (`yí ge`, `yì qǐ`, `bú shì`, `bú kè qi`);
  write 3rd-tone sandhi in citation form (`nǐ hǎo`, not `ní hǎo`).
* Lowercase, except proper nouns (`Zhōng guó`, `Běi jīng`, `Wēi xìn`). Do **not** capitalise sentence starts (the app does).
* **No erhua** (avoid 哪儿/这儿/一点儿 → use 哪里/这里/一点) so that syllables always match characters.
* Non-Han tokens (punctuation, digits, Latin letters) have pinyin `""`.

### Arabic
* Modern Standard Arabic, natural and correct (gender/number agreement). No full tashkeel; add a vowel mark only where it removes real ambiguity.
* Arabic punctuation where natural (`؟` `،`).

### English
* Short, natural glosses (`"cooked rice"`, `"to eat"` → prefer `"eat"` for verbs in vocabulary lists).

### IDs
Lowercase ASCII snake_case, unique per file: vocabulary `v_<category>_<nn>`, phrases `p_<category>_<nn>`.

---

## 2. Schemas

### 2.1 `assets/content/zh/vocabulary.json`
```json
{
  "language": "zh",
  "categories": [
    {
      "id": "food",
      "title": { "en": "Food", "ar": "الطعام", "zh": "食物" },
      "icon": "noodles",
      "color": "flame",
      "items": [
        {
          "id": "v_food_01",
          "text": "米饭",
          "pinyin": "mǐ fàn",
          "meaning": { "en": "cooked rice", "ar": "أرز مطبوخ" },
          "art": { "type": "illustration", "key": "rice" },
          "hsk": 1,
          "example": {
            "tokens": [["我", "wǒ"], ["吃", "chī"], ["米饭", "mǐ fàn"], ["。", ""]],
            "meaning": { "en": "I eat rice.", "ar": "أنا آكل الأرز." }
          }
        }
      ]
    }
  ]
}
```
* `title` needs `en`, `ar`, `zh` (it is UI text). Item `meaning` needs `en` and `ar`.
* `hsk` (1–6) and `example` are optional (add an example to roughly one item in three).
* `icon` = an illustration key (see §4). `color` = a color token (see §3).

### 2.2 `assets/content/zh/phrases.json`
```json
{
  "language": "zh",
  "categories": [
    {
      "id": "basics",
      "title": { "en": "Basic phrases", "ar": "عبارات أساسية", "zh": "基本用语" },
      "icon": "hello",
      "color": "sky",
      "items": [
        {
          "id": "p_basics_01",
          "tokens": [["你好", "nǐ hǎo"], ["！", ""]],
          "meaning": { "en": "Hello!", "ar": "مرحبًا!" },
          "note": { "en": "The most common greeting.", "ar": "أكثر تحية شيوعًا." }
        }
      ]
    }
  ]
}
```
* `tokens` = word-level segmentation as a learner's dictionary would split it (`我 / 是 / 学生 / 。`, `你 / 叫 / 什么 / 名字 / ？`).
  Each token is `[hanzi, pinyin]` with one syllable per Han character. End every phrase with a Chinese punctuation token (`。！？`).
* `note` is optional (short usage / culture tip).

### 2.3 `assets/content/zh/characters.json` (pictogram building blocks)
```json
{
  "language": "zh",
  "groups": [
    { "id": "basics", "title": { "en": "Basics", "ar": "الأساسيات", "zh": "基础" }, "color": "sky" }
  ],
  "characters": [
    {
      "char": "火",
      "pinyin": "huǒ",
      "meaning": { "en": "fire", "ar": "نار" },
      "group": "nature",
      "illustration": "pic_fire",
      "color": "flame",
      "story": { "en": "A flame leaps up with two sparks flying off its sides.", "ar": "لهب يرتفع وتتطاير منه شرارتان على الجانبين." },
      "components": [],
      "compounds": [
        { "text": "火山", "pinyin": "huǒ shān", "meaning": { "en": "volcano", "ar": "بركان" } }
      ]
    }
  ]
}
```
* `components`: for compound characters, the building blocks they are made of (`林` → `["木","木"]`, `好` → `["女","子"]`).
* `compounds`: 2–4 common words that contain the character (with pinyin + meanings).

### 2.4 `assets/content/zh/course.json` (written by the core team)
Levels → units → lessons; each lesson lists its `words` (same shape as a vocabulary item) and `sentences` (same shape as a phrase).

---

## 3. Color tokens (cards, categories)
`sky` `sun` `grass` `flame` `coral` `plum` `teal` `earth` `rose`

---

## 4. Art specs (`"art"` field)
| type | example | rendering |
|---|---|---|
| `illustration` | `{"type":"illustration","key":"apple"}` | SVG from `assets/illustrations/<key>.svg` — key **must** be in the catalogue below |
| `color` | `{"type":"color","value":"#E53935"}` | paint splash in that color (use for color words) |
| `number` | `{"type":"number","value":3}` | dots (1–10) or a numeral badge (>10) |
| `clock` | `{"type":"clock","h":3,"m":30}` | clock face |
| `weekday` | `{"type":"weekday","value":1}` | 7-day calendar strip, Monday = 1 … Sunday = 7 |
| `month` | `{"type":"month","value":12}` | calendar page, month 1–12 |
| `glyph` | `{"type":"glyph"}` | decorative tile + the word drawn stroke-by-stroke (use when no illustration fits) |

---

## 5. Illustration style guide (SVG)

* Root exactly: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200">` — no `width`/`height`.
* **Transparent background** (the app paints the colored card behind). No full-size background rectangle.
* Subject centered inside 16‥184, balanced, bold silhouette. Optional ground shadow:
  `<ellipse cx="100" cy="182" rx="56" ry="7" fill="#1F2A44" opacity="0.1"/>`
* Flat vector only: `path circle ellipse rect polygon polyline line g` (`transform` allowed).
  **Forbidden:** `text`, `style`/CSS classes, gradients, filters, masks, clipPath, `image`, `use`, `defs`, external refs.
* Colors only from the palette below (+ `opacity` attribute for tints). Fills via the `fill` attribute.
* Lines: `stroke-linecap="round" stroke-linejoin="round"`, stroke-width 3–8.
* Shading: at most one darker tone of the base color as a flat shape on one side; highlights: small white shapes with `opacity` 0.35–0.6.
* Faces: eyes = ink circles r≈3–4; smile = ink stroke width 3; cheeks = `#FF8FB1` opacity 0.6.
  Skin tones vary across people: `#F6CBA4` `#E5A982` `#C98A5E`. Hair: `#1F2A44` `#5B3A29` `#8A5A3B` `#D9D9D9` (elders).
* ≤ 4 KB and ≤ 45 elements per file; integers (or 1 decimal) for coordinates. Must read clearly at 48 px and at 240 px.

**Illustration palette**
| name | hex | name | hex | name | hex |
|---|---|---|---|---|---|
| Ink | `#1F2A44` | InkSoft | `#5B6478` | White | `#FFFFFF` |
| Cloud | `#F2F4F7` | Silver | `#C9CED6` | Sand | `#F1D9B5` |
| Sky | `#33B5E5` | SkyDark | `#1E8FC0` | SkyLight | `#BDE8F8` |
| Sun | `#FFC93C` | SunDark | `#F2A900` | SunLight | `#FFE69A` |
| Grass | `#4CC06E` | GrassDark | `#2E9B50` | GrassLight | `#A8E6B8` |
| Flame | `#FF8A3D` | FlameDark | `#E5671B` | FlameLight | `#FFC49B` |
| Coral | `#FF5A5F` | CoralDark | `#D93A40` | Rose | `#FF8FB1` |
| Plum | `#8E7CF0` | PlumDark | `#6A57D1` | Teal | `#20C5B5` |
| TealDark | `#0F9A8C` | Earth | `#A9744F` | EarthDark | `#7A4E31` |

### Pictograms (`pic_*`) — extra rules
The app draws the **real character in ink (`#1F2A44`) on top of the illustration**, inside the square (20,20)–(180,180), using
stroke data with this exact transform: `translate(20 160.625) scale(0.15625 -0.15625)` (1024-unit glyph space, y-up, baseline 900).
`tool/pictogram_guides/<key>.svg` shows each glyph in exactly that position. Design the picture so that its main shapes
**follow the strokes** (山 = three peaks where the three verticals are; 人 = a walking person whose legs are the two strokes;
火 = a flame whose sparks sit where the two dots are). The final file must **not** contain the glyph (the app draws it).
Keep ink-dark areas away from where strokes pass so the character stays readable.

---

## 6. Illustration catalogue (keys)

### Batch P — pictograms (50)
| char | key | idea | char | key | idea |
|---|---|---|---|---|---|
| 一 | `pic_one` | one long horizontal log | 二 | `pic_two` | two horizontal logs/clouds |
| 三 | `pic_three` | three horizontal layers | 上 | `pic_up` | a flag/bird rising above the ground line |
| 下 | `pic_down` | a lantern/root hanging below a beam | 中 | `pic_middle` | arrow through the center of a target |
| 大 | `pic_big` | a person stretching arms & legs wide | 小 | `pic_small` | a tiny sprout with two small leaves |
| 人 | `pic_person` | a person walking (two legs) | 天 | `pic_sky` | a big person with the sky band above the head |
| 日 | `pic_sun` | the sun in a window-like frame | 月 | `pic_moon` | a tall crescent moon with two clouds |
| 明 | `pic_bright` | sun and moon side by side, shining | 山 | `pic_mountain` | three peaks, middle tallest |
| 火 | `pic_fire` | flame with two sparks | 炎 | `pic_flame` | two stacked flames (blaze) |
| 水 | `pic_water` | a stream with splashes on both sides | 木 | `pic_tree` | tree with branches and roots |
| 林 | `pic_woods` | two trees | 森 | `pic_forest` | three trees (one above two) |
| 土 | `pic_earth` | a sprout on a mound of soil | 石 | `pic_stone` | a rock below a cliff |
| 田 | `pic_field` | rice field in four plots | 雨 | `pic_rain` | raindrops under a sky/cloud |
| 云 | `pic_cloud` | a curling cloud | 竹 | `pic_bamboo` | two bamboo stalks with leaves |
| 米 | `pic_rice` | rice grains scattering in 8 directions | 女 | `pic_woman` | a graceful woman figure |
| 子 | `pic_child` | a swaddled baby with open arms | 好 | `pic_good` | mother hugging child |
| 从 | `pic_follow` | one person following another | 众 | `pic_crowd` | three people (one above two) |
| 休 | `pic_rest` | a person resting against a tree | 男 | `pic_man` | a man plowing a field |
| 口 | `pic_mouth` | an open mouth | 品 | `pic_goods` | three boxes stacked (one above two) |
| 目 | `pic_eye` | an eye turned upright | 耳 | `pic_ear` | an ear |
| 手 | `pic_hand` | an open hand | 心 | `pic_heart` | a heart with beats/dots |
| 力 | `pic_strength` | a flexing arm / plow | 马 | `pic_horse` | a horse |
| 鱼 | `pic_fish` | a fish (head up, tail down) | 鸟 | `pic_bird` | a bird |
| 牛 | `pic_ox` | ox head with horns | 羊 | `pic_sheep` | ram head with curly horns |
| 门 | `pic_door` | an open double door | 车 | `pic_vehicle` | a cart seen from above |
| 刀 | `pic_knife` | a cleaver/knife | 尖 | `pic_sharp` | a sharp point (small above big) |

### Batch A — people, family, jobs, body, feelings (61)
`man` adult man · `woman` adult woman · `boy` young boy with cap · `girl` young girl with pigtails · `baby` baby with pacifier ·
`grandpa` old man with cane · `grandma` old woman with glasses and bun · `family` two adults and two kids · `friends` two friends arm in arm ·
`me` person pointing at own chest · `you` hand pointing at the viewer · `he` man (sky-blue tones) · `she` woman (rose tones) · `we` three people huddled · `they` a group of three seen at a distance ·
`hello` waving hand with motion lines · `thank_you` two hands holding a heart · `goodbye` waving hand + small suitcase · `sorry` apologetic face with sweat drop ·
`no_problem` OK hand sign with sparkle · `please` hand offering a flower · `welcome` open door with mat and light · `name` blank name-tag badge ·
`father` man with mustache & glasses · `mother` woman with bun & earrings · `older_brother` tall teen boy · `older_sister` tall teen girl with ponytail ·
`younger_brother` small boy with toy car · `younger_sister` small girl with bow · `son` boy with backpack · `daughter` girl holding a flower ·
`student` person with backpack & book · `teacher` person pointing at a blackboard · `doctor` white coat & stethoscope · `nurse` nurse with cap & cross ·
`police` officer with cap & badge · `chef` chef hat & ladle · `driver` person at a steering wheel · `farmer` straw hat & wheat · `worker` hard hat & wrench ·
`businessperson` suit & briefcase · `waiter` waiter with tray ·
`head` head in profile · `nose` nose close-up · `tooth` shiny tooth · `hair` hair with comb · `arm` flexed arm · `leg` leg with sneaker · `foot` bare foot ·
`belly` round belly · `body` full body doing a star jump ·
`happy` big-smile face · `sad` face with a tear · `angry` red angry face · `tired` sleepy face with zzz · `surprised` open-mouth face ·
`scared` trembling face · `sick` face with thermometer · `love` heart with sparkles · `hungry` face looking at an empty plate · `thirsty` face with an empty glass

### Batch B — food, drinks, animals (53)
`rice` bowl of rice · `noodles` bowl of noodles with chopsticks · `dumplings` three dumplings · `baozi` steamed buns in a steamer · `bread` loaf ·
`egg` eggs · `meat` steak · `chicken_meat` drumstick · `fish_dish` fish on a plate · `vegetables` broccoli, carrot & leaf · `tomato` · `potato` · `carrot` ·
`cabbage` · `apple` · `banana` · `orange` · `watermelon` slice · `grapes` · `strawberry` · `pear` · `fruit` fruit basket · `cake` slice of cake ·
`ice_cream` cone · `candy` wrapped candy · `soup` steaming bowl · `tofu` tofu cubes · `chopsticks` pair of chopsticks · `mooncake` mooncake · `hotpot` hotpot ·
`tea` teapot & cup · `coffee` mug with steam · `milk` milk carton · `water_glass` glass of water · `juice` orange juice with straw · `beer` beer mug ·
`bubble_tea` bubble tea · `cola` soda can ·
`dog` · `cat` · `panda` · `pig` · `hen` · `rabbit` · `tiger` · `monkey` · `elephant` · `duck` · `dragon` Chinese dragon head · `snake` · `mouse` · `bear` · `lion`

### Batch C — places, transport, objects, clothes (59)
`house` · `school` · `hospital` · `shop` · `supermarket` cart in front of a store · `restaurant` · `hotel` · `bank` · `train_station` · `airport` control tower & plane ·
`park` bench & tree · `toilet` WC sign/door · `library` shelves of books · `cinema` screen & popcorn · `china` Great Wall section · `city` skyline ·
`office` office building · `world` globe ·
`car` · `taxi` · `bus` · `train` · `plane` · `bicycle` · `boat` · `subway` metro train · `motorcycle` ·
`book` · `cup` · `phone` smartphone · `computer` laptop · `tv` · `bag` handbag · `umbrella` · `key` · `money` coins & banknote · `clock` wall clock ·
`chair` · `table` · `bed` · `pen` · `glasses` · `gift` · `ticket` · `ball` · `camera` · `watch` wristwatch · `map` folded map · `window` · `lamp` ·
`letter` envelope · `newspaper` ·
`shirt` · `pants` · `dress` · `shoes` · `hat` · `coat` · `socks`

### Batch D — nature, weather, seasons, time, actions, abstract (68)
`flower` · `grass` · `sea` waves · `river` · `star` · `rainbow` · `leaf` ·
`sunny` sun with rays · `cloudy` sun behind a cloud · `windy` wind swirls & leaf · `snow` snowflake & snowman · `hot` thermometer high + sun ·
`cold` thermometer low + snowflake · `weather` sun/cloud/rain forecast icon · `thunder` cloud with lightning ·
`spring` blossom branch · `summer` beach umbrella & sun · `autumn` maple leaves · `winter` snowy pine ·
`today` calendar page with a star · `tomorrow` calendar with arrow → · `yesterday` calendar with arrow ← · `now` stopwatch · `morning` sunrise over a hill ·
`noon` sun high in the sky · `evening` sunset · `night` moon & stars · `week` 7-day strip · `year` calendar with many pages · `birthday` cake with candles · `time` hourglass ·
`eat` bowl & chopsticks with steam · `drink` cup with straw & bubbles · `sleep` pillow with zzz & moon · `walk` footprints · `run` running shoe with speed lines ·
`read` open book with sparkles · `write` pencil writing on paper · `speak` two speech bubbles · `listen` ear with sound waves · `look` binoculars ·
`sing` microphone with notes · `dance` dancing shoes & notes · `swim` goggles & waves · `cook` frying pan on a flame · `work` briefcase ·
`study` books & desk lamp · `play` game ball & controller · `buy` shopping cart · `think` thought bubble with lightbulb · `go` signpost arrow forward ·
`come` arrow pointing into a house · `sit` chair with cushion · `call` ringing phone ·
`yes` check mark in a circle · `no` prohibition sign · `question` question-mark bubble · `many` a pile of blocks · `few` two small blocks ·
`good` thumbs up · `bad` thumbs down · `new` sparkling badge · `old` antique cracked vase · `expensive` price tag with up arrow & gem ·
`cheap` price tag with down arrow · `fast` rocket with speed lines · `slow` snail · `beautiful` sparkling gem & flower

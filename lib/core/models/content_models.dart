import '../languages/language_registry.dart';
import '../utils/pinyin.dart';

/// Text in several interface languages (`{"en": "...", "ar": "...", "zh": "..."}`).
class LocalizedText {
  const LocalizedText(this.values);

  factory LocalizedText.fromJson(Object? json) => json is Map ? LocalizedText(json.map((k, v) => MapEntry('$k', '$v'))) : const LocalizedText({});

  final Map<String, String> values;

  String get _fallback => values['en'] ?? (values.isEmpty ? '' : values.values.first);

  /// UI text (titles, descriptions) in the interface language.
  String get ui => values[LangContext.ui] ?? _fallback;

  /// Meaning of target-language content. A learner whose interface language *is* the
  /// target language gets the English gloss instead of the word itself.
  String get meaning => LangContext.ui == LangContext.target ? _fallback : (values[LangContext.ui] ?? _fallback);

  String of(String lang) => values[lang] ?? _fallback;
  Iterable<String> get all => values.values;
  bool get isEmpty => values.isEmpty;
}

enum ArtType { illustration, color, number, clock, weekday, month, glyph }

/// How a word is drawn (see docs/CONTENT_GUIDE.md §4).
class ArtSpec {
  const ArtSpec(this.type, {this.key, this.color, this.value = 0, this.hour = 0, this.minute = 0});
  const ArtSpec.illustration(String this.key) : type = ArtType.illustration, color = null, value = 0, hour = 0, minute = 0;

  factory ArtSpec.fromJson(Object? json) {
    if (json is! Map) return glyph;
    int i(String k) => (json[k] as num?)?.toInt() ?? 0;
    return switch (json['type']) {
      'illustration' => ArtSpec(ArtType.illustration, key: json['key'] as String?),
      'color' => ArtSpec(ArtType.color, color: json['value'] as String?),
      'number' => ArtSpec(ArtType.number, value: i('value')),
      'clock' => ArtSpec(ArtType.clock, hour: i('h'), minute: i('m')),
      'weekday' => ArtSpec(ArtType.weekday, value: i('value')),
      'month' => ArtSpec(ArtType.month, value: i('value')),
      _ => glyph,
    };
  }

  static const glyph = ArtSpec(ArtType.glyph);

  final ArtType type;
  final String? key;
  final String? color;
  final int value;
  final int hour;
  final int minute;

  bool get isPictogram => type == ArtType.illustration && (key?.startsWith('pic_') ?? false);
}

/// One word of a sentence: `["学生", "xué sheng"]`. Punctuation has empty pinyin.
class Token {
  const Token(this.text, this.pinyin);

  factory Token.fromJson(Object? json) {
    final l = json as List;
    return Token('${l[0]}', '${l[1]}');
  }

  final String text;
  final String pinyin;

  List<String> get syllables => pinyin.isEmpty ? const [] : pinyin.split(' ');
  bool get isPunctuation => syllables.isEmpty && Pinyin.isPunctuation(text);
}

class Sentence {
  Sentence({required this.id, required this.tokens, required this.meaning, this.note, this.categoryId});

  factory Sentence.fromJson(Map<String, dynamic> j, {String? categoryId}) => Sentence(
    id: j['id'] as String,
    tokens: (j['tokens'] as List).map(Token.fromJson).toList(),
    meaning: LocalizedText.fromJson(j['meaning']),
    note: j['note'] == null ? null : LocalizedText.fromJson(j['note']),
    categoryId: categoryId,
  );

  final String id;
  final List<Token> tokens;
  final LocalizedText meaning;
  final LocalizedText? note;
  final String? categoryId;

  late final String text = tokens.map((t) => t.text).join();
  late final String pinyin = Pinyin.ofTokens(tokens);

  /// Tokens without punctuation (the tiles of a sentence-building exercise).
  List<Token> get words => tokens.where((t) => !t.isPunctuation).toList();
}

class Word {
  Word({
    required this.id,
    required this.text,
    required this.pinyinRaw,
    required this.meaning,
    this.art = ArtSpec.glyph,
    this.hsk,
    this.example,
    this.categoryId,
  });

  factory Word.fromJson(Map<String, dynamic> j, {String? categoryId}) => Word(
    id: j['id'] as String? ?? 'w_${j['text']}',
    text: j['text'] as String,
    pinyinRaw: j['pinyin'] as String? ?? '',
    meaning: LocalizedText.fromJson(j['meaning']),
    art: ArtSpec.fromJson(j['art']),
    hsk: (j['hsk'] as num?)?.toInt(),
    example: j['example'] is Map ? Sentence.fromJson({'id': 'ex_${j['id']}', ...Map<String, dynamic>.from(j['example'] as Map)}) : null,
    categoryId: categoryId,
  );

  final String id;
  final String text;

  /// Space-separated syllables, one per character (`"xiè xie"`).
  final String pinyinRaw;
  final LocalizedText meaning;
  final ArtSpec art;
  final int? hsk;
  final Sentence? example;
  final String? categoryId;

  List<String> get syllables => pinyinRaw.isEmpty ? const [] : pinyinRaw.split(' ');

  /// Display pinyin (`xièxie`, `nǚ'ér`).
  late final String pinyin = Pinyin.join(syllables);

  List<String> get chars => text.runes.map(String.fromCharCode).toList();
  bool get isSingleChar => text.runes.length == 1;
  bool get isSingleSyllable => syllables.length == 1;
}

class Category<T> {
  const Category({required this.id, required this.title, required this.icon, required this.color, required this.items});
  final String id;
  final LocalizedText title;
  final String icon;
  final String color;
  final List<T> items;
}

class Lesson {
  Lesson({required this.id, required this.title, required this.words, required this.sentences});
  final String id;
  final LocalizedText title;
  final List<Word> words;
  final List<Sentence> sentences;

  // Filled in by ContentService after parsing.
  late final CourseUnit unit;
  late final CourseLevel level;
  late final int order;
  late final int indexInUnit;
}

class CourseUnit {
  CourseUnit({required this.id, required this.title, required this.description, required this.icon, required this.color, required this.lessons});
  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final String icon;
  final String color;
  final List<Lesson> lessons;
  late final CourseLevel level;
  late final int order;
}

class CourseLevel {
  CourseLevel({required this.id, required this.title, required this.hsk, required this.color, required this.units});
  final String id;
  final LocalizedText title;
  final int hsk;
  final String color;
  final List<CourseUnit> units;
  late final int index;
  List<Lesson> get lessons => [for (final u in units) ...u.lessons];
}

class PictogramGroup {
  const PictogramGroup({required this.id, required this.title, required this.color});
  final String id;
  final LocalizedText title;
  final String color;
}

/// A "building block" character drawn as a picture.
class Pictogram {
  Pictogram({
    required this.char,
    required this.pinyinRaw,
    required this.meaning,
    required this.group,
    required this.illustration,
    required this.color,
    required this.story,
    required this.components,
    required this.compounds,
  });

  factory Pictogram.fromJson(Map<String, dynamic> j) => Pictogram(
    char: j['char'] as String,
    pinyinRaw: j['pinyin'] as String? ?? '',
    meaning: LocalizedText.fromJson(j['meaning']),
    group: j['group'] as String? ?? '',
    illustration: j['illustration'] as String? ?? '',
    color: j['color'] as String? ?? 'sky',
    story: LocalizedText.fromJson(j['story']),
    components: ((j['components'] as List?) ?? const []).map((e) => '$e').toList(),
    compounds: ((j['compounds'] as List?) ?? const []).map((c) => Word.fromJson({'id': 'c_${(c as Map)['text']}', ...Map<String, dynamic>.from(c)})).toList(),
  );

  final String char;
  final String pinyinRaw;
  final LocalizedText meaning;
  final String group;
  final String illustration;
  final String color;
  final LocalizedText story;
  final List<String> components;
  final List<Word> compounds;

  String get pinyin => pinyinRaw;

  Word asWord() => Word(id: 'pic_$char', text: char, pinyinRaw: pinyinRaw, meaning: meaning, art: ArtSpec.illustration(illustration));
}

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../languages/language_registry.dart';
import '../models/content_models.dart';

/// Where course content comes from. Assets today; a REST/CDN source can implement this
/// later (e.g. for the web version) without touching any UI code.
abstract class ContentSource {
  Future<Map<String, dynamic>?> load(String lang, String name);
}

class AssetContentSource implements ContentSource {
  const AssetContentSource();

  @override
  Future<Map<String, dynamic>?> load(String lang, String name) async {
    try {
      final raw = await rootBundle.loadString('assets/content/$lang/$name.json');
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}

/// Loads and indexes all content of the active target language.
class ContentService extends GetxService {
  ContentService(this._source);
  static ContentService get to => Get.find();

  final ContentSource _source;

  LanguageSpec spec = LanguageRegistry.chinese;
  List<CourseLevel> levels = const [];
  List<Lesson> lessons = const [];
  List<Category<Word>> vocabulary = const [];
  List<Category<Sentence>> phrases = const [];
  List<PictogramGroup> pictogramGroups = const [];
  List<Pictogram> pictograms = const [];

  final Map<String, Word> _wordById = {};
  final Map<String, Word> _wordByText = {};
  final Map<String, Sentence> _sentenceById = {};
  final Map<String, Pictogram> _pictogramByChar = {};
  final Map<String, Lesson> _lessonById = {};
  Set<String> _illustrations = {};
  Set<String> _strokeFiles = {};

  /// Bumped after every (re)load so views can react.
  final RxInt version = 0.obs;

  Future<ContentService> init(String lang) async {
    await _indexAssets();
    await load(lang);
    return this;
  }

  Future<void> _indexAssets() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets();
      _illustrations = {
        for (final a in assets)
          if (a.startsWith('assets/illustrations/') && a.endsWith('.svg')) a.substring('assets/illustrations/'.length, a.length - 4),
      };
      _strokeFiles = {
        for (final a in assets)
          if (a.startsWith('assets/strokes/') && a.endsWith('.json')) a.substring(a.lastIndexOf('/') + 1, a.length - 5),
      };
    } catch (_) {
      _illustrations = {};
      _strokeFiles = {};
    }
  }

  Future<void> load(String lang) async {
    spec = LanguageRegistry.target(lang);
    final results = await Future.wait([
      _source.load(lang, 'course'),
      _source.load(lang, 'vocabulary'),
      _source.load(lang, 'phrases'),
      _source.load(lang, 'characters'),
    ]);
    _wordById.clear();
    _wordByText.clear();
    _sentenceById.clear();
    _pictogramByChar.clear();
    _lessonById.clear();

    _parseCourse(results[0]);
    vocabulary = _parseCategories(results[1], (j, c) => Word.fromJson(j, categoryId: c));
    phrases = _parseCategories(results[2], (j, c) => Sentence.fromJson(j, categoryId: c));
    _parsePictograms(results[3]);

    for (final c in vocabulary) {
      for (final w in c.items) {
        _indexWord(w);
        if (w.example != null) _sentenceById[w.example!.id] = w.example!;
      }
    }
    for (final c in phrases) {
      for (final s in c.items) {
        _sentenceById[s.id] = s;
      }
    }
    for (final p in pictograms) {
      _indexWord(p.asWord());
      p.compounds.forEach(_indexWord);
    }
    version.value++;
  }

  void _indexWord(Word w) {
    _wordById.putIfAbsent(w.id, () => w);
    _wordByText.putIfAbsent(w.text, () => w);
  }

  void _parseCourse(Map<String, dynamic>? json) {
    final out = <CourseLevel>[];
    final all = <Lesson>[];
    var unitOrder = 0;
    for (final (li, lj) in ((json?['levels'] as List?) ?? const []).indexed) {
      final units = <CourseUnit>[];
      for (final uj in (lj['units'] as List)) {
        final lessonList = <Lesson>[
          for (final l in (uj['lessons'] as List))
            Lesson(
              id: l['id'] as String,
              title: LocalizedText.fromJson(l['title']),
              words: ((l['words'] as List?) ?? const []).map((w) => Word.fromJson(Map<String, dynamic>.from(w as Map))).toList(),
              sentences: ((l['sentences'] as List?) ?? const []).map((s) => Sentence.fromJson(Map<String, dynamic>.from(s as Map))).toList(),
            ),
        ];
        units.add(
          CourseUnit(
            id: uj['id'] as String,
            title: LocalizedText.fromJson(uj['title']),
            description: LocalizedText.fromJson(uj['description']),
            icon: uj['icon'] as String? ?? '',
            color: uj['color'] as String? ?? 'sky',
            lessons: lessonList,
          ),
        );
      }
      final level = CourseLevel(
        id: lj['id'] as String,
        title: LocalizedText.fromJson(lj['title']),
        hsk: (lj['hsk'] as num?)?.toInt() ?? 1,
        color: lj['color'] as String? ?? 'sky',
        units: units,
      )..index = li;
      for (final u in units) {
        u
          ..level = level
          ..order = unitOrder++;
        for (final (i, l) in u.lessons.indexed) {
          l
            ..unit = u
            ..level = level
            ..indexInUnit = i
            ..order = all.length;
          all.add(l);
          _lessonById[l.id] = l;
          for (final w in l.words) {
            _wordById[w.id] = w;
            _wordByText.putIfAbsent(w.text, () => w);
          }
          for (final s in l.sentences) {
            _sentenceById[s.id] = s;
          }
        }
      }
      out.add(level);
    }
    levels = out;
    lessons = all;
  }

  List<Category<T>> _parseCategories<T>(Map<String, dynamic>? json, T Function(Map<String, dynamic>, String) parse) => [
    for (final c in ((json?['categories'] as List?) ?? const []))
      Category<T>(
        id: c['id'] as String,
        title: LocalizedText.fromJson(c['title']),
        icon: c['icon'] as String? ?? '',
        color: c['color'] as String? ?? 'sky',
        items: [for (final i in (c['items'] as List)) parse(Map<String, dynamic>.from(i as Map), c['id'] as String)],
      ),
  ];

  void _parsePictograms(Map<String, dynamic>? json) {
    pictogramGroups = [
      for (final g in ((json?['groups'] as List?) ?? const []))
        PictogramGroup(id: g['id'] as String, title: LocalizedText.fromJson(g['title']), color: g['color'] as String? ?? 'sky'),
    ];
    pictograms = [for (final c in ((json?['characters'] as List?) ?? const [])) Pictogram.fromJson(Map<String, dynamic>.from(c as Map))];
    for (final p in pictograms) {
      _pictogramByChar[p.char] = p;
    }
  }

  // ---- lookups -------------------------------------------------------------
  Word? wordById(String id) => _wordById[id];
  Word? wordByText(String text) => _wordByText[text];
  Sentence? sentenceById(String id) => _sentenceById[id];
  Pictogram? pictogram(String char) => _pictogramByChar[char];
  Lesson? lessonById(String id) => _lessonById[id];
  Category<Word>? vocabCategory(String id) => vocabulary.where((c) => c.id == id).firstOrNull;
  Category<Sentence>? phraseCategory(String id) => phrases.where((c) => c.id == id).firstOrNull;
  PictogramGroup? pictogramGroup(String id) => pictogramGroups.where((g) => g.id == id).firstOrNull;

  bool hasIllustration(String? key) => key != null && _illustrations.contains(key);
  bool hasStrokes(String char) => char.isNotEmpty && _strokeFiles.contains(char.runes.first.toRadixString(16));

  /// Every distinct word known to the app (course first) — the distractor pool.
  List<Word> get allWords => _wordByText.values.toList();
  List<Sentence> get courseSentences => [for (final l in lessons) ...l.sentences];
}

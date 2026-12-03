import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speak_any_language/core/languages/language_registry.dart';
import 'package:speak_any_language/core/services/content_service.dart';
import 'package:speak_any_language/core/utils/pinyin.dart';

/// Loads the real bundled course through the app's own parser.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ContentService content;

  setUpAll(() async {
    LangContext.ui = 'en';
    content = await ContentService(const AssetContentSource()).init('zh');
  });

  test('course has levels, units and lessons with words', () {
    expect(content.levels, isNotEmpty);
    expect(content.lessons.length, greaterThan(30));
    for (final l in content.lessons) {
      expect(l.words, isNotEmpty, reason: l.id);
      expect(l.title.of('en'), isNotEmpty, reason: l.id);
      expect(l.title.of('ar'), isNotEmpty, reason: l.id);
    }
    // order is consistent
    for (final (i, l) in content.lessons.indexed) {
      expect(l.order, i);
    }
  });

  test('phrasebook and vocabulary are loaded', () {
    expect(content.phrases.length, greaterThanOrEqualTo(10));
    expect(content.vocabulary.length, greaterThanOrEqualTo(10));
    expect(content.pictograms.length, 50);
  });

  test('every word has one syllable per Han character', () {
    for (final w in content.allWords) {
      final han = w.chars.where(TextNorm.hasHan).length;
      expect(w.syllables.length, han, reason: '${w.text} ${w.pinyinRaw}');
    }
  });

  test('every Han character used has stroke data', () async {
    final chars = <String>{
      for (final w in content.allWords) ...w.chars.where(TextNorm.hasHan),
      for (final s in [...content.courseSentences, for (final c in content.phrases) ...c.items])
        for (final t in s.tokens) ...t.text.runes.map(String.fromCharCode).where(TextNorm.hasHan),
    };
    final missing = chars.where((c) => !content.hasStrokes(c)).toList();
    expect(missing, isEmpty, reason: 'run: node tool/fetch_strokes.mjs');
  });

  test('stroke files parse', () async {
    final raw = await rootBundle.loadString('assets/strokes/zh/${'水'.runes.first.toRadixString(16)}.json');
    expect(raw, contains('strokes'));
  });
}

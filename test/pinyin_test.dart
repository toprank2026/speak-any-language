import 'package:flutter_test/flutter_test.dart';
import 'package:speak_any_language/core/models/content_models.dart';
import 'package:speak_any_language/core/utils/pinyin.dart';

void main() {
  group('Pinyin', () {
    test('toneOf reads the tone mark, 5 for neutral', () {
      expect(Pinyin.toneOf('mā'), 1);
      expect(Pinyin.toneOf('má'), 2);
      expect(Pinyin.toneOf('mǎ'), 3);
      expect(Pinyin.toneOf('mà'), 4);
      expect(Pinyin.toneOf('ma'), 5);
      expect(Pinyin.toneOf('lǜ'), 4);
    });

    test('strip removes tone marks but keeps ü', () {
      expect(Pinyin.strip('Zhōngguó'), 'Zhongguo');
      expect(Pinyin.strip('nǚ'), 'nü');
    });

    test('withTone places the mark by the standard rules', () {
      expect(Pinyin.withTone('hao', 3), 'hǎo');
      expect(Pinyin.withTone('xie', 4), 'xiè');
      expect(Pinyin.withTone('gou', 3), 'gǒu');
      expect(Pinyin.withTone('gui', 4), 'guì');
      expect(Pinyin.withTone('liu', 2), 'liú');
      expect(Pinyin.withTone('lü', 4), 'lǜ');
      expect(Pinyin.withTone('ma', 5), 'ma');
    });

    test('join adds apostrophes before a, o, e', () {
      expect(Pinyin.join(['xiè', 'xie']), 'xièxie');
      expect(Pinyin.join(['nǚ', 'ér']), "nǚ'ér");
      expect(Pinyin.join(['Tiān', 'ān', 'mén']), "Tiān'ānmén");
    });

    test('ofTokens builds a readable, capitalised sentence', () {
      final tokens = [const Token('你', 'nǐ'), const Token('叫', 'jiào'), const Token('什么', 'shén me'), const Token('名字', 'míng zi'), const Token('？', '')];
      expect(Pinyin.ofTokens(tokens), 'Nǐ jiào shénme míngzi?');
    });

    test('searchKey ignores tones, spaces and case', () {
      expect(Pinyin.searchKey('Xiè xie'), 'xiexie');
      expect(Pinyin.searchKey("nǚ'ér"), 'nuer');
      expect(Pinyin.searchKey('lv4'), 'lu');
    });
  });

  group('TextNorm', () {
    test('normalises Arabic letter variants and diacritics', () {
      expect(TextNorm.of('أَهْلاً'), TextNorm.of('اهلا'));
      expect(TextNorm.of('مدرسة'), 'مدرسه');
    });

    test('detects Han characters', () {
      expect(TextNorm.hasHan('水'), isTrue);
      expect(TextNorm.hasHan('shui'), isFalse);
    });
  });
}

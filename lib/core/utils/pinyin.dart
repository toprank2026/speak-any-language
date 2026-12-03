import '../models/content_models.dart';

/// Pinyin helpers: tones, tone-mark placement, joining syllables, sentence pinyin.
abstract final class Pinyin {
  static const _marked = {
    'ā': ('a', 1),
    'á': ('a', 2),
    'ǎ': ('a', 3),
    'à': ('a', 4),
    'ē': ('e', 1),
    'é': ('e', 2),
    'ě': ('e', 3),
    'è': ('e', 4),
    'ī': ('i', 1),
    'í': ('i', 2),
    'ǐ': ('i', 3),
    'ì': ('i', 4),
    'ō': ('o', 1),
    'ó': ('o', 2),
    'ǒ': ('o', 3),
    'ò': ('o', 4),
    'ū': ('u', 1),
    'ú': ('u', 2),
    'ǔ': ('u', 3),
    'ù': ('u', 4),
    'ǖ': ('ü', 1),
    'ǘ': ('ü', 2),
    'ǚ': ('ü', 3),
    'ǜ': ('ü', 4),
    'Ā': ('A', 1),
    'Á': ('A', 2),
    'Ǎ': ('A', 3),
    'À': ('A', 4),
    'Ē': ('E', 1),
    'É': ('E', 2),
    'Ě': ('E', 3),
    'È': ('E', 4),
    'Ī': ('I', 1),
    'Í': ('I', 2),
    'Ǐ': ('I', 3),
    'Ì': ('I', 4),
    'Ō': ('O', 1),
    'Ó': ('O', 2),
    'Ǒ': ('O', 3),
    'Ò': ('O', 4),
    'Ū': ('U', 1),
    'Ú': ('U', 2),
    'Ǔ': ('U', 3),
    'Ù': ('U', 4),
  };

  static const _toMark = {
    'a': ['ā', 'á', 'ǎ', 'à'],
    'e': ['ē', 'é', 'ě', 'è'],
    'i': ['ī', 'í', 'ǐ', 'ì'],
    'o': ['ō', 'ó', 'ǒ', 'ò'],
    'u': ['ū', 'ú', 'ǔ', 'ù'],
    'ü': ['ǖ', 'ǘ', 'ǚ', 'ǜ'],
  };

  /// Tone 1–4, or 5 for neutral.
  static int toneOf(String syllable) {
    for (final ch in syllable.split('')) {
      final m = _marked[ch];
      if (m != null) return m.$2;
    }
    return 5;
  }

  /// Removes tone marks (keeps ü).
  static String strip(String s) {
    final b = StringBuffer();
    for (final ch in s.split('')) {
      b.write(_marked[ch]?.$1 ?? ch);
    }
    return b.toString();
  }

  /// Places a tone mark on a toneless syllable following the standard rules.
  static String withTone(String base, int tone) {
    final s = strip(base).toLowerCase();
    if (tone < 1 || tone > 4) return s;
    int idx;
    if (s.contains('a')) {
      idx = s.indexOf('a');
    } else if (s.contains('e')) {
      idx = s.indexOf('e');
    } else if (s.contains('ou')) {
      idx = s.indexOf('o');
    } else {
      idx = -1;
      for (var i = s.length - 1; i >= 0; i--) {
        if ('iouü'.contains(s[i])) {
          idx = i;
          break;
        }
      }
      if (idx < 0) return s;
    }
    return s.substring(0, idx) + _toMark[s[idx]]![tone - 1] + s.substring(idx + 1);
  }

  /// `["nǚ","ér"]` → `nǚ'ér`, `["xiè","xie"]` → `xièxie`.
  static String join(List<String> syllables) {
    final b = StringBuffer();
    for (var i = 0; i < syllables.length; i++) {
      final s = syllables[i];
      if (s.isEmpty) continue;
      if (b.isNotEmpty && 'aoe'.contains(strip(s[0]).toLowerCase())) b.write("'");
      b.write(s);
    }
    return b.toString();
  }

  static const _punct = {'。': '.', '，': ',', '！': '!', '？': '?', '：': ':', '；': ';', '、': ',', '“': '"', '”': '"', '…': '…', '（': '(', '）': ')'};

  /// Readable sentence pinyin from tokens: `Nǐ jiào shénme míngzi?`
  static String ofTokens(List<Token> tokens) {
    final parts = <String>[];
    for (final t in tokens) {
      if (t.syllables.isNotEmpty) {
        parts.add(join(t.syllables));
      } else if (t.isPunctuation) {
        final p = t.text.split('').map((c) => _punct[c] ?? c).join();
        if (parts.isEmpty) {
          parts.add(p);
        } else {
          parts[parts.length - 1] = parts.last + p;
        }
      } else {
        parts.add(t.text);
      }
    }
    final s = parts.join(' ').trim();
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  static bool isPunctuation(String s) => s.isNotEmpty && s.split('').every((c) => _punct.containsKey(c) || '.,!?:;"()…-—·'.contains(c));

  /// Lowercase, toneless, no spaces/apostrophes/digits — for search.
  static String searchKey(String s) => strip(s.toLowerCase()).replaceAll('ü', 'u').replaceAll('v', 'u').replaceAll(RegExp(r"[\s'’\-0-9]"), '');
}

/// Normalisation for meaning search in any UI language.
abstract final class TextNorm {
  static final _tashkeel = RegExp('[ً-ْٰـ]');

  static String of(String s) => s.toLowerCase().replaceAll(_tashkeel, '').replaceAll(RegExp('[أإآ]'), 'ا').replaceAll('ة', 'ه').replaceAll('ى', 'ي').trim();

  static final han = RegExp(r'\p{Script=Han}', unicode: true);
  static bool hasHan(String s) => han.hasMatch(s);
  static bool isLatin(String s) => RegExp(r"^[a-zA-Zāáǎàēéěèīíǐìōóǒòūúǔùǖǘǚǜü\s'0-9]+$").hasMatch(s);
}

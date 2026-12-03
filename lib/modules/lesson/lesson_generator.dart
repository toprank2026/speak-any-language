import 'dart:math';

import '../../app/routes/route_args.dart';
import '../../core/models/content_models.dart';
import '../../core/utils/pinyin.dart';
import 'exercises.dart';

/// Builds exercise sequences for lessons and practice drills.
///
/// Pure Dart: content lookups are injected, so it is deterministic under a seeded [Random]
/// and easy to unit-test.
class LessonGenerator {
  LessonGenerator({
    required List<Word> pool,
    required List<Sentence> sentencePool,
    required this.hasPicture,
    required this.canWrite,
    this.audio = true,
    this.tones = true,
    this.characters = true,
    Random? random,
  }) : _pool = pool,
       _sentences = sentencePool,
       _r = random ?? Random();

  final List<Word> _pool;
  final List<Sentence> _sentences;
  final bool Function(Word) hasPicture;
  final bool Function(String char) canWrite;
  final bool audio;
  final bool tones;
  final bool characters;
  final Random _r;

  // ---- lessons ---------------------------------------------------------------

  /// A full lesson: every new word is introduced and then checked in different ways,
  /// followed by tones, matching, listening, writing and the lesson's sentences.
  /// In [reviewMode] (lesson already completed) introductions are skipped.
  List<Exercise> forLesson(Lesson lesson, {bool reviewMode = false}) {
    final words = _unique(lesson.words);
    final near = _unique([...words, for (final l in lesson.unit.lessons) ...l.words, for (final l in lesson.level.lessons) ...l.words]);
    final out = <Exercise>[];

    for (var i = 0; i < words.length; i++) {
      final w = words[i];
      if (!reviewMode) out.add(IntroExercise(w));
      out.add(_recognise(w, near));
      if (i.isOdd) out.add(_recall(words[i - 1], near, preferListening: i % 4 == 3));
    }
    if (words.length.isOdd && words.length > 1) out.add(_recall(words.last, near));

    if (tones) {
      final t = _toneFrom(words);
      if (t != null) out.add(t);
    }
    if (words.length >= 2) out.add(_match(words, near));
    if (audio && words.isNotEmpty) {
      // Listen to a word that has not been a listening answer yet.
      final heard = {
        for (final e in out)
          if (e is WordChoiceExercise && e.kind == ChoiceKind.listening) e.word.text,
      };
      final fresh = words.where((w) => !heard.contains(w.text)).toList();
      out.add(_choice(ChoiceKind.listening, _pick(fresh.isEmpty ? words : fresh), near));
    }
    if (characters) {
      final wr = _writing(words);
      if (wr != null) out.add(wr);
    }

    for (final s in lesson.sentences) {
      out.add(s.words.length >= 2 ? _build(s, near) : _sentenceChoice(s, audioOnly: false));
    }
    if (lesson.sentences.isNotEmpty) {
      out.add(_sentenceChoice(_pick(lesson.sentences), audioOnly: audio));
    }
    return out;
  }

  // ---- practice --------------------------------------------------------------

  /// A short drill (about 10 steps) over [words]. Words not in [known] get introduced first
  /// when drilling a category/favorites list.
  List<Exercise> practice(List<Word> words, DrillKind kind, {Set<String> known = const {}}) {
    final ws = _unique(words)..shuffle(_r);
    if (ws.isEmpty) return const [];
    final out = <Exercise>[];
    switch (kind) {
      case DrillKind.tones:
        for (final w in ws) {
          final t = _toneFor(w);
          if (t != null) out.add(t);
          if (out.length >= 10) break;
        }
      case DrillKind.listening:
        if (audio) {
          for (final w in ws.take(8)) {
            out.add(_choice(ChoiceKind.listening, w, ws));
          }
          final texts = ws.map((w) => w.text).toSet();
          final related = _sentences.where((s) => s.words.any((t) => texts.contains(t.text))).toList()..shuffle(_r);
          for (final s in related.take(2)) {
            out.add(_sentenceChoice(s, audioOnly: true));
          }
        }
      case DrillKind.words:
        for (final (i, w) in ws.take(8).indexed) {
          if (!known.contains(w.text)) out.add(IntroExercise(w));
          out.add(i.isEven ? _recognise(w, ws) : _recall(w, ws));
        }
        if (ws.length >= 3) out.add(_match(ws.take(5).toList(), ws));
      case DrillKind.mixed:
        for (final (i, w) in ws.take(8).indexed) {
          final t = tones && i % 4 == 3 ? _toneFor(w) : null;
          out.add(
            t ??
                switch (i % 3) {
                  0 => _recognise(w, ws),
                  1 => _recall(w, ws, preferListening: audio),
                  _ => _choice(ChoiceKind.hanzi, w, ws),
                },
          );
        }
        if (ws.length >= 3) out.add(_match(ws.take(5).toList(), ws));
        if (characters) {
          final wr = _writing(ws);
          if (wr != null) out.add(wr);
        }
    }
    if (out.isEmpty && kind != DrillKind.mixed) return practice(words, DrillKind.mixed, known: known);
    return out;
  }

  // ---- builders --------------------------------------------------------------

  Exercise _recognise(Word w, List<Word> near) {
    if (hasPicture(w)) {
      final ex = _choice(ChoiceKind.picture, w, near);
      if (ex.options.length >= 3) return ex;
    }
    return _choice(ChoiceKind.meaning, w, near);
  }

  Exercise _recall(Word w, List<Word> near, {bool preferListening = false}) =>
      _choice(preferListening && audio ? ChoiceKind.listening : ChoiceKind.hanzi, w, near);

  WordChoiceExercise _choice(ChoiceKind kind, Word w, List<Word> near, {int count = 4}) {
    final options = [w, ..._distractors(w, near, kind, count - 1)]..shuffle(_r);
    return WordChoiceExercise(kind, w, options);
  }

  List<Word> _distractors(Word target, List<Word> near, ChoiceKind kind, int n) {
    final targetSound = Pinyin.searchKey(target.pinyinRaw);
    bool ok(Word o) {
      if (o.text == target.text || _sameMeaning(o, target)) return false;
      if (kind == ChoiceKind.listening && Pinyin.searchKey(o.pinyinRaw) == targetSound) return false;
      if (kind == ChoiceKind.picture && (!hasPicture(o) || _sameArt(o, target))) return false;
      return true;
    }

    final picked = <Word>[];
    final seen = <String>{target.text};
    final len = target.chars.length;
    void take(Iterable<Word> source) {
      final list = source.toList()..shuffle(_r);
      for (final o in list) {
        if (picked.length >= n) return;
        if (seen.contains(o.text) || !ok(o)) continue;
        if (picked.any((p) => _sameMeaning(p, o))) continue;
        seen.add(o.text);
        picked.add(o);
      }
    }

    take(near.where((o) => o.chars.length == len));
    take(near);
    take(_pool.where((o) => o.chars.length == len));
    take(_pool);
    return picked;
  }

  static String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();

  bool _sameMeaning(Word a, Word b) {
    if (_norm(a.meaning.meaning) == _norm(b.meaning.meaning)) return true;
    return _norm(a.meaning.of('en')) == _norm(b.meaning.of('en'));
  }

  bool _sameArt(Word a, Word b) =>
      a.art.type == b.art.type &&
      a.art.key == b.art.key &&
      a.art.color == b.art.color &&
      a.art.value == b.art.value &&
      a.art.hour == b.art.hour &&
      a.art.minute == b.art.minute;

  MatchExercise _match(List<Word> words, List<Word> near) {
    final picked = <Word>[];
    for (final w in [...words, ...near]) {
      if (picked.length >= 5) break;
      if (picked.any((p) => p.text == w.text || _sameMeaning(p, w))) continue;
      picked.add(w);
    }
    if (picked.length < 3) {
      for (final w in [..._pool]..shuffle(_r)) {
        if (picked.length >= 4) break;
        if (picked.any((p) => p.text == w.text || _sameMeaning(p, w))) continue;
        picked.add(w);
      }
    }
    picked.shuffle(_r);
    final right = [...picked];
    for (var tries = 0; tries < 5 && _sameOrder(right, picked); tries++) {
      right.shuffle(_r);
    }
    return MatchExercise(picked, right);
  }

  bool _sameOrder(List a, List b) {
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i])) return false;
    }
    return a.length > 1;
  }

  /// Syllables whose written tone is what one hears: tones 1–4, Han characters only, and
  /// not a 3rd tone before another 3rd tone (pronounced as a 2nd tone).
  List<int> _toneCandidates(Word w) {
    final syl = w.syllables;
    final chars = w.chars;
    if (syl.isEmpty || syl.length != chars.length) return const [];
    return [
      for (var i = 0; i < syl.length; i++)
        if (TextNorm.hasHan(chars[i]) &&
            Pinyin.toneOf(syl[i]) <= 4 &&
            !(Pinyin.toneOf(syl[i]) == 3 && i + 1 < syl.length && Pinyin.toneOf(syl[i + 1]) == 3) &&
            Pinyin.strip(syl[i]).toLowerCase() != 'r')
          i,
    ];
  }

  ToneExercise? _toneFor(Word w) {
    final c = _toneCandidates(w);
    return c.isEmpty ? null : ToneExercise(w, c[_r.nextInt(c.length)]);
  }

  ToneExercise? _toneFrom(List<Word> words) {
    final single = words.where((w) => w.isSingleSyllable && _toneCandidates(w).isNotEmpty).toList();
    if (single.isNotEmpty) return _toneFor(_pick(single));
    final any = words.where((w) => _toneCandidates(w).isNotEmpty).toList();
    return any.isEmpty ? null : _toneFor(_pick(any));
  }

  WritingExercise? _writing(List<Word> words) {
    final singles = words.where((w) => w.isSingleChar && TextNorm.hasHan(w.text) && canWrite(w.text)).toList();
    if (singles.isNotEmpty) {
      final w = _pick(singles);
      return WritingExercise(w.text, word: w);
    }
    final chars = <(String, Word)>[
      for (final w in words)
        for (final c in w.chars)
          if (TextNorm.hasHan(c) && canWrite(c)) (c, w),
    ];
    if (chars.isEmpty) return null;
    final (c, w) = chars[_r.nextInt(chars.length)];
    return WritingExercise(c, word: w);
  }

  BuildSentenceExercise _build(Sentence s, List<Word> near) {
    final answer = s.words;
    final inSentence = answer.map((t) => t.text).toSet();
    final extra = <Token>[];
    for (final w in [...near]..shuffle(_r)) {
      if (extra.length >= 2) break;
      if (inSentence.contains(w.text) || extra.any((t) => t.text == w.text)) continue;
      if (w.text.runes.length > 3) continue;
      extra.add(Token(w.text, w.pinyinRaw));
    }
    final tiles = [...answer, ...extra]..shuffle(_r);
    for (var tries = 0; tries < 5 && _tilesInOrder(tiles, answer); tries++) {
      tiles.shuffle(_r);
    }
    return BuildSentenceExercise(s, tiles);
  }

  bool _tilesInOrder(List<Token> tiles, List<Token> answer) {
    if (answer.length < 2) return false;
    for (var i = 0; i < answer.length; i++) {
      if (tiles[i].text != answer[i].text) return false;
    }
    return true;
  }

  SentenceChoiceExercise _sentenceChoice(Sentence s, {required bool audioOnly}) {
    final others = <Sentence>[];
    final norm = _norm(s.meaning.meaning);
    for (final o in [..._sentences]..shuffle(_r)) {
      if (others.length >= 2) break;
      if (o.text == s.text || _norm(o.meaning.meaning) == norm) continue;
      if (others.any((x) => x.text == o.text)) continue;
      others.add(o);
    }
    final options = [s, ...others]..shuffle(_r);
    return SentenceChoiceExercise(s, options, audioOnly: audioOnly);
  }

  // ---- helpers ---------------------------------------------------------------

  T _pick<T>(List<T> list) => list[_r.nextInt(list.length)];

  static List<Word> _unique(Iterable<Word> words) {
    final seen = <String>{};
    return [
      for (final w in words)
        if (seen.add(w.text)) w,
    ];
  }
}

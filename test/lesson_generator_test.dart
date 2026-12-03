import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:speak_any_language/app/routes/route_args.dart';
import 'package:speak_any_language/core/languages/language_registry.dart';
import 'package:speak_any_language/core/models/content_models.dart';
import 'package:speak_any_language/core/utils/pinyin.dart';
import 'package:speak_any_language/modules/lesson/exercises.dart';
import 'package:speak_any_language/modules/lesson/lesson_generator.dart';

Word _w(String text, String pinyin, String en, {ArtSpec art = ArtSpec.glyph}) =>
    Word(id: 'w_$text', text: text, pinyinRaw: pinyin, meaning: LocalizedText({'en': en, 'ar': en}), art: art);

void main() {
  LangContext.ui = 'en';
  LangContext.target = 'zh';

  final words = [
    _w('水', 'shuǐ', 'water', art: const ArtSpec.illustration('water')),
    _w('火', 'huǒ', 'fire', art: const ArtSpec.illustration('fire')),
    _w('山', 'shān', 'mountain', art: const ArtSpec.illustration('pic_mountain')),
    _w('你好', 'nǐ hǎo', 'hello'),
  ];
  final pool = [
    ...words,
    _w('人', 'rén', 'person', art: const ArtSpec.illustration('person')),
    _w('口', 'kǒu', 'mouth', art: const ArtSpec.illustration('mouth')),
    _w('他', 'tā', 'he'),
    _w('她', 'tā', 'she'),
    _w('谢谢', 'xiè xie', 'thank you'),
    _w('老师', 'lǎo shī', 'teacher'),
    _w('两', 'liǎng', 'two'),
    _w('二', 'èr', 'two'),
  ];
  final sentence = Sentence(
    id: 's1',
    tokens: const [Token('我', 'wǒ'), Token('是', 'shì'), Token('学生', 'xué sheng'), Token('。', '')],
    meaning: const LocalizedText({'en': 'I am a student.'}),
  );
  final other = [
    Sentence(id: 's2', tokens: const [Token('你好', 'nǐ hǎo'), Token('！', '')], meaning: const LocalizedText({'en': 'Hello!'})),
    Sentence(id: 's3', tokens: const [Token('谢谢', 'xiè xie'), Token('。', '')], meaning: const LocalizedText({'en': 'Thanks.'})),
  ];

  Lesson buildLesson() {
    final lesson = Lesson(id: 'l1', title: const LocalizedText({'en': 'Test'}), words: words, sentences: [sentence]);
    final unit = CourseUnit(id: 'u1', title: const LocalizedText({}), description: const LocalizedText({}), icon: '', color: 'sky', lessons: [lesson]);
    final level = CourseLevel(id: 'lv1', title: const LocalizedText({}), hsk: 1, color: 'sky', units: [unit])..index = 0;
    unit
      ..level = level
      ..order = 0;
    lesson
      ..unit = unit
      ..level = level
      ..order = 0
      ..indexInUnit = 0;
    return lesson;
  }

  LessonGenerator gen(int seed, {bool audio = true}) => LessonGenerator(
    pool: pool,
    sentencePool: [sentence, ...other],
    hasPicture: (w) => w.art.type != ArtType.glyph,
    canWrite: (c) => c != '你',
    audio: audio,
    random: Random(seed),
  );

  for (final seed in [1, 2, 3, 42, 99]) {
    test('lesson exercises are well-formed (seed $seed)', () {
      final exercises = gen(seed).forLesson(buildLesson());
      expect(exercises, isNotEmpty);
      // every word is introduced
      final intros = exercises.whereType<IntroExercise>().map((e) => e.word.text).toSet();
      expect(intros, words.map((w) => w.text).toSet());

      for (final e in exercises) {
        switch (e) {
          case WordChoiceExercise(:final word, :final options, :final kind):
            expect(options.where((o) => o.text == word.text).length, 1, reason: 'answer exactly once');
            expect(options.map((o) => o.text).toSet().length, options.length, reason: 'unique options');
            expect(options.length, greaterThanOrEqualTo(3));
            final meanings = options.map((o) => o.meaning.of('en')).toSet();
            expect(meanings.length, options.length, reason: 'no two options mean the same');
            if (kind == ChoiceKind.listening) {
              final sounds = options.map((o) => Pinyin.searchKey(o.pinyinRaw)).toSet();
              expect(sounds.length, options.length, reason: 'listening options must sound different');
            }
            if (kind == ChoiceKind.picture) {
              expect(options.every((o) => o.art.type != ArtType.glyph), isTrue);
            }
          case ToneExercise(:final tone, :final options):
            expect(tone, inInclusiveRange(1, 4));
            expect(options.length, 4);
          case MatchExercise(:final words, :final right):
            expect(words.length, greaterThanOrEqualTo(3));
            expect(right.toSet(), words.toSet());
          case BuildSentenceExercise(:final tiles, :final answer):
            for (final a in answer) {
              expect(tiles.map((t) => t.text), contains(a));
            }
            expect(tiles.length, greaterThan(answer.length));
          case SentenceChoiceExercise(:final sentence, :final options):
            expect(options.where((o) => identical(o, sentence)).length, 1);
          case WritingExercise(:final char):
            expect(char, isNot('你'));
          case IntroExercise():
            break;
        }
      }
    });
  }

  test('a lesson never asks to hear the same word twice', () {
    for (final seed in [1, 2, 3, 4, 5, 6, 7, 8]) {
      final heard = gen(
        seed,
      ).forLesson(buildLesson()).whereType<WordChoiceExercise>().where((e) => e.kind == ChoiceKind.listening).map((e) => e.word.text).toList();
      expect(heard.toSet().length, heard.length, reason: 'seed $seed: $heard');
    }
  });

  test('review mode skips introductions', () {
    final exercises = gen(7).forLesson(buildLesson(), reviewMode: true);
    expect(exercises.whereType<IntroExercise>(), isEmpty);
  });

  test('without audio there are no listening steps', () {
    final exercises = gen(7, audio: false).forLesson(buildLesson());
    expect(exercises.whereType<WordChoiceExercise>().where((e) => e.kind == ChoiceKind.listening), isEmpty);
    expect(exercises.whereType<SentenceChoiceExercise>().where((e) => e.audioOnly), isEmpty);
  });

  test('tone drills avoid 3rd-tone sandhi syllables', () {
    final drill = gen(5).practice([_w('你好', 'nǐ hǎo', 'hello'), _w('水', 'shuǐ', 'water')], DrillKind.tones);
    for (final e in drill.whereType<ToneExercise>()) {
      expect(!(e.word.text == '你好' && e.syllable == 0), isTrue, reason: 'nǐ in nǐ hǎo is pronounced ní');
    }
  });

  test('retry reshuffles but keeps the answer', () {
    final e = gen(3).forLesson(buildLesson()).whereType<WordChoiceExercise>().first;
    final r = e.retry(Random(8)) as WordChoiceExercise;
    expect(r.word, e.word);
    expect(r.options.toSet(), e.options.toSet());
  });
}

import 'dart:math';

import '../../core/models/content_models.dart';
import '../../core/utils/pinyin.dart';

/// How a word-choice question is asked.
enum ChoiceKind {
  /// Characters (+ audio) → pick the picture.
  picture,

  /// Characters (+ audio) → pick the meaning.
  meaning,

  /// Meaning (+ picture) → pick the characters.
  hanzi,

  /// Audio only → pick the characters.
  listening,
}

/// One step of a lesson.
sealed class Exercise {
  const Exercise();

  /// Graded exercises count towards accuracy (and stars).
  bool get graded => true;

  /// A fresh copy (options reshuffled) to re-ask after a wrong answer.
  Exercise retry(Random r) => this;
}

/// Presents a new word: picture, strokes, pinyin, meaning and audio.
final class IntroExercise extends Exercise {
  const IntroExercise(this.word);
  final Word word;

  @override
  bool get graded => false;
}

final class WordChoiceExercise extends Exercise {
  const WordChoiceExercise(this.kind, this.word, this.options);
  final ChoiceKind kind;
  final Word word;
  final List<Word> options;

  int get answer => options.indexOf(word);

  @override
  Exercise retry(Random r) => WordChoiceExercise(kind, word, [...options]..shuffle(r));
}

/// Tap the characters on the left and their meanings on the right.
final class MatchExercise extends Exercise {
  const MatchExercise(this.words, this.right);
  final List<Word> words;

  /// [words] in a different order (meaning column).
  final List<Word> right;
}

/// Pick the tone of one syllable.
final class ToneExercise extends Exercise {
  const ToneExercise(this.word, this.syllable);
  final Word word;
  final int syllable;

  String get marked => word.syllables[syllable];
  int get tone => Pinyin.toneOf(marked);
  String get base => Pinyin.strip(marked).toLowerCase();

  /// Tone-marked options for tones 1–4 (answer index = tone − 1).
  List<String> get options => [for (var t = 1; t <= 4; t++) Pinyin.withTone(base, t)];
}

/// Arrange word tiles into the Chinese sentence.
final class BuildSentenceExercise extends Exercise {
  const BuildSentenceExercise(this.sentence, this.tiles);
  final Sentence sentence;

  /// The sentence's words plus a few distractors, shuffled.
  final List<Token> tiles;

  List<String> get answer => sentence.words.map((t) => t.text).toList();

  @override
  Exercise retry(Random r) => BuildSentenceExercise(sentence, [...tiles]..shuffle(r));
}

/// Read (or hear) a sentence and pick its meaning.
final class SentenceChoiceExercise extends Exercise {
  const SentenceChoiceExercise(this.sentence, this.options, {this.audioOnly = false});
  final Sentence sentence;
  final List<Sentence> options;
  final bool audioOnly;

  int get answer => options.indexOf(sentence);

  @override
  Exercise retry(Random r) => SentenceChoiceExercise(sentence, [...options]..shuffle(r), audioOnly: audioOnly);
}

/// Trace a character stroke by stroke.
final class WritingExercise extends Exercise {
  const WritingExercise(this.char, {this.word});
  final String char;
  final Word? word;

  @override
  bool get graded => false;
}

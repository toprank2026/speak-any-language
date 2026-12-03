import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/hanzi/stroke_data.dart';
import '../../core/models/content_models.dart';
import '../../core/services/content_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/services/stroke_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/widgets/art_view.dart';
import '../../core/widgets/audio_buttons.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/hanzi_view.dart';
import '../../core/widgets/ruby_text.dart';
import '../../core/widgets/writing_board.dart';
import 'exercises.dart';
import 'lesson_controller.dart';

/// Dispatches an exercise to its view.
class ExerciseBody extends StatelessWidget {
  const ExerciseBody({super.key, required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) => switch (exercise) {
    IntroExercise e => _IntroBody(e),
    WordChoiceExercise e => _WordChoiceBody(e),
    MatchExercise e => _MatchBody(e),
    ToneExercise e => _ToneBody(e),
    BuildSentenceExercise e => _BuildBody(e),
    SentenceChoiceExercise e => _SentenceChoiceBody(e),
    WritingExercise e => _WritingBody(e),
  };
}

LessonController get _c => Get.find<LessonController>();

// ---- shared pieces ---------------------------------------------------------

class _Prompt extends StatelessWidget {
  const _Prompt(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(text, style: Theme.of(context).textTheme.headlineSmall),
    ),
  );
}

/// Colors of an answer option in each state.
(Color, Color, Color, double) _optionColors({required bool answered, required bool isSelected, required bool isAnswer}) {
  if (answered) {
    if (isAnswer) return (AppColors.grassLight, AppColors.grass, AppColors.grassDark, 1);
    if (isSelected) return (AppColors.coralLight, AppColors.coral, AppColors.coralDark, 1);
    return (Colors.white, AppColors.line, AppColors.line, 0.55);
  }
  if (isSelected) return (AppColors.skyLight, AppColors.sky, AppColors.skyDark, 1);
  return (Colors.white, AppColors.line, AppColors.line, 1);
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.index, required this.answerIndex, required this.child, this.padding = const EdgeInsets.all(12)});
  final int index;
  final int answerIndex;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final answered = _c.answer.value != AnswerState.idle;
      final isSelected = _c.selected.value == index;
      final (bg, border, edge, opacity) = _optionColors(answered: answered, isSelected: isSelected, isAnswer: index == answerIndex);
      return AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: opacity,
        child: PressableTile(onTap: answered ? null : () => _c.select(index), color: bg, borderColor: border, edgeColor: edge, padding: padding, child: child),
      );
    });
  }
}

/// Big characters with pinyin above (honours the "show pinyin" setting).
class _HanziPrompt extends StatelessWidget {
  const _HanziPrompt({required this.word});
  final Word word;
  static const size = 56.0;

  @override
  Widget build(BuildContext context) {
    final showPinyin = SettingsService.to.showPinyin.value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showPinyin) PinyinText(word.syllables, size: size * 0.36),
        Text(
          word.text,
          style: AppText.hanzi(size, weight: FontWeight.w600),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ---- intro -----------------------------------------------------------------

class _IntroBody extends StatelessWidget {
  const _IntroBody(this.e);
  final IntroExercise e;

  @override
  Widget build(BuildContext context) {
    final w = e.word;
    final t = Theme.of(context).textTheme;
    final pictogram = w.isSingleChar ? ContentService.to.pictogram(w.text) : null;
    final charSize = w.chars.length <= 2 ? 70.0 : (w.chars.length == 3 ? 58.0 : 46.0);
    return LayoutBuilder(
      builder: (context, box) {
        final art = min(box.maxWidth * 0.55, box.maxHeight * 0.36).clamp(120.0, 230.0);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Column(
            children: [
              TagChip('new_word'.tr, color: AppColors.sunLight, textColor: AppColors.earthDark, icon: Icons.auto_awesome_rounded),
              const SizedBox(height: 14),
              if (pictogram != null)
                PictogramStage(char: pictogram.char, illustration: pictogram.illustration, size: art, colorToken: pictogram.color, animate: true)
              else ...[
                ArtView(art: w.art, text: w.text, size: art * 0.85),
                const SizedBox(height: 12),
                HanziWordView(text: w.text, charSize: charSize, animate: true),
              ],
              const SizedBox(height: 10),
              PinyinText(w.syllables, size: 26),
              const SizedBox(height: 2),
              Text(w.meaning.meaning, style: t.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SpeakButton(text: w.text, size: 58),
                  const SizedBox(width: 16),
                  SpeakButton(text: w.text, size: 46, slow: true, color: AppColors.teal, edge: AppColors.tealDark),
                ],
              ),
              if (w.example != null) ...[
                const SizedBox(height: 18),
                SoftCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      RubyText(tokens: w.example!.tokens, hanziSize: 20),
                      const SizedBox(height: 4),
                      Text(w.example!.meaning.meaning, style: t.bodyMedium, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ---- word choice -------------------------------------------------------------

class _WordChoiceBody extends StatelessWidget {
  const _WordChoiceBody(this.e);
  final WordChoiceExercise e;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final prompt = switch (e.kind) {
      ChoiceKind.picture => 'q_pick_picture'.tr,
      ChoiceKind.meaning => 'q_pick_meaning'.tr,
      ChoiceKind.hanzi => 'q_pick_hanzi'.tr,
      ChoiceKind.listening => 'q_listen'.tr,
    };
    final header = switch (e.kind) {
      ChoiceKind.picture || ChoiceKind.meaning => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: _HanziPrompt(word: e.word)),
          const SizedBox(width: 14),
          SpeakButton(text: e.word.text, size: 50),
        ],
      ),
      ChoiceKind.hanzi => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (e.word.art.type != ArtType.glyph && _hasArt(e.word)) ...[ArtView(art: e.word.art, text: e.word.text, size: 104), const SizedBox(height: 10)],
          Text('quoted'.trParams({'text': e.word.meaning.meaning}), style: t.headlineSmall, textAlign: TextAlign.center),
        ],
      ),
      ChoiceKind.listening => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SpeakButton(text: e.word.text, size: 92),
          const SizedBox(width: 18),
          SpeakButton(text: e.word.text, size: 56, slow: true, color: AppColors.teal, edge: AppColors.tealDark),
        ],
      ),
    };

    final options = switch (e.kind) {
      ChoiceKind.picture => _grid([
        for (final (i, o) in e.options.indexed)
          _OptionTile(
            index: i,
            answerIndex: e.answer,
            padding: const EdgeInsets.all(8),
            child: LayoutBuilder(
              builder: (_, box) => Center(
                child: ArtView(art: o.art, text: o.text, size: min(box.maxWidth, box.maxHeight), background: false),
              ),
            ),
          ),
      ], aspect: 1),
      ChoiceKind.meaning => Column(
        children: [
          for (final (i, o) in e.options.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionTile(
                index: i,
                answerIndex: e.answer,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(o.meaning.meaning, style: t.titleMedium),
                ),
              ),
            ),
        ],
      ),
      ChoiceKind.hanzi || ChoiceKind.listening => _grid([
        for (final (i, o) in e.options.indexed)
          _OptionTile(
            index: i,
            answerIndex: e.answer,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (SettingsService.to.showPinyin.value) PinyinText(o.syllables, size: 14),
                  FittedBox(
                    child: Text(
                      o.text,
                      style: AppText.hanzi(34, weight: FontWeight.w600),
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ], aspect: 1.35),
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          _Prompt(prompt),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), child: header),
          const SizedBox(height: 18),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: options),
        ],
      ),
    );
  }

  static bool _hasArt(Word w) => w.art.type != ArtType.illustration || ContentService.to.hasIllustration(w.art.key);

  Widget _grid(List<Widget> children, {required double aspect}) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: aspect,
    children: children,
  );
}

// ---- match -------------------------------------------------------------------

class _MatchBody extends StatefulWidget {
  const _MatchBody(this.e);
  final MatchExercise e;

  @override
  State<_MatchBody> createState() => _MatchBodyState();
}

class _MatchBodyState extends State<_MatchBody> {
  int? _left;
  int? _right;
  int? _wrongLeft;
  int? _wrongRight;
  final _doneLeft = <int>{};
  final _doneRight = <int>{};
  int _mistakes = 0;

  MatchExercise get e => widget.e;

  void _tapLeft(int i) {
    if (_doneLeft.contains(i)) return;
    TtsService.to.speak(e.words[i].text);
    setState(() => _left = i);
    _try();
  }

  void _tapRight(int j) {
    if (_doneRight.contains(j)) return;
    setState(() => _right = j);
    _try();
  }

  void _try() {
    final l = _left, r = _right;
    if (l == null || r == null) return;
    if (identical(e.words[l], e.right[r])) {
      HapticFeedback.lightImpact();
      setState(() {
        _doneLeft.add(l);
        _doneRight.add(r);
        _left = _right = null;
      });
      if (_doneLeft.length == e.words.length) {
        Future.delayed(const Duration(milliseconds: 350), () {
          if (mounted) _c.completeMatch(_mistakes);
        });
      }
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _mistakes++;
        _wrongLeft = l;
        _wrongRight = r;
        _left = _right = null;
      });
      Future.delayed(const Duration(milliseconds: 450), () {
        if (mounted) setState(() => _wrongLeft = _wrongRight = null);
      });
    }
  }

  Widget _tile({required bool done, required bool selected, required bool wrong, required VoidCallback onTap, required Widget child}) {
    final (bg, border, edge) = done
        ? (AppColors.grassLight, AppColors.grass, AppColors.grassDark)
        : wrong
        ? (AppColors.coralLight, AppColors.coral, AppColors.coralDark)
        : selected
        ? (AppColors.skyLight, AppColors.sky, AppColors.skyDark)
        : (Colors.white, AppColors.line, AppColors.line);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: done ? 0.45 : 1,
        child: SizedBox(
          height: 74,
          child: PressableTile(
            onTap: done ? null : onTap,
            color: bg,
            borderColor: border,
            edgeColor: edge,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final showPinyin = SettingsService.to.showPinyin.value;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          _Prompt('q_match'.tr),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      for (final (i, w) in e.words.indexed)
                        _tile(
                          done: _doneLeft.contains(i),
                          selected: _left == i,
                          wrong: _wrongLeft == i,
                          onTap: () => _tapLeft(i),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (showPinyin) PinyinText(w.syllables, size: 12),
                              FittedBox(
                                child: Text(
                                  w.text,
                                  style: AppText.hanzi(26, weight: FontWeight.w600),
                                  textDirection: TextDirection.ltr,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      for (final (j, w) in e.right.indexed)
                        _tile(
                          done: _doneRight.contains(j),
                          selected: _right == j,
                          wrong: _wrongRight == j,
                          onTap: () => _tapRight(j),
                          child: Text(w.meaning.meaning, style: t.titleSmall, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---- tones -------------------------------------------------------------------

class _ToneBody extends StatelessWidget {
  const _ToneBody(this.e);
  final ToneExercise e;

  @override
  Widget build(BuildContext context) {
    final chars = e.word.chars;
    final syl = e.word.syllables;
    final showPinyin = SettingsService.to.showPinyin.value;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          _Prompt('q_tone'.tr),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < chars.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        if (i == e.syllable)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.sunLight,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.sun, width: 2),
                            ),
                            child: Text(
                              e.base,
                              style: AppText.pinyin(18, color: AppColors.ink, weight: FontWeight.w700),
                            ),
                          )
                        else
                          Opacity(opacity: showPinyin ? 1 : 0, child: PinyinText([syl[i]], size: 18)),
                        const SizedBox(height: 4),
                        Text(
                          chars[i],
                          style: AppText.hanzi(56, weight: FontWeight.w600, color: i == e.syllable ? AppColors.ink : AppColors.inkFaint),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(e.word.meaning.meaning, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SpeakButton(text: e.word.text, size: 64),
              const SizedBox(width: 16),
              SpeakButton(text: e.word.text, size: 48, slow: true, color: AppColors.teal, edge: AppColors.tealDark),
            ],
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.9,
              children: [
                for (final (i, o) in e.options.indexed)
                  _OptionTile(
                    index: i,
                    answerIndex: e.tone - 1,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            o,
                            style: AppText.pinyin(28, color: AppColors.tone(i + 1), weight: FontWeight.w700),
                          ),
                          Text('tone_n'.trParams({'n': '${i + 1}'}), style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---- build a sentence ----------------------------------------------------------

class _BuildBody extends StatelessWidget {
  const _BuildBody(this.e);
  final BuildSentenceExercise e;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 12),
            child: Text('q_build'.tr, style: t.headlineSmall),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Mascot(mood: 'think', size: 70),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.line, width: 2),
                  ),
                  child: Text(e.sentence.meaning.meaning, style: t.titleMedium),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Obx(() {
            final built = _c.built.toList();
            final answered = _c.answer.value != AnswerState.idle;
            return Container(
              constraints: const BoxConstraints(minHeight: 128),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.line, width: 2),
                  top: BorderSide(color: AppColors.line, width: 2),
                ),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: [for (final i in built) _Tile(token: e.tiles[i], onTap: answered ? null : () => _c.toggleTile(i))],
                ),
              ),
            );
          }),
          const SizedBox(height: 22),
          Obx(() {
            final used = _c.built.toSet();
            final answered = _c.answer.value != AnswerState.idle;
            return Directionality(
              textDirection: TextDirection.ltr,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (final (i, tok) in e.tiles.indexed)
                    used.contains(i) ? _Tile(token: tok, onTap: null, ghost: true) : _Tile(token: tok, onTap: answered ? null : () => _c.toggleTile(i)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.token, required this.onTap, this.ghost = false});
  final Token token;
  final VoidCallback? onTap;
  final bool ghost;

  @override
  Widget build(BuildContext context) {
    final showPinyin = SettingsService.to.showPinyin.value;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showPinyin) PinyinText(token.syllables, size: 12),
        Text(token.text, style: AppText.hanzi(24, weight: FontWeight.w600)),
      ],
    );
    if (ghost) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.line,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line, width: 2),
        ),
        child: Opacity(opacity: 0, child: content),
      );
    }
    return PressableTile(onTap: onTap, radius: 16, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: content);
  }
}

// ---- sentence meaning ------------------------------------------------------------

class _SentenceChoiceBody extends StatelessWidget {
  const _SentenceChoiceBody(this.e);
  final SentenceChoiceExercise e;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          _Prompt(e.audioOnly ? 'q_listen_sentence'.tr : 'q_sentence_meaning'.tr),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: e.audioOnly
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SpeakButton(text: e.sentence.text, size: 92),
                      const SizedBox(width: 18),
                      SpeakButton(text: e.sentence.text, size: 56, slow: true, color: AppColors.teal, edge: AppColors.tealDark),
                    ],
                  )
                : SoftCard(
                    padding: const EdgeInsetsDirectional.fromSTEB(14, 16, 8, 16),
                    child: Row(
                      children: [
                        Expanded(child: RubyText(tokens: e.sentence.tokens, hanziSize: 28)),
                        SpeakButton(text: e.sentence.text, size: 44),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                for (final (i, o) in e.options.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OptionTile(
                      index: i,
                      answerIndex: e.answer,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(o.meaning.meaning, style: t.titleMedium),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---- writing -----------------------------------------------------------------

class _WritingBody extends StatefulWidget {
  const _WritingBody(this.e);
  final WritingExercise e;

  @override
  State<_WritingBody> createState() => _WritingBodyState();
}

class _WritingBodyState extends State<_WritingBody> {
  final _board = GlobalKey<WritingBoardState>();
  late final Future<StrokeData?> _data = StrokeService.to.load(widget.e.char);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final e = widget.e;
    final w = e.word;
    final syllable = w != null && w.chars.length == w.syllables.length ? w.syllables[max(0, w.chars.indexOf(e.char))] : null;
    final pictogram = ContentService.to.pictogram(e.char);
    final meaning = w != null && w.isSingleChar ? w.meaning.meaning : (pictogram?.meaning.meaning ?? w?.meaning.meaning ?? '');

    return Column(
      children: [
        _Prompt('q_write'.tr),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              if (syllable != null) PinyinText([syllable], size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(meaning, style: t.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              IconButton.filledTonal(onPressed: () => _board.currentState?.hint(), icon: const Icon(Icons.lightbulb_rounded), tooltip: 'hint'.tr),
              const SizedBox(width: 4),
              SpeakButton(text: e.char, size: 42),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: FutureBuilder<StrokeData?>(
            future: _data,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const Loader();
              final data = snap.data;
              if (data == null) {
                return Center(child: HanziView(char: e.char, size: 180));
              }
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [BoxShadow(color: AppColors.line, offset: Offset(0, 4))],
                      ),
                      child: WritingBoard(key: _board, data: data, onComplete: (m) => _c.completeWriting(e.char, m)),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

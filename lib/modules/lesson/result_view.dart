import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/route_args.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/models/content_models.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/ruby_text.dart';
import 'lesson_view.dart';

class ResultView extends StatelessWidget {
  const ResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final o = Get.arguments is LessonOutcome ? Get.arguments as LessonOutcome : null;
    final t = Theme.of(context).textTheme;
    if (o == null) {
      return Scaffold(
        body: Center(
          child: ChunkyButton(label: 'continue'.tr, onPressed: Get.back, expand: false),
        ),
      );
    }
    final percent = (o.accuracy * 100).round();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  children: [
                    SizedBox(
                      height: 156,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Positioned.fill(child: _Confetti()),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.4, end: 1),
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.elasticOut,
                            builder: (_, v, child) => Transform.scale(scale: v, child: child),
                            child: Mascot(mood: percent >= 70 ? 'cheer' : 'happy', size: 124),
                          ),
                        ],
                      ),
                    ),
                    Text(o.isPractice ? 'practice_complete'.tr : 'lesson_complete'.tr, style: t.headlineMedium, textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text(
                      o.title,
                      style: t.bodyLarge?.copyWith(color: AppColors.inkSoft),
                      textAlign: TextAlign.center,
                    ),
                    if (!o.isPractice) ...[const SizedBox(height: 14), _AnimatedStars(stars: o.stars)],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _StatBox(label: 'xp_earned'.tr, value: '+${o.xp}', icon: Icons.bolt_rounded, swatch: AppColors.token('sun')),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatBox(label: 'accuracy'.tr, value: '$percent%', icon: Icons.track_changes_rounded, swatch: AppColors.token('grass')),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatBox(label: 'time'.tr, value: formatDuration(o.duration), icon: Icons.timer_rounded, swatch: AppColors.token('sky')),
                        ),
                      ],
                    ),
                    if (o.streakExtended) ...[
                      const SizedBox(height: 14),
                      SoftCard(
                        color: AppColors.flameLight,
                        borderColor: AppColors.flame.withValues(alpha: 0.4),
                        child: Row(
                          children: [
                            const Icon(Icons.local_fire_department_rounded, color: AppColors.flame, size: 40),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text('streak_extended'.trParams({'n': '${o.streak}'}), style: t.titleMedium?.copyWith(color: AppColors.flameDark)),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (o.words.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text('words_practised'.tr, style: t.titleMedium),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [for (final w in o.words.take(12)) _WordPill(word: w)],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: ChunkyButton(label: 'continue'.tr, onPressed: Get.back),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedStars extends StatelessWidget {
  const _AnimatedStars({required this.stars});
  final int stars;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < 3; i++)
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 700 + i * 300),
          curve: Interval(i * 0.3, 1, curve: Curves.elasticOut),
          builder: (_, v, _) => Transform.scale(
            scale: i < stars ? v : 1,
            child: Padding(
              padding: EdgeInsets.only(bottom: i == 1 ? 14 : 0, left: 4, right: 4),
              child: Icon(Icons.star_rounded, size: i == 1 ? 64 : 52, color: i < stars ? AppColors.sun : AppColors.locked),
            ),
          ),
        ),
    ],
  );
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value, required this.icon, required this.swatch});
  final String label;
  final String value;
  final IconData icon;
  final Swatch3 swatch;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: swatch.base,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [BoxShadow(color: swatch.dark, offset: const Offset(0, 4))],
    ),
    padding: const EdgeInsets.all(3),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(
            label,
            style: TextStyle(color: swatch == AppColors.token('sun') ? AppColors.ink : Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
            maxLines: 1,
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: swatch.base, size: 20),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(color: swatch.dark, fontWeight: FontWeight.w800, fontSize: 17),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _WordPill extends StatelessWidget {
  const _WordPill({required this.word});
  final Word word;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.line, width: 2),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PinyinText(word.syllables, size: 11),
        Text(word.text, style: AppText.hanzi(20, weight: FontWeight.w600)),
        Text(word.meaning.meaning, style: const TextStyle(fontSize: 11, color: AppColors.inkSoft), maxLines: 1),
      ],
    ),
  );
}

/// Falling paper confetti in the palette colors.
class _Confetti extends StatefulWidget {
  const _Confetti();

  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  final _seed = Random().nextInt(1 << 20);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) => CustomPaint(painter: _ConfettiPainter(_c.value, _seed)),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.seed);
  final double t;
  final int seed;

  static const _colors = [AppColors.sky, AppColors.sun, AppColors.grass, AppColors.coral, AppColors.plum, AppColors.flame, AppColors.teal];

  @override
  void paint(Canvas canvas, Size size) {
    final r = Random(seed);
    for (var i = 0; i < 46; i++) {
      final x0 = r.nextDouble() * size.width;
      final speed = 0.6 + r.nextDouble() * 0.8;
      final drift = (r.nextDouble() - 0.5) * 60;
      final y = -20 + (size.height + 40) * (t * speed) % (size.height + 40);
      final x = x0 + sin(t * 6 + i) * 12 + drift * t;
      final paint = Paint()..color = _colors[i % _colors.length].withValues(alpha: (1 - t).clamp(0, 1) * 0.9 + 0.1);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 8 + i);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -2, 8, 4), const Radius.circular(1.5)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

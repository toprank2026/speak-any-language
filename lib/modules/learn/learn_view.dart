import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_ui_style.dart';
import '../../core/models/content_models.dart';
import '../../core/services/settings_service.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/icon_art.dart';
import '../../core/widgets/landscape.dart';
import 'learn_controller.dart';

const _rowHeight = 118.0;
const _nodeSize = 74.0;
const _pathTop = 34.0;

double _waveOffset(int order) => 78 * sin(order * pi / 3);

class LearnView extends GetView<LearnController> {
  const LearnView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final c = controller;
      final p = c.progress;
      final settings = SettingsService.to;
      // Reactive reads happen here; children receive plain values.
      c.content.version.value;
      p.lessonStars.length;
      settings.startLevel.value;
      final streak = p.streak.value;
      final todayXp = p.todayXp;
      final goal = settings.dailyGoal.value;
      final current = p.currentLesson;
      final levels = c.content.levels;

      if (levels.isEmpty) return Center(child: ErrorRetry(onRetry: () => c.content.load(settings.targetLang.value)));

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppUiStyle.light,
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: c.scroll,
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                children: [
                  _Header(streak: streak, todayXp: todayXp, goal: goal),
                  Transform.translate(
                    offset: const Offset(0, -26),
                    child: _ContinueCard(lesson: current, onStart: c.continueLearning),
                  ),
                  for (final level in levels) ...[
                    _LevelHeader(level: level, done: level.lessons.where((l) => p.isCompleted(l.id)).length),
                    for (final unit in level.units) ...[
                      _UnitBanner(unit: unit, done: unit.lessons.where((l) => p.isCompleted(l.id)).length),
                      _UnitPath(
                        unit: unit,
                        states: [for (final l in unit.lessons) c.stateOf(l, current)],
                        stars: [for (final l in unit.lessons) p.starsOf(l.id)],
                        currentKey: c.currentKey,
                        onTap: c.openLesson,
                      ),
                    ],
                  ],
                  const _ComingSoon(),
                ],
              ),
            ),
            // The status bar keeps the sky color while the map scrolls under it.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.paddingOf(context).top,
              child: const ColoredBox(color: AppColors.sky),
            ),
          ],
        ),
      );
    });
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.streak, required this.todayXp, required this.goal});
  final int streak;
  final int todayXp;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final target = SettingsService.to.target;
    return SizedBox(
      height: top + 214,
      child: CustomPaint(
        painter: LandscapePainter(hillHeight: 0.36, mirrored: Directionality.of(context) == TextDirection.rtl),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, top + 10, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  LanguageBadge(text: target.badge, color: AppColors.token(target.colorToken), size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      target.nameKey.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      // The soft shadow keeps the white title readable where it crosses a cloud.
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        shadows: [Shadow(color: Color(0x660A6E9E), blurRadius: 6, offset: Offset(0, 1))],
                      ),
                    ),
                  ),
                  _StatPill(icon: Icons.local_fire_department_rounded, color: AppColors.flame, label: '$streak'),
                  const SizedBox(width: 8),
                  _StatPill(icon: Icons.bolt_rounded, color: AppColors.sunDark, label: '$todayXp/$goal'),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Mascot(mood: todayXp >= goal ? 'cheer' : 'happy', size: 84),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                      margin: const EdgeInsets.only(bottom: 22),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            todayXp >= goal ? 'goal_reached'.tr : 'daily_goal_progress'.trParams({'xp': '$todayXp', 'goal': '$goal'}),
                            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink, fontSize: 13.5),
                          ),
                          const SizedBox(height: 8),
                          ProgressTrack(value: goal == 0 ? 0 : todayXp / goal, color: AppColors.sun, height: 10),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.icon, required this.color, required this.label});
  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(8, 5, 12, 5),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 13.5),
        ),
      ],
    ),
  );
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.lesson, required this.onStart});
  final Lesson? lesson;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final l = lesson;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SoftCard(
        padding: const EdgeInsets.all(16),
        child: l == null
            ? Row(
                children: [
                  const Mascot(mood: 'cheer', size: 56),
                  const SizedBox(width: 12),
                  Expanded(child: Text('all_done'.tr, style: t.titleMedium)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: AppColors.token(l.unit.color).light, borderRadius: BorderRadius.circular(16)),
                        child: IconArt(l.unit.icon, size: 42),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('continue_with'.tr, style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                            Text(l.title.ui, style: t.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('${l.level.title.ui} · ${l.unit.title.ui}', style: t.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ChunkyButton(label: 'start_lesson'.tr, icon: Icons.play_arrow_rounded, style: ChunkyStyle.success, onPressed: onStart, height: 48),
                ],
              ),
      ),
    );
  }
}

class _LevelHeader extends StatelessWidget {
  const _LevelHeader({required this.level, required this.done});
  final CourseLevel level;
  final int done;

  @override
  Widget build(BuildContext context) {
    final swatch = AppColors.token(level.color);
    final total = level.lessons.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Divider(color: swatch.base.withValues(alpha: 0.4), thickness: 2)),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: swatch.base,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: swatch.dark, offset: const Offset(0, 4))],
                ),
                child: Text(
                  level.title.ui,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
              Expanded(child: Divider(color: swatch.base.withValues(alpha: 0.4), thickness: 2)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TagChip('HSK ${level.hsk}', color: swatch.light, textColor: swatch.dark, icon: Icons.school_rounded),
              const SizedBox(width: 8),
              TagChip('lessons_done'.trParams({'n': '$done', 'total': '$total'}), color: Colors.white, textColor: AppColors.inkSoft, icon: Icons.check_rounded),
            ],
          ),
        ],
      ),
    );
  }
}

class _UnitBanner extends StatelessWidget {
  const _UnitBanner({required this.unit, required this.done});
  final CourseUnit unit;
  final int done;

  @override
  Widget build(BuildContext context) {
    final swatch = AppColors.token(unit.color);
    final total = unit.lessons.length;
    final onColor = unit.color == 'sun' ? AppColors.ink : Colors.white;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 14, 14),
      decoration: BoxDecoration(
        color: swatch.base,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: swatch.dark, offset: const Offset(0, 5))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'unit_n'.trParams({'n': '${unit.order + 1}'}).toUpperCase(),
                  style: TextStyle(color: onColor.withValues(alpha: 0.8), fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.8),
                ),
                const SizedBox(height: 2),
                Text(
                  unit.title.ui,
                  style: TextStyle(color: onColor, fontWeight: FontWeight.w800, fontSize: 19),
                ),
                if (!unit.description.isEmpty)
                  Text(
                    unit.description.ui,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: onColor.withValues(alpha: 0.9), fontSize: 13, height: 1.3),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ProgressTrack(value: total == 0 ? 0 : done / total, color: onColor, background: onColor.withValues(alpha: 0.25), height: 8),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$done/$total',
                      style: TextStyle(color: onColor, fontWeight: FontWeight.w800, fontSize: 12.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 76,
            height: 76,
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: IconArt(unit.icon, size: 60),
          ),
        ],
      ),
    );
  }
}

/// The winding path of lesson nodes for one unit.
class _UnitPath extends StatelessWidget {
  const _UnitPath({required this.unit, required this.states, required this.stars, required this.currentKey, required this.onTap});

  final CourseUnit unit;
  final List<NodeState> states;
  final List<int> stars;
  final GlobalKey currentKey;
  final ValueChanged<Lesson> onTap;

  @override
  Widget build(BuildContext context) {
    final swatch = AppColors.token(unit.color);
    final lessons = unit.lessons;
    final offsets = [for (final l in lessons) _waveOffset(l.order)];
    final height = _pathTop + lessons.length * _rowHeight;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, box) {
            final cx = box.maxWidth / 2;
            return CustomPaint(
              painter: _PathPainter(offsets: offsets, states: states, color: swatch.base),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final (i, l) in lessons.indexed)
                    Positioned(
                      left: cx + offsets[i] - 60,
                      top: _pathTop + i * _rowHeight,
                      width: 120,
                      child: _PathNode(
                        key: states[i] == NodeState.current ? currentKey : null,
                        state: states[i],
                        stars: stars[i],
                        swatch: swatch,
                        isLast: i == lessons.length - 1,
                        onTap: () => onTap(l),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter({required this.offsets, required this.states, required this.color});
  final List<double> offsets;
  final List<NodeState> states;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    Offset center(int i) => Offset(cx + offsets[i], _pathTop + i * _rowHeight + _nodeSize / 2);
    for (var i = 0; i + 1 < offsets.length; i++) {
      final a = center(i), b = center(i + 1);
      final reached = states[i + 1] == NodeState.completed || states[i + 1] == NodeState.current || states[i + 1] == NodeState.open;
      final paint = Paint()
        ..color = reached ? color.withValues(alpha: 0.55) : AppColors.locked
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final ctrl = Offset((a.dx + b.dx) / 2 + (b.dx - a.dx).sign * 10, (a.dy + b.dy) / 2);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy);
      for (final m in path.computeMetrics()) {
        var d = _nodeSize / 2 + 6;
        while (d < m.length - _nodeSize / 2 - 6) {
          final seg = m.extractPath(d, min(d + 10, m.length));
          canvas.drawPath(seg, paint);
          d += 20;
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) => old.color != color || old.states.toString() != states.toString() || old.offsets.length != offsets.length;
}

class _PathNode extends StatelessWidget {
  const _PathNode({super.key, required this.state, required this.stars, required this.swatch, required this.isLast, required this.onTap});

  final NodeState state;
  final int stars;
  final Swatch3 swatch;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locked = state == NodeState.locked;
    final face = locked ? AppColors.locked : swatch.base;
    final edge = locked ? AppColors.lockedDark : swatch.dark;
    final icon = switch (state) {
      NodeState.locked => Icons.lock_rounded,
      NodeState.completed => isLast ? Icons.emoji_events_rounded : Icons.check_rounded,
      NodeState.current => Icons.play_arrow_rounded,
      NodeState.open => isLast ? Icons.emoji_events_rounded : Icons.star_rounded,
    };
    Widget node = GestureDetector(
      onTap: onTap,
      child: Container(
        width: _nodeSize,
        height: _nodeSize,
        decoration: BoxDecoration(
          color: face,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 3),
          boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 6))],
        ),
        child: Icon(icon, color: Colors.white, size: state == NodeState.current ? 42 : 34),
      ),
    );
    if (state == NodeState.current) node = _Pulse(color: swatch.base, child: node);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: _nodeSize,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              node,
              if (state == NodeState.current) Positioned(top: -34, child: _StartBubble(color: swatch.dark)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (state == NodeState.completed) StarRow(stars: stars, size: 18),
      ],
    );
  }
}

/// A soft ring that breathes around the current lesson.
class _Pulse extends StatefulWidget {
  const _Pulse({required this.color, required this.child});
  final Color color;
  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (_, child) {
      final v = Curves.easeOut.transform(_c.value);
      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: _nodeSize + 26 * v,
            height: _nodeSize + 26 * v,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color.withValues(alpha: 0.35 * (1 - v)),
            ),
          ),
          child!,
        ],
      );
    },
  );
}

class _StartBubble extends StatefulWidget {
  const _StartBubble({required this.color});
  final Color color;

  @override
  State<_StartBubble> createState() => _StartBubbleState();
}

class _StartBubbleState extends State<_StartBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) => Transform.translate(offset: Offset(0, -4 * Curves.easeInOut.transform(_c.value)), child: child),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line, width: 2),
      ),
      child: Text(
        'start'.tr.toUpperCase(),
        style: TextStyle(color: widget.color, fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.6),
      ),
    ),
  );
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: SoftCard(
        color: AppColors.plumLight,
        borderColor: AppColors.plum.withValues(alpha: 0.3),
        child: Row(
          children: [
            const Mascot(mood: 'sleepy', size: 64),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('more_levels_title'.tr, style: t.titleMedium),
                  Text('more_levels_body'.tr, style: t.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/routes/route_args.dart';
import '../../core/models/content_models.dart';
import '../../core/services/content_service.dart';
import '../../core/services/progress_service.dart';
import 'lesson_sheet.dart';

enum NodeState { locked, current, open, completed }

class LearnController extends GetxController {
  final scroll = ScrollController();
  final currentKey = GlobalKey();

  ContentService get content => ContentService.to;
  ProgressService get progress => ProgressService.to;

  NodeState stateOf(Lesson l, Lesson? current) {
    if (progress.isCompleted(l.id)) return NodeState.completed;
    if (current != null && l.id == current.id) return NodeState.current;
    return progress.isUnlocked(l) ? NodeState.open : NodeState.locked;
  }

  @override
  void onReady() {
    super.onReady();
    scrollToCurrent();
  }

  /// Brings the next lesson into view (after first layout and after each lesson), but only when it
  /// is off screen, so a new learner still sees the header and the daily goal.
  void scrollToCurrent({bool animate = false}) {
    void run() {
      final box = currentKey.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !scroll.hasClients) return;
      final viewport = RenderAbstractViewport.maybeOf(box);
      if (viewport == null) return;
      final pos = scroll.position;
      final y = viewport.getOffsetToReveal(box, 0).offset - pos.pixels; // node top inside the viewport
      final vh = pos.viewportDimension;
      if (y >= 0 && y + box.size.height <= vh - 16) return;
      // Just below the fold: on first open leave the header in view (the continue card starts it),
      // after a lesson nudge it up. Far away: center it.
      final nudge = y > 0 && y < vh * 1.4;
      if (nudge && !animate) return;
      final target = nudge ? viewport.getOffsetToReveal(box, 1).offset + 48 : viewport.getOffsetToReveal(box, 0.45).offset;
      final to = target.clamp(pos.minScrollExtent, pos.maxScrollExtent).toDouble();
      if (animate) {
        scroll.animateTo(to, duration: const Duration(milliseconds: 500), curve: Curves.easeOutCubic);
      } else {
        scroll.jumpTo(to);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => run());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void openLesson(Lesson lesson) {
    final current = progress.currentLesson;
    LessonSheet.show(lesson, stateOf(lesson, current), onStart: () => start(lesson));
  }

  Future<void> start(Lesson lesson) async {
    await Get.toNamed(Routes.lesson, arguments: LessonArgs.lesson(lesson.id));
    scrollToCurrent(animate: true);
  }

  void continueLearning() {
    final l = progress.currentLesson;
    if (l != null) start(l);
  }

  @override
  void onClose() {
    scroll.dispose();
    super.onClose();
  }
}

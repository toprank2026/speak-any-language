import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../art/illustration_factory.dart';
import 'chunky_button.dart';

/// White card with a soft flat bottom edge.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.card,
    this.onTap,
    this.radius = 22,
    this.borderColor = AppColors.line,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final VoidCallback? onTap;
  final double radius;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: r,
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [BoxShadow(color: borderColor, offset: const Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: r,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class Mascot extends StatelessWidget {
  const Mascot({super.key, this.mood = 'happy', this.size = 96});
  final String mood;
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    BrandArt.mascot(mood: mood),
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
}

class ProgressTrack extends StatelessWidget {
  const ProgressTrack({super.key, required this.value, this.color = AppColors.grass, this.background = AppColors.line, this.height = 14});
  final double value;
  final Color color;
  final Color background;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(height)),
      child: LayoutBuilder(
        builder: (context, c) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            width: c.maxWidth * value.clamp(0, 1),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height)),
            alignment: Alignment.topCenter,
            padding: EdgeInsets.only(top: height * 0.22, left: height * 0.5, right: height * 0.5),
            child: value > 0.08
                ? Container(
                    height: height * 0.22,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(height)),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 16, this.max = 3});
  final int stars;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [for (var i = 0; i < max; i++) Icon(Icons.star_rounded, size: size, color: i < stars ? AppColors.sun : AppColors.locked)],
  );
}

class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, this.color = AppColors.skyLight, this.textColor = AppColors.skyDark, this.icon});
  final String label;
  final Color color;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(30)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 15, color: textColor), const SizedBox(width: 4)],
        Text(
          label,
          style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: 12.5),
        ),
      ],
    ),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 10)});
  final String title;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        ?trailing,
      ],
    ),
  );
}

class Loader extends StatelessWidget {
  const Loader({super.key, this.size = 28});
  final double size;
  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: size,
      height: size,
      child: const CircularProgressIndicator(strokeWidth: 3.5, strokeCap: StrokeCap.round),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.message, this.mood = 'think', this.action});
  final String title;
  final String? message;
  final String mood;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Mascot(mood: mood, size: 110),
          const SizedBox(height: 12),
          Text(title, style: t.titleLarge, textAlign: TextAlign.center),
          if (message != null) ...[const SizedBox(height: 6), Text(message!, style: t.bodyMedium, textAlign: TextAlign.center)],
          if (action != null) ...[const SizedBox(height: 18), action!],
        ],
      ),
    );
  }
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => EmptyState(
    title: 'error_title'.tr,
    message: 'error_message'.tr,
    mood: 'sad',
    action: ChunkyButton(label: 'retry'.tr, onPressed: onRetry, expand: false),
  );
}

/// Round language badge (`中`, `En` …).
class LanguageBadge extends StatelessWidget {
  const LanguageBadge({super.key, required this.text, required this.color, this.size = 40});
  final String text;
  final Swatch3 color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color.base,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: size * 0.06),
      boxShadow: [BoxShadow(color: color.dark, offset: Offset(0, size * 0.06))],
    ),
    child: Text(
      text,
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: size * 0.42, height: 1.1),
    ),
  );
}

enum ToastKind { info, success, error }

abstract final class AppToast {
  static void show(String message, {ToastKind kind = ToastKind.info, IconData? icon}) {
    final (bg, ic) = switch (kind) {
      ToastKind.success => (AppColors.grassDark, Icons.check_circle_rounded),
      ToastKind.error => (AppColors.coralDark, Icons.info_rounded),
      ToastKind.info => (AppColors.ink, Icons.lightbulb_rounded),
    };
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.showSnackbar(
      GetSnackBar(
        messageText: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        icon: Icon(icon ?? ic, color: Colors.white),
        backgroundColor: bg,
        borderRadius: 18,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(milliseconds: 2200),
        snackPosition: SnackPosition.BOTTOM,
        animationDuration: const Duration(milliseconds: 250),
      ),
    );
  }
}

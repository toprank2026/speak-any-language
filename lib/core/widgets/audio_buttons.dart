import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../services/favorites_service.dart';
import '../services/tts_service.dart';
import 'common.dart';

/// Round speaker button; animates while its text is being spoken.
class SpeakButton extends StatelessWidget {
  const SpeakButton({super.key, required this.text, this.size = 44, this.slow = false, this.color = AppColors.sky, this.edge = AppColors.skyDark});

  final String text;
  final double size;
  final bool slow;
  final Color color;
  final Color edge;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final active = TtsService.to.speaking.value == text;
      return Semantics(
        button: true,
        label: slow ? 'play_slow'.tr : 'play'.tr,
        child: GestureDetector(
          onTap: () => TtsService.to.speak(text, slow: slow),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: active ? edge : color,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: edge, offset: Offset(0, size * 0.07))],
            ),
            child: Icon(
              slow ? Icons.slow_motion_video_rounded : (active ? Icons.graphic_eq_rounded : Icons.volume_up_rounded),
              color: Colors.white,
              size: size * 0.52,
            ),
          ),
        ),
      );
    });
  }
}

/// ★ toggle for a phrase or word id.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.id, this.size = 26});
  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final fav = FavoritesService.to.ids.contains(id);
      return IconButton(
        tooltip: fav ? 'fav_remove'.tr : 'fav_add'.tr,
        onPressed: () async {
          final added = await FavoritesService.to.toggle(id);
          AppToast.show(
            added ? 'fav_added'.tr : 'fav_removed'.tr,
            kind: added ? ToastKind.success : ToastKind.info,
            icon: added ? Icons.star_rounded : Icons.star_border_rounded,
          );
        },
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: Icon(fav ? Icons.star_rounded : Icons.star_border_rounded, key: ValueKey(fav), color: fav ? AppColors.sun : AppColors.inkFaint, size: size),
        ),
      );
    });
  }
}

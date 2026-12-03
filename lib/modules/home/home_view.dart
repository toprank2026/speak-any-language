import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../core/services/content_service.dart';
import '../../core/services/srs_service.dart';
import '../characters/characters_controller.dart';
import '../characters/characters_view.dart';
import '../learn/learn_controller.dart';
import '../learn/learn_view.dart';
import '../phrasebook/phrasebook_controller.dart';
import '../phrasebook/phrasebook_view.dart';
import '../profile/profile_controller.dart';
import '../profile/profile_view.dart';
import '../review/review_controller.dart';
import '../review/review_view.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(HomeController());
    Get.put(LearnController());
    Get.put(PhrasebookController());
    if (ContentService.to.spec.hasCharacters) Get.put(CharactersController());
    Get.put(ReviewController());
    Get.put(ProfileController());
  }
}

class _Tab {
  const _Tab(this.labelKey, this.icon, this.color, this.page);
  final String labelKey;
  final IconData icon;
  final Swatch3 color;
  final Widget page;
}

class HomeController extends GetxController {
  final index = 0.obs;
  void go(int i) => index.value = i;
}

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  List<_Tab> get _tabs => [
    _Tab('tab_learn', Icons.terrain_rounded, AppColors.token('sky'), const LearnView()),
    _Tab('tab_phrasebook', Icons.chat_bubble_rounded, AppColors.token('flame'), const PhrasebookView()),
    if (ContentService.to.spec.hasCharacters) _Tab('tab_draw', Icons.draw_rounded, AppColors.token('grass'), const CharactersView()),
    _Tab('tab_review', Icons.style_rounded, AppColors.token('plum'), const ReviewView()),
    _Tab('tab_me', Icons.face_rounded, AppColors.token('sun'), const ProfileView()),
  ];

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs;
    return Obx(() {
      final i = controller.index.value.clamp(0, tabs.length - 1);
      return Scaffold(
        body: IndexedStack(index: i, children: [for (final t in tabs) t.page]),
        bottomNavigationBar: _NavBar(tabs: tabs, index: i, onTap: controller.go),
      );
    });
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.tabs, required this.index, required this.onTap});
  final List<_Tab> tabs;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line, width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
          child: Row(
            children: [
              for (final (i, t) in tabs.indexed)
                Expanded(
                  child: _NavItem(tab: t, selected: i == index, onTap: () => onTap(i), badge: t.labelKey == 'tab_review'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.selected, required this.onTap, this.badge = false});
  final _Tab tab;
  final bool selected;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                  decoration: BoxDecoration(color: selected ? tab.color.light : Colors.transparent, borderRadius: BorderRadius.circular(14)),
                  child: Icon(tab.icon, color: selected ? tab.color.dark : AppColors.inkFaint, size: 26),
                ),
                if (badge)
                  PositionedDirectional(
                    end: 4,
                    top: -2,
                    child: Obx(() {
                      final n = SrsService.to.cards.isEmpty ? 0 : SrsService.to.dueCount;
                      if (n == 0) return const SizedBox.shrink();
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.coral,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          n > 99 ? '99+' : '$n',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                        ),
                      );
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              tab.labelKey.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, fontWeight: selected ? FontWeight.w800 : FontWeight.w600, color: selected ? tab.color.dark : AppColors.inkFaint),
            ),
          ],
        ),
      ),
    );
  }
}

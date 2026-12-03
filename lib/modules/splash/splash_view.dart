import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_ui_style.dart';
import '../../core/services/settings_service.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/landscape.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SplashController());
  }
}

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    Future.delayed(const Duration(milliseconds: 1300), () {
      Get.offAllNamed(SettingsService.to.onboarded.value ? Routes.home : Routes.onboarding);
    });
  }
}

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppUiStyle.light,
      child: Scaffold(
        body: CustomPaint(
          painter: LandscapePainter(hillHeight: 0.28, mirrored: Directionality.of(context) == TextDirection.rtl),
          child: SafeArea(
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Mascot(mood: 'cheer', size: 150),
                    const SizedBox(height: 12),
                    const Text(
                      'Speak Any',
                      style: TextStyle(fontFamily: 'Poppins', color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'app_tagline'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 28),
                    const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(color: AppColors.sunLight, strokeWidth: 3)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

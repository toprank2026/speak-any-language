import 'package:get/get.dart';

import '../../modules/characters/character_detail_view.dart';
import '../../modules/characters/writing_view.dart';
import '../../modules/home/home_view.dart';
import '../../modules/lesson/lesson_view.dart';
import '../../modules/lesson/result_view.dart';
import '../../modules/onboarding/onboarding_view.dart';
import '../../modules/phrasebook/category_view.dart';
import '../../modules/phrasebook/favorites_view.dart';
import '../../modules/phrasebook/search_view.dart';
import '../../modules/review/flashcards_view.dart';
import '../../modules/splash/splash_view.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage>[
    GetPage(name: Routes.splash, page: () => const SplashView(), binding: SplashBinding()),
    GetPage(name: Routes.onboarding, page: () => const OnboardingView(), binding: OnboardingBinding(), transition: Transition.fadeIn),
    GetPage(name: Routes.home, page: () => const HomeView(), binding: HomeBinding(), transition: Transition.fadeIn),
    GetPage(name: Routes.lesson, page: () => const LessonView(), binding: LessonBinding(), transition: Transition.downToUp, fullscreenDialog: true),
    GetPage(name: Routes.lessonResult, page: () => const ResultView(), transition: Transition.zoom),
    GetPage(name: Routes.category, page: () => const CategoryView(), binding: CategoryBinding(), transition: Transition.rightToLeftWithFade),
    GetPage(name: Routes.search, page: () => const SearchView(), binding: SearchBinding(), transition: Transition.fadeIn),
    GetPage(name: Routes.favorites, page: () => const FavoritesView(), binding: FavoritesBinding(), transition: Transition.rightToLeftWithFade),
    GetPage(name: Routes.character, page: () => const CharacterDetailView(), binding: CharacterDetailBinding(), transition: Transition.rightToLeftWithFade),
    GetPage(name: Routes.writing, page: () => const WritingView(), binding: WritingBinding(), transition: Transition.downToUp),
    GetPage(name: Routes.flashcards, page: () => const FlashcardsView(), binding: FlashcardsBinding(), transition: Transition.downToUp),
  ];
}

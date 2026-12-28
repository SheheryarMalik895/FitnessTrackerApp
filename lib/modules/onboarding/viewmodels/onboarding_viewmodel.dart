import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/app_preferences.dart';
import '../models/onboarding_model.dart';

class OnboardingViewModel extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  final List<OnboardingItem> items = [
    const OnboardingItem(
      slideIndex: 0,
      title: 'Track Every Move',
      description:
          'Log your workouts, steps, and calories in seconds. Stay consistent with daily activity reminders.',
      bgGradientStart: Color(0xFFE8F6F4),
      bgGradientEnd: Color(0xFFF7FCFB),
      ringColor: Color(0xFF00A896),
      activeIndicatorColor: Color(0xFF00A896),
    ),
    const OnboardingItem(
      slideIndex: 1,
      title: 'Visualize Progress',
      description:
          'Beautiful charts and analytics help you understand your fitness trends over time.',
      bgGradientStart: Color(0xFFE8F6F4),
      bgGradientEnd: Color(0xFFF7FCFB),
      ringColor: Color(0xFF00A896),
      activeIndicatorColor: Color(0xFF00A896),
    ),
    const OnboardingItem(
      slideIndex: 2,
      title: 'Reach Your Goals',
      description:
          'Set personalized daily goals for steps, calories, and workout duration. Celebrate every milestone.',
      bgGradientStart: Color(0xFFFFF4ED),
      bgGradientEnd: Color(0xFFFFFAF5),
      ringColor: Color(0xFFFF8A65),
      activeIndicatorColor: Color(0xFFFF6D00),
    ),
  ];

  bool get isLastPage => currentPage.value == items.length - 1;

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void nextPage() {
    if (!isLastPage) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      getStarted();
    }
  }

  void skip() {
    pageController.animateToPage(
      items.length - 1,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void getStarted() {
    AppPreferences.setOnboardingSeen();
    Get.toNamed(Routes.register);
  }

  void goToLogin() {
    AppPreferences.setOnboardingSeen();
    Get.toNamed(Routes.login);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}

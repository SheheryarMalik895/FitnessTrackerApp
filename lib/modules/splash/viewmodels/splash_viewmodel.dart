import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/app_preferences.dart';
import '../../../data/repositories/auth_repository.dart';

class SplashViewModel extends GetxController {
  final AuthRepository _authRepository;

  SplashViewModel({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository();

  final RxInt activeDotIndex = 0.obs;
  Timer? _dotTimer;
  Timer? _navTimer;

  @override
  void onInit() {
    super.onInit();
    _dotTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      activeDotIndex.value = (activeDotIndex.value + 1) % 3;
    });
    _navTimer = Timer(const Duration(milliseconds: 2200), () async {
      final route = await _nextRoute();
      if (!isClosed) Get.offNamed(route);
    });
  }

  Future<String> _nextRoute() async {
    if (_authRepository.currentUser != null) {
      // Browsers end the session themselves when "Remember me" is off.
      if (kIsWeb || await AppPreferences.isRememberMeEnabled()) {
        return Routes.dashboard;
      }
      await _authRepository.logout();
    }
    return await AppPreferences.isOnboardingSeen()
        ? Routes.login
        : Routes.onboarding;
  }

  @override
  void onClose() {
    _dotTimer?.cancel();
    _navTimer?.cancel();
    super.onClose();
  }
}

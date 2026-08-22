import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';

import 'package:firebase_core/firebase_core.dart';

class SplashViewModel extends GetxController {
  final RxInt activeDotIndex = 0.obs;
  Timer? _dotTimer;
  Timer? _navTimer;

  @override
  void onInit() {
    super.onInit();
    _startDotAnimation();
    _navigateToNext();
  }

  void _startDotAnimation() {
    _dotTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      activeDotIndex.value = (activeDotIndex.value + 1) % 3;
    });
  }

  void _navigateToNext() {
    _navTimer = Timer(const Duration(milliseconds: 2200), () {
      try {
        if (Firebase.apps.isNotEmpty &&
            FirebaseAuth.instance.currentUser != null) {
          Get.offNamed(Routes.dashboard);
          return;
        }
      } catch (_) {}
      Get.offNamed(Routes.onboarding);
    });
  }

  @override
  void onClose() {
    _dotTimer?.cancel();
    _navTimer?.cancel();
    super.onClose();
  }
}

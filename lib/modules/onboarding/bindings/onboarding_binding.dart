import 'package:get/get.dart';
import '../viewmodels/onboarding_viewmodel.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<OnboardingViewModel>(OnboardingViewModel());
  }
}

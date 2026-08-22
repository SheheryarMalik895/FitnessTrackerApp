import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:fitnesstrack/main.dart';
import 'package:fitnesstrack/modules/onboarding/viewmodels/onboarding_viewmodel.dart';
import 'package:fitnesstrack/modules/splash/viewmodels/splash_viewmodel.dart';

void main() {
  testWidgets('Onboarding screens flow test', (WidgetTester tester) async {
    await tester.pumpWidget(const FitTrackApp());

    // Clean up splash
    if (Get.isRegistered<SplashViewModel>()) {
      Get.find<SplashViewModel>().onClose();
    }

    // Go directly to onboarding
    Get.toNamed('/onboarding');
    await tester.pumpAndSettle();

    // Verify first slide content
    expect(find.text('Track Every Move'), findsOneWidget);
    expect(find.text("Today's Steps"), findsOneWidget);
    expect(find.text('8,432'), findsOneWidget);
    expect(find.text('342 kcal'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    // Clean up
    if (Get.isRegistered<OnboardingViewModel>()) {
      Get.find<OnboardingViewModel>().onClose();
    }
    Get.reset();
  });
}

// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:fitnesstrack/main.dart';
import 'package:fitnesstrack/modules/splash/viewmodels/splash_viewmodel.dart';

void main() {
  testWidgets('FitTrackApp smoke test renders Splash view', (WidgetTester tester) async {
    await tester.pumpWidget(const FitTrackApp());
    expect(find.text('FitTrack'), findsOneWidget);
    expect(find.text('YOUR FITNESS JOURNEY'), findsOneWidget);
    expect(find.text('Track · Improve · Achieve'), findsOneWidget);

    // Clean up GetX and pending timers
    if (Get.isRegistered<SplashViewModel>()) {
      Get.find<SplashViewModel>().onClose();
    }
    Get.reset();
  });
}

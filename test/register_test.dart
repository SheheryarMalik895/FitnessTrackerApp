import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:fitnesstrack/main.dart';
import 'package:fitnesstrack/modules/auth/viewmodels/register_viewmodel.dart';
import 'package:fitnesstrack/modules/splash/viewmodels/splash_viewmodel.dart';

void main() {
  testWidgets('Register view renders form fields and terms agreement',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FitTrackApp());

    if (Get.isRegistered<SplashViewModel>()) {
      Get.find<SplashViewModel>().onClose();
    }

    Get.toNamed('/register');
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsNWidgets(2)); // Heading & button
    expect(find.text('Start your fitness journey today'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Password strength'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('Terms of Service'),
      ),
      findsOneWidget,
    );

    if (Get.isRegistered<RegisterViewModel>()) {
      Get.find<RegisterViewModel>().onClose();
    }
    Get.reset();
  });
}

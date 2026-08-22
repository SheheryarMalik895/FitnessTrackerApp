import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:fitnesstrack/main.dart';
import 'package:fitnesstrack/modules/auth/viewmodels/login_viewmodel.dart';
import 'package:fitnesstrack/modules/splash/viewmodels/splash_viewmodel.dart';

void main() {
  testWidgets('Login view renders form and controls', (WidgetTester tester) async {
    await tester.pumpWidget(const FitTrackApp());

    if (Get.isRegistered<SplashViewModel>()) {
      Get.find<SplashViewModel>().onClose();
    }

    Get.toNamed('/login');
    await tester.pumpAndSettle();

    expect(find.text('Welcome back 👋'), findsOneWidget);
    expect(find.text('Sign in to continue your fitness journey'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains("Don't have an account?"),
      ),
      findsOneWidget,
    );

    if (Get.isRegistered<LoginViewModel>()) {
      Get.find<LoginViewModel>().onClose();
    }
    Get.reset();
  });
}

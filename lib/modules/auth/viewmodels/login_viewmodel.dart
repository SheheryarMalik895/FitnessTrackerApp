import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/repositories/auth_repository.dart';

class LoginViewModel extends GetxController {
  final AuthRepository _authRepository;

  LoginViewModel({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository();

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final RxBool isPasswordVisible = false.obs;
  final RxBool rememberMe = true.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
  }

  Future<void> signIn() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      errorMessage.value = null;

      await _authRepository.login(
        emailController.text,
        passwordController.text,
      );

      // Navigate to Dashboard when login is successful
      Get.offAllNamed(Routes.dashboard);
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception:', '').trim();
      Get.snackbar(
        'Login Failed',
        errorMessage.value ?? 'Invalid email or password',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final user = await _authRepository.signInWithGoogle();
      if (user != null) {
        Get.offAllNamed(Routes.dashboard);
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception:', '').trim();
      Get.snackbar(
        'Google Sign-In Failed',
        errorMessage.value ?? 'An error occurred during Google Sign-In',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void forgotPassword() {
    if (emailController.text.trim().isEmpty) {
      Get.snackbar(
        'Reset Password',
        'Please enter your email address to receive reset instructions.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF00A896),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    _authRepository.sendPasswordReset(emailController.text.trim());
    Get.snackbar(
      'Email Sent',
      'Password reset link sent to ${emailController.text.trim()}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF00A896),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  void goToRegister() {
    Get.toNamed(Routes.register);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

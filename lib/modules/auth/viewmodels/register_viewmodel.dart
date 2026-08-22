import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/repositories/auth_repository.dart';

enum PasswordStrength { weak, medium, strong }

class RegisterViewModel extends GetxController {
  final AuthRepository _authRepository;

  RegisterViewModel({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository();

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxBool agreeToTerms = true.obs;
  final RxBool isLoading = false.obs;
  final Rx<PasswordStrength> passwordStrength = PasswordStrength.medium.obs;

  @override
  void onInit() {
    super.onInit();
    passwordController.addListener(_calculatePasswordStrength);
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  void toggleTermsAgreement(bool? value) {
    agreeToTerms.value = value ?? false;
  }

  void _calculatePasswordStrength() {
    final pass = passwordController.text;
    if (pass.isEmpty) {
      passwordStrength.value = PasswordStrength.weak;
    } else if (pass.length < 6) {
      passwordStrength.value = PasswordStrength.weak;
    } else if (pass.length < 9) {
      passwordStrength.value = PasswordStrength.medium;
    } else {
      passwordStrength.value = PasswordStrength.strong;
    }
  }

  int get strengthBarsFilled {
    switch (passwordStrength.value) {
      case PasswordStrength.weak:
        return 1;
      case PasswordStrength.medium:
        return 2;
      case PasswordStrength.strong:
        return 3;
    }
  }

  String get strengthLabel {
    switch (passwordStrength.value) {
      case PasswordStrength.weak:
        return 'Weak';
      case PasswordStrength.medium:
        return 'Medium';
      case PasswordStrength.strong:
        return 'Strong';
    }
  }

  Color get strengthColor {
    switch (passwordStrength.value) {
      case PasswordStrength.weak:
        return const Color(0xFFEF4444);
      case PasswordStrength.medium:
        return const Color(0xFFF59E0B);
      case PasswordStrength.strong:
        return const Color(0xFF00A896);
    }
  }

  Future<void> createAccount() async {
    if (!formKey.currentState!.validate()) return;

    if (!agreeToTerms.value) {
      Get.snackbar(
        'Terms & Privacy',
        'Please accept the Terms of Service and Privacy Policy to continue.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFF59E0B),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    try {
      isLoading.value = true;

      await _authRepository.register(
        nameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
      );

      Get.offAllNamed(Routes.dashboard);
    } catch (e) {
      Get.snackbar(
        'Registration Failed',
        e.toString().replaceAll('Exception:', '').trim(),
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

  void goToLogin() {
    Get.back();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}

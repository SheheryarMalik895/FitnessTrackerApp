import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small settings kept on the device, needed before the user has signed in.
class AppPreferences {
  static const _onboardingSeenKey = 'onboarding_seen';
  static const _rememberMeKey = 'remember_me';

  static Future<bool> isOnboardingSeen() => _read(_onboardingSeenKey, false);

  static Future<void> setOnboardingSeen() => _write(_onboardingSeenKey, true);

  static Future<bool> isRememberMeEnabled() => _read(_rememberMeKey, true);

  static Future<void> setRememberMe(bool value) => _write(_rememberMeKey, value);

  static Future<bool> _read(String key, bool fallback) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(key) ?? fallback;
    } catch (e) {
      debugPrint('Could not read "$key": $e');
      return fallback;
    }
  }

  static Future<void> _write(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (e) {
      debugPrint('Could not save "$key": $e');
    }
  }
}

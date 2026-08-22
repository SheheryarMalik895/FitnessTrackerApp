import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette (Deep Teal & Mint theme from Figma)
  static const Color primary = Color(0xFF1EA896);
  static const Color primaryDark = Color(0xFF0C4B46);
  static const Color primaryDarker = Color(0xFF072C2A);
  static const Color primaryLight = Color(0xFF26BFA8);
  static const Color primaryAccent = Color(0xFF7ED1C8);
  
  // Secondary / Accent Colors
  static const Color accent = Color(0xFF2DD4BF);
  static const Color secondary = Color(0xFF14B8A6);
  static const Color highlight = Color(0xFFA7F3D0);

  // Backgrounds
  static const Color background = Color(0xFF081E1C);
  static const Color backgroundLight = Color(0xFF0F2E2B);
  static const Color surface = Color(0xFF133B37);
  static const Color surfaceElevated = Color(0xFF1A4C47);
  
  // Splash Gradient
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0D4B46),
      Color(0xFF0B3D39),
      Color(0xFF072725),
    ],
  );

  // Card & Container Gradients
  static const LinearGradient logoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF26C4AF),
      Color(0xFF168F7F),
    ],
  );

  // Text & Neutral Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF99E2DA);
  static const Color textMuted = Color(0xFF629B95);
  static const Color textDisabled = Color(0xFF4A726E);
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Borders & Dividers
  static const Color border = Color(0xFF1E524D);
  static const Color divider = Color(0xFF17423D);
}

class ThemeColors {
  static Color background(bool isDark) =>
      isDark ? const Color(0xFF071B19) : const Color(0xFFF8FAFC);

  static Color cardBg(bool isDark) =>
      isDark ? const Color(0xFF0E2E2A) : Colors.white;

  static Color cardElevated(bool isDark) =>
      isDark ? const Color(0xFF143F3A) : const Color(0xFFF1F5F9);

  static Color textPrimary(bool isDark) =>
      isDark ? Colors.white : const Color(0xFF0F172A);

  static Color textSecondary(bool isDark) =>
      isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B);

  static Color textMuted(bool isDark) =>
      isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8);

  static Color border(bool isDark) =>
      isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0);

  static Color divider(bool isDark) =>
      isDark ? const Color(0xFF133B36) : const Color(0xFFF1F5F9);

  static Color bottomNav(bool isDark) =>
      isDark ? const Color(0xFF0A2421) : Colors.white;
}

import 'package:flutter/material.dart';

class OnboardingItem {
  final String title;
  final String description;
  final Color bgGradientStart;
  final Color bgGradientEnd;
  final Color ringColor;
  final Color activeIndicatorColor;
  final int slideIndex;

  const OnboardingItem({
    required this.title,
    required this.description,
    required this.bgGradientStart,
    required this.bgGradientEnd,
    required this.ringColor,
    required this.activeIndicatorColor,
    required this.slideIndex,
  });
}

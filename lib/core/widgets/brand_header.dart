import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_logo.dart';

class BrandHeader extends StatelessWidget {
  final double iconSize;
  final double fontSize;

  const BrandHeader({
    super.key,
    this.iconSize = 30,
    this.fontSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppLogo(size: iconSize),
        const SizedBox(width: 8),
        Text(
          'FitTrack',
          style: GoogleFonts.plusJakartaSans(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0F172A),
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

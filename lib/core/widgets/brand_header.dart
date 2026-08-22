import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../modules/splash/views/splash_view.dart';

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
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF22BCA8),
                Color(0xFF148E80),
              ],
            ),
          ),
          child: Center(
            child: CustomPaint(
              size: Size(iconSize * 0.55, iconSize * 0.32),
              painter: PulseWavePainter(
                color: Colors.white,
                strokeWidth: 2.0,
              ),
            ),
          ),
        ),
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

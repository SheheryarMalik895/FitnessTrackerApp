import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/splash_viewmodel.dart';

class SplashView extends GetView<SplashViewModel> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0C413D),
              Color(0xFF0A3632),
              Color(0xFF072421),
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background Decorative Circles (Matching Figma layout)
            Positioned(
              top: -40,
              right: -50,
              child: Container(
                width: size.width * 0.75,
                height: size.width * 0.75,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF145851).withValues(alpha: 0.45),
                ),
              ),
            ),
            Positioned(
              top: 100,
              right: -100,
              child: Container(
                width: size.width * 0.65,
                height: size.width * 0.65,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF114C45).withValues(alpha: 0.3),
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              left: -50,
              child: Container(
                width: size.width * 0.8,
                height: size.width * 0.8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF114C45).withValues(alpha: 0.4),
                ),
              ),
            ),

            // Center Branding & Logo
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),

                // App Icon Container
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF22BCA8),
                        Color(0xFF148E80),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1EBBA7).withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    child: CustomPaint(
                      size: const Size(48, 28),
                      painter: PulseWavePainter(
                        color: Colors.white,
                        strokeWidth: 3.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // App Title
                Text(
                  'FitTrack',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 10),

                // Subtitle
                Text(
                  'YOUR FITNESS JOURNEY',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3.2,
                    color: const Color(0xFF82C8BE),
                  ),
                ),

                const SizedBox(height: 40),

                // Animated Dots Indicator
                Obx(() {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) {
                      final isActive = controller.activeDotIndex.value == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 8 : 6,
                        height: isActive ? 8 : 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive
                              ? const Color(0xFF2EE6CE)
                              : const Color(0xFF2EE6CE).withValues(alpha: 0.35),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF2EE6CE)
                                        .withValues(alpha: 0.6),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  )
                                ]
                              : null,
                        ),
                      );
                    }),
                  );
                }),

                const Spacer(flex: 3),

                // Bottom Tagline
                Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Text(
                    'Track · Improve · Achieve',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B9F98),
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter to reproduce the exact ECG Pulse / Heartbeat waveform from Figma
class PulseWavePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  PulseWavePainter({
    required this.color,
    this.strokeWidth = 3.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final h = size.height;
    final w = size.width;

    // Pulse waveform path: flat -> slight dip -> sharp peak -> deep drop -> rebound -> flat
    path.moveTo(0, h * 0.52);
    path.lineTo(w * 0.22, h * 0.52);
    path.lineTo(w * 0.34, h * 0.68);
    path.lineTo(w * 0.50, h * 0.12);
    path.lineTo(w * 0.66, h * 0.90);
    path.lineTo(w * 0.78, h * 0.40);
    path.lineTo(w * 0.88, h * 0.52);
    path.lineTo(w, h * 0.52);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

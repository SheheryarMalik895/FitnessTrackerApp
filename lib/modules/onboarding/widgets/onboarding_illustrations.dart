import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'floating_stat_badge.dart';

/// Screen 1 Illustration: Track Every Move
class TrackEveryMoveIllustration extends StatelessWidget {
  const TrackEveryMoveIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = math.min(constraints.maxWidth, constraints.maxHeight);
      return Center(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Concentric ripple rings
              ..._buildRippleRings(
                color: const Color(0xFF00A896),
                size: size,
              ),

              // Center Circular Disc
              Container(
                width: size * 0.38,
                height: size * 0.38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFA7F3E7),
                      Color(0xFF6DE1D0),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00A896).withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: CustomPaint(
                    size: Size(size * 0.18, size * 0.18),
                    painter: RunningFigurePainter(),
                  ),
                ),
              ),

              // Top-Right Floating Badge: Today's Steps 8,432
              Positioned(
                top: size * 0.10,
                right: size * 0.08,
                child: const FloatingStatBadge(
                  label: "Today's Steps",
                  value: "8,432",
                  valueColor: Color(0xFF00897B),
                ),
              ),

              // Bottom-Left Floating Badge: Calories 342 kcal
              Positioned(
                bottom: size * 0.14,
                left: size * 0.08,
                child: const FloatingStatBadge(
                  label: "Calories",
                  value: "342 kcal",
                  valueColor: Color(0xFFFF6D00),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

/// Screen 2 Illustration: Visualize Progress
class VisualizeProgressIllustration extends StatelessWidget {
  const VisualizeProgressIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = math.min(constraints.maxWidth, constraints.maxHeight);
      return Center(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Concentric ripple rings
              ..._buildRippleRings(
                color: const Color(0xFF00A896),
                size: size,
              ),

              // Center Circular Disc with Chart Icon
              Container(
                width: size * 0.38,
                height: size * 0.38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFA7F3E7),
                      Color(0xFF73E4D4),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00A896).withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: size * 0.20,
                    height: size * 0.20,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E8FF).withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: CustomPaint(
                      painter: AnalyticsChartPainter(),
                    ),
                  ),
                ),
              ),

              // Top-Left Floating Badge: This Week +23%
              Positioned(
                top: size * 0.10,
                left: size * 0.08,
                child: const FloatingStatBadge(
                  label: "This Week",
                  value: "+23%",
                  valueColor: Color(0xFF00897B),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

/// Screen 3 Illustration: Reach Your Goals
class ReachGoalsIllustration extends StatelessWidget {
  const ReachGoalsIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = math.min(constraints.maxWidth, constraints.maxHeight);
      return Center(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Concentric ripple rings in peach/warm orange
              ..._buildRippleRings(
                color: const Color(0xFFFF8A65),
                size: size,
              ),

              // Center Target Disc
              Container(
                width: size * 0.38,
                height: size * 0.38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFE0B2),
                      Color(0xFFFFCC80),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF8A65).withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: CustomPaint(
                    size: Size(size * 0.22, size * 0.22),
                    painter: TargetBullseyePainter(),
                  ),
                ),
              ),

              // Bottom-Right Floating Badge: Goal 87%
              Positioned(
                bottom: size * 0.14,
                right: size * 0.08,
                child: const FloatingStatBadge(
                  label: "Goal",
                  value: "87%",
                  valueColor: Color(0xFFFF6D00),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

List<Widget> _buildRippleRings({required Color color, required double size}) {
  return [
    Container(
      width: size * 0.92,
      height: size * 0.92,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: 0.10),
          width: 1.5,
        ),
      ),
    ),
    Container(
      width: size * 0.72,
      height: size * 0.72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: 0.16),
          width: 1.5,
        ),
      ),
    ),
    Container(
      width: size * 0.54,
      height: size * 0.54,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: 0.24),
          width: 1.5,
        ),
      ),
    ),
  ];
}

/// Painter for runner figure in Slide 1
class RunningFigurePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bodyPaint = Paint()
      ..color = const Color(0xFFFFB300)
      ..style = PaintingStyle.fill;

    final shortsPaint = Paint()
      ..color = const Color(0xFF7C4DFF)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Head
    canvas.drawCircle(Offset(w * 0.55, h * 0.20), w * 0.14, bodyPaint);

    // Torso (Angled running forward)
    final torsoPath = Path()
      ..moveTo(w * 0.45, h * 0.35)
      ..lineTo(w * 0.65, h * 0.35)
      ..lineTo(w * 0.60, h * 0.62)
      ..lineTo(w * 0.40, h * 0.62)
      ..close();
    canvas.drawPath(torsoPath, bodyPaint);

    // Shorts
    final shortsPath = Path()
      ..moveTo(w * 0.38, h * 0.62)
      ..lineTo(w * 0.62, h * 0.62)
      ..lineTo(w * 0.58, h * 0.75)
      ..lineTo(w * 0.34, h * 0.75)
      ..close();
    canvas.drawPath(shortsPath, shortsPaint);

    // Running Arms & Legs lines
    final limbPaint = Paint()
      ..color = const Color(0xFFFFB300)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Back leg extended behind
    final backLeg = Path()
      ..moveTo(w * 0.40, h * 0.72)
      ..lineTo(w * 0.20, h * 0.85)
      ..lineTo(w * 0.12, h * 0.82);
    canvas.drawPath(backLeg, limbPaint);

    // Front leg bent forward
    final frontLeg = Path()
      ..moveTo(w * 0.55, h * 0.72)
      ..lineTo(w * 0.75, h * 0.82)
      ..lineTo(w * 0.72, h * 0.96);
    canvas.drawPath(frontLeg, limbPaint);

    // Left arm back
    final backArm = Path()
      ..moveTo(w * 0.48, h * 0.42)
      ..lineTo(w * 0.30, h * 0.52);
    canvas.drawPath(backArm, limbPaint);

    // Right arm forward bent
    final frontArm = Path()
      ..moveTo(w * 0.62, h * 0.42)
      ..lineTo(w * 0.78, h * 0.46)
      ..lineTo(w * 0.84, h * 0.36);
    canvas.drawPath(frontArm, limbPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Painter for Analytics Chart in Slide 2
class AnalyticsChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFFE2D9F3)
      ..strokeWidth = 1.0;

    canvas.drawLine(Offset(0, h * 0.33), Offset(w, h * 0.33), gridPaint);
    canvas.drawLine(Offset(0, h * 0.66), Offset(w, h * 0.66), gridPaint);
    canvas.drawLine(Offset(w * 0.33, 0), Offset(w * 0.33, h), gridPaint);
    canvas.drawLine(Offset(w * 0.66, 0), Offset(w * 0.66, h), gridPaint);

    // Ascending Blue Trendline
    final linePaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(w * 0.15, h * 0.82)
      ..lineTo(w * 0.45, h * 0.55)
      ..lineTo(w * 0.65, h * 0.65)
      ..lineTo(w * 0.88, h * 0.22);

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Painter for Target Bullseye with Arrows in Slide 3
class TargetBullseyePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.48, size.height * 0.52);
    final radius = size.width * 0.42;

    // Outer Red ring
    final redPaint = Paint()
      ..color = const Color(0xFFFF5252)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, redPaint);

    // Inner White ring
    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.72, whitePaint);

    // Middle Red ring
    canvas.drawCircle(center, radius * 0.48, redPaint);

    // Center White dot
    canvas.drawCircle(center, radius * 0.24, whitePaint);

    // Bullseye center red dot
    canvas.drawCircle(center, radius * 0.12, redPaint);

    // 2 Cyan/Blue Darts hitting the target
    final dartPaint = Paint()
      ..color = const Color(0xFF00B0FF)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // Dart 1
    canvas.drawLine(center, Offset(center.dx + radius * 0.6, center.dy - radius * 0.6), dartPaint);
    // Dart 2
    canvas.drawLine(
      Offset(center.dx + 4, center.dy + 4),
      Offset(center.dx + radius * 0.7, center.dy - radius * 0.4),
      dartPaint,
    );

    // Dart fletching / feathers
    final fletchPaint = Paint()
      ..color = const Color(0xFF00E5FF)
      ..style = PaintingStyle.fill;

    final fletch1 = Path()
      ..moveTo(center.dx + radius * 0.6, center.dy - radius * 0.6)
      ..lineTo(center.dx + radius * 0.8, center.dy - radius * 0.75)
      ..lineTo(center.dx + radius * 0.75, center.dy - radius * 0.55)
      ..close();
    canvas.drawPath(fletch1, fletchPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

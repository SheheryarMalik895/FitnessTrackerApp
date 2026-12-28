import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../data/models/daily_goal_model.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class DailyGoalCard extends StatelessWidget {
  final DailyGoalModel goal;

  const DailyGoalCard({
    super.key,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final DashboardViewModel viewModel = Get.find<DashboardViewModel>();

    return Obx(() {
      final isDark = viewModel.isDarkMode.value;
      final numberFormatter = NumberFormat('#,###');
      final formattedSteps = numberFormatter.format(goal.currentSteps);
      final formattedTarget = numberFormatter.format(goal.targetSteps);
      final formattedRemaining = numberFormatter.format(goal.stepsRemaining);
      final percent = goal.completionPercentInt;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF10332F) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.2)
                  : const Color(0xFF0F172A).withValues(alpha: 0.04),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DAILY GOAL',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        formattedSteps,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'of $formattedTarget steps',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Linear Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: goal.completionPercentage,
                      minHeight: 6,
                      backgroundColor: isDark
                          ? const Color(0xFF163E39)
                          : const Color(0xFFE2F4F2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF00A896),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    goal.stepsRemaining == 0
                        ? 'Goal reached 🎉'
                        : '$percent% complete · $formattedRemaining left',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF00A896),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Right Circular Ring
            SizedBox(
              width: 82,
              height: 82,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 82,
                    height: 82,
                    child: CircularProgressIndicator(
                      value: goal.completionPercentage,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      backgroundColor: isDark
                          ? const Color(0xFF163E39)
                          : const Color(0xFFE2F4F2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF00A896),
                      ),
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF00A896),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

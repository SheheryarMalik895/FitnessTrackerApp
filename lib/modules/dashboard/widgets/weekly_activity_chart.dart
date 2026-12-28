import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class WeeklyActivityChart extends StatelessWidget {
  final Map<String, int> weeklySteps;
  final String? activeDay;
  final VoidCallback? onSeeAll;

  const WeeklyActivityChart({
    super.key,
    required this.weeklySteps,
    this.activeDay,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final DashboardViewModel viewModel = Get.find<DashboardViewModel>();
    final currentDay = activeDay ?? DateFormat('EEE').format(DateTime.now());

    return Obx(() {
      final isDark = viewModel.isDarkMode.value;
      final totalSteps = weeklySteps.values.fold(0, (sum, val) => sum + val);
      final formattedTotal = NumberFormat('#,###').format(totalSteps);

      // Find maximum step count for proportional bar heights
      final maxSteps = weeklySteps.values.fold(10000, (max, val) => val > max ? val : max);

      final daysOrder = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Activity',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'This week · $formattedTotal steps total',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                )),
                InkWell(
                  onTap: onSeeAll,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'See all',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF00A896),
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: Color(0xFF00A896),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // 7 Day Bars Row
            SizedBox(
              height: 110,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: daysOrder.map((day) {
                  final steps = weeklySteps[day] ?? 0;
                  final isSelected = day == currentDay;
                  // Ratio calculation min 0.12, max 1.0
                  final double heightRatio = maxSteps > 0
                      ? (steps / maxSteps).clamp(0.12, 1.0)
                      : 0.12;

                  return _DayBar(
                    day: day,
                    heightRatio: heightRatio,
                    isSelected: isSelected,
                    steps: steps,
                    isDark: isDark,
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _DayBar extends StatelessWidget {
  final String day;
  final double heightRatio;
  final bool isSelected;
  final int steps;
  final bool isDark;

  const _DayBar({
    required this.day,
    required this.heightRatio,
    required this.isSelected,
    required this.steps,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    const double maxBarHeight = 80.0;
    final barHeight = maxBarHeight * heightRatio;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Bar
        Tooltip(
          message: '$day: ${NumberFormat('#,###').format(steps)} steps',
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            width: 32,
            height: barHeight,
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF00A896)
                  : isDark
                      ? const Color(0xFF1B4E47)
                      : const Color(0xFFBFEAE5),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Day Label
        Text(
          day,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? isDark
                    ? Colors.white
                    : const Color(0xFF0F172A)
                : isDark
                    ? const Color(0xFF5B8A84)
                    : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }
}

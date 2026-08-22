import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class StatCardsRow extends StatelessWidget {
  final int calories;
  final int durationMinutes;
  final int workouts;

  const StatCardsRow({
    super.key,
    required this.calories,
    required this.durationMinutes,
    required this.workouts,
  });

  @override
  Widget build(BuildContext context) {
    final DashboardViewModel viewModel = Get.find<DashboardViewModel>();

    return Obx(() {
      final isDark = viewModel.isDarkMode.value;

      return Row(
        children: [
          // Calories Card
          Expanded(
            child: _StatCard(
              icon: Icons.local_fire_department_rounded,
              iconColor: const Color(0xFFFF7A00),
              iconBgColor: isDark ? const Color(0xFF382312) : const Color(0xFFFFF4EB),
              value: '$calories',
              unit: 'kcal burned',
              unitColor: const Color(0xFFFF7A00),
              category: 'Calories',
              isDark: isDark,
            ),
          ),
          const SizedBox(width: 12),
          // Duration Card
          Expanded(
            child: _StatCard(
              icon: Icons.timer_outlined,
              iconColor: const Color(0xFF00A896),
              iconBgColor: isDark ? const Color(0xFF133B36) : const Color(0xFFE8F7F7),
              value: '$durationMinutes',
              unit: 'min today',
              unitColor: const Color(0xFF00A896),
              category: 'Duration',
              isDark: isDark,
            ),
          ),
          const SizedBox(width: 12),
          // Workouts Card
          Expanded(
            child: _StatCard(
              icon: Icons.fitness_center_rounded,
              iconColor: const Color(0xFFA855F7),
              iconBgColor: isDark ? const Color(0xFF2E1A47) : const Color(0xFFF5EEFD),
              value: '$workouts',
              unit: 'sessions',
              unitColor: const Color(0xFFA855F7),
              category: 'Workouts',
              isDark: isDark,
            ),
          ),
        ],
      );
    });
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String value;
  final String unit;
  final Color unitColor;
  final String category;
  final bool isDark;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.value,
    required this.unit,
    required this.unitColor,
    required this.category,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10332F) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.2)
                : const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Container
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 20,
              color: iconColor,
            ),
          ),
          const SizedBox(height: 12),
          // Value
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          // Unit
          Text(
            unit,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: unitColor,
            ),
          ),
          const SizedBox(height: 4),
          // Category
          Text(
            category,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/models/activity_model.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class ActivityHistoryTabView extends StatefulWidget {
  const ActivityHistoryTabView({super.key});

  @override
  State<ActivityHistoryTabView> createState() => _ActivityHistoryTabViewState();
}

class _ActivityHistoryTabViewState extends State<ActivityHistoryTabView> {
  final DashboardViewModel _viewModel = Get.find<DashboardViewModel>();
  String _selectedFilter = 'All';

  final List<String> _categories = [
    'All',
    'Running',
    'Cycling',
    'Strength',
    'Yoga',
    'Walking',
    'HIIT',
    'Swimming',
    'Jump Rope',
  ];

  bool _matchesFilter(ActivityModel activity, String filter) {
    if (filter == 'All') return true;
    switch (filter) {
      case 'Running':
        return activity.type == ActivityType.running;
      case 'Cycling':
        return activity.type == ActivityType.cycling;
      case 'Strength':
        return activity.type == ActivityType.gym;
      case 'Yoga':
        return activity.type == ActivityType.yoga;
      case 'Walking':
        return activity.type == ActivityType.walking;
      case 'HIIT':
        return activity.type == ActivityType.hiit;
      case 'Swimming':
        return activity.type == ActivityType.swimming;
      case 'Jump Rope':
        return activity.type == ActivityType.jumpRope;
      default:
        return true;
    }
  }

  Future<bool> _confirmDelete(ActivityModel activity, bool isDark) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF0C2421) : Colors.white,
        title: Text(
          'Delete workout?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        content: Text(
          '${activity.title} (${activity.durationMinutes} min, '
          '${activity.caloriesBurned} kcal) will be removed from your history.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFEF4444)),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = _viewModel.isDarkMode.value;
      final allActivities = _viewModel.recentActivities;
      final filteredActivities = allActivities
          .where((act) => _matchesFilter(act, _selectedFilter))
          .toList();

      // Calculate totals
      final totalCalories = allActivities.fold<int>(
        0,
        (sum, item) => sum + item.caloriesBurned,
      );
      final totalMinutes = allActivities.fold<int>(
        0,
        (sum, item) => sum + item.durationMinutes,
      );
      final totalWorkouts = allActivities.length;

      return RefreshIndicator(
        onRefresh: () => _viewModel.loadDashboardData(),
        color: const Color(0xFF00A896),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.only(
            left: 20,
            right: 20,
            top: 8,
            bottom: 100, // Space for bottom navigation & FAB
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen Title Header
              Text(
                'Activity History',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Swipe a workout to the left to delete it',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 18),

              // Top 3 Summary Cards
              Row(
                children: [
                  // Calories Card
                  Expanded(
                    child: _HistorySummaryCard(
                      value: '$totalCalories',
                      unit: 'kcal',
                      valueColor: const Color(0xFFFF7A00),
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Duration Card
                  Expanded(
                    child: _HistorySummaryCard(
                      value: '$totalMinutes',
                      unit: 'min',
                      valueColor: const Color(0xFF00A896),
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Workouts Card
                  Expanded(
                    child: _HistorySummaryCard(
                      value: '$totalWorkouts',
                      unit: 'workouts',
                      valueColor: const Color(0xFFA855F7),
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Filter Category Chips (Horizontal scrollable)
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = _selectedFilter == category;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedFilter = category;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF00A896)
                              : isDark
                                  ? const Color(0xFF10332F)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF00A896)
                                : isDark
                                    ? const Color(0xFF1B4E47)
                                    : const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF00A896)
                                        .withValues(alpha: 0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            category,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : isDark
                                      ? const Color(0xFF99E2DA)
                                      : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),

              // Activity Cards List
              if (filteredActivities.isEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 20),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 36,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF10332F) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.fitness_center_rounded,
                        size: 44,
                        color: isDark ? const Color(0xFF5B8A84) : const Color(0xFFCBD5E1),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _selectedFilter == 'All'
                            ? 'No workouts yet'
                            : 'No $_selectedFilter workouts found',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap the "+" button below to add one!',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredActivities.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final activity = filteredActivities[index];
                    return Dismissible(
                      key: ValueKey(activity.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) => _confirmDelete(activity, isDark),
                      onDismissed: (_) => _viewModel.deleteActivity(activity),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 22),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.white,
                        ),
                      ),
                      child: _HistoryActivityCard(
                        activity: activity,
                        isDark: isDark,
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      );
    });
  }
}

class _HistorySummaryCard extends StatelessWidget {
  final String value;
  final String unit;
  final Color valueColor;
  final bool isDark;

  const _HistorySummaryCard({
    required this.value,
    required this.unit,
    required this.valueColor,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10332F) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.2)
                : const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            unit,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryActivityCard extends StatelessWidget {
  final ActivityModel activity;
  final bool isDark;

  const _HistoryActivityCard({
    required this.activity,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10332F) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.2)
                : const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left Icon Badge
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF143F3A) : activity.iconBackgroundColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              activity.icon,
              color: activity.iconColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),

          // Center Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  activity.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),

                // Date & Time
                Text(
                  activity.relativeTimeAgo,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 4),

                // Metrics Row (Duration, Distance, Steps)
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Duration
                    _MetricBadge(
                      icon: Icons.timer_outlined,
                      label: '${activity.durationMinutes} min',
                      isDark: isDark,
                    ),

                    // Distance (if available)
                    if (activity.distanceKm != null &&
                        activity.distanceKm! > 0)
                      _MetricBadge(
                        icon: Icons.navigation_rounded,
                        label: '${activity.distanceKm!.toStringAsFixed(1)} km',
                        isDark: isDark,
                      ),

                    // Steps (if available)
                    if (activity.steps != null && activity.steps! > 0)
                      _MetricBadge(
                        icon: Icons.directions_walk_rounded,
                        label: _formatSteps(activity.steps!),
                        isDark: isDark,
                      ),
                  ],
                ),
                if (activity.notes != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    activity.notes!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Right Calories
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${activity.caloriesBurned}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFFF7A00),
                ),
              ),
              Text(
                'kcal',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatSteps(int steps) {
    if (steps >= 1000) {
      final formatted = (steps / 1000).toStringAsFixed(1);
      return '${formatted.endsWith('.0') ? (steps / 1000).toInt() : formatted}k steps';
    }
    return '$steps steps';
  }
}

class _MetricBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;

  const _MetricBadge({
    required this.icon,
    required this.label,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 13,
          color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }
}

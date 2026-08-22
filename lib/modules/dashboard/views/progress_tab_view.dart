import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class ProgressTabView extends StatefulWidget {
  const ProgressTabView({super.key});

  @override
  State<ProgressTabView> createState() => _ProgressTabViewState();
}

class _ProgressTabViewState extends State<ProgressTabView> {
  final DashboardViewModel _viewModel = Get.find<DashboardViewModel>();
  String _timeRange = 'Week'; // 'Week' or 'Month'
  String _selectedMetric = 'Steps'; // 'Steps', 'Calories', 'Duration'
  late int _selectedBarIndex;

  int _getCurrentWeekDayIndex() => DateTime.now().weekday - 1;

  int _getCurrentMonthWeekIndex() {
    final day = DateTime.now().day;
    return ((day - 1) ~/ 7).clamp(0, 3);
  }

  @override
  void initState() {
    super.initState();
    _selectedBarIndex = _getCurrentWeekDayIndex();
  }

  final List<String> _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = _viewModel.isDarkMode.value;
      final goal = _viewModel.dailyGoal.value;
      final activities = _viewModel.recentActivities;

      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final mondayThisWeek = todayStart.subtract(Duration(days: now.weekday - 1));
      final sundayThisWeek = mondayThisWeek.add(const Duration(days: 6));
      final nextMonday = mondayThisWeek.add(const Duration(days: 7));

      final firstDayOfMonth = DateTime(now.year, now.month, 1);
      final lastDayOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

      final weekActivities = activities.where((a) {
        final local = a.timestamp.toLocal();
        return !local.isBefore(mondayThisWeek) && local.isBefore(nextMonday);
      }).toList();

      final monthActivities = activities.where((a) {
        final local = a.timestamp.toLocal();
        return !local.isBefore(firstDayOfMonth) && !local.isAfter(lastDayOfMonth);
      }).toList();

      // Aggregate totals based on _timeRange (Week vs Month)
      final int totalOverviewSteps;
      final int totalOverviewCalories;
      final int totalOverviewDuration;

      if (_timeRange == 'Week') {
        final actSteps = weekActivities.fold(0, (sum, a) => sum + (a.steps ?? 0));
        totalOverviewSteps = goal.totalWeeklySteps > 0 ? goal.totalWeeklySteps : actSteps;

        final actCal = weekActivities.fold(0, (sum, a) => sum + a.caloriesBurned);
        totalOverviewCalories = goal.totalWeeklyCalories > 0 ? goal.totalWeeklyCalories : actCal;

        final actDur = weekActivities.fold(0, (sum, a) => sum + a.durationMinutes);
        totalOverviewDuration = goal.totalWeeklyDuration > 0 ? goal.totalWeeklyDuration : actDur;
      } else {
        final actSteps = monthActivities.fold(0, (sum, a) => sum + (a.steps ?? 0));
        totalOverviewSteps = goal.totalMonthlySteps > 0 ? goal.totalMonthlySteps : actSteps;

        final actCal = monthActivities.fold(0, (sum, a) => sum + a.caloriesBurned);
        totalOverviewCalories = goal.totalMonthlyCalories > 0 ? goal.totalMonthlyCalories : actCal;

        final actDur = monthActivities.fold(0, (sum, a) => sum + a.durationMinutes);
        totalOverviewDuration = goal.totalMonthlyDuration > 0 ? goal.totalMonthlyDuration : actDur;
      }

      final double stepsTargetTotal = (_timeRange == 'Week'
              ? (goal.targetSteps * 7)
              : (goal.targetSteps * 30))
          .toDouble();
      final double calTargetTotal = (_timeRange == 'Week'
              ? (goal.targetCalories * 7)
              : (goal.targetCalories * 30))
          .toDouble();
      final double durTargetTotal = (_timeRange == 'Week'
              ? (goal.targetDurationMinutes * 7)
              : (goal.targetDurationMinutes * 30))
          .toDouble();

      final double stepsPercent = stepsTargetTotal > 0
          ? (totalOverviewSteps / stepsTargetTotal).clamp(0.0, 1.0)
          : 0.0;
      final double caloriesPercent = calTargetTotal > 0
          ? (totalOverviewCalories / calTargetTotal).clamp(0.0, 1.0)
          : 0.0;
      final double durationPercent = durTargetTotal > 0
          ? (totalOverviewDuration / durTargetTotal).clamp(0.0, 1.0)
          : 0.0;

      // Dynamic chart labels & data based on _timeRange & _selectedMetric
      List<String> chartLabels;
      List<double> chartData;

      if (_timeRange == 'Week') {
        chartLabels = _weekDays;
        if (_selectedMetric == 'Steps') {
          chartData = _weekDays.map((d) {
            final dayActs = weekActivities.where((a) => DateFormat('EEE').format(a.timestamp.toLocal()) == d);
            final actSteps = dayActs.fold<double>(0.0, (s, a) => s + (a.steps ?? 0));
            final goalSteps = (goal.weeklySteps[d] ?? 0).toDouble();
            return goalSteps > 0 ? goalSteps : actSteps;
          }).toList();
        } else if (_selectedMetric == 'Calories') {
          chartData = _weekDays.map((d) {
            final dayActs = weekActivities.where((a) => DateFormat('EEE').format(a.timestamp.toLocal()) == d);
            final actCal = dayActs.fold<double>(0.0, (s, a) => s + a.caloriesBurned);
            final goalCal = (goal.weeklyCalories[d] ?? 0).toDouble();
            return goalCal > 0 ? goalCal : actCal;
          }).toList();
        } else {
          chartData = _weekDays.map((d) {
            final dayActs = weekActivities.where((a) => DateFormat('EEE').format(a.timestamp.toLocal()) == d);
            final actDur = dayActs.fold<double>(0.0, (s, a) => s + a.durationMinutes);
            final goalDur = (goal.weeklyDuration[d] ?? 0).toDouble();
            return goalDur > 0 ? goalDur : actDur;
          }).toList();
        }
      } else {
        // 4 Weeks of the current month
        chartLabels = ['W1', 'W2', 'W3', 'W4'];
        chartData = List.generate(4, (weekIdx) {
          final weekKey = 'W${weekIdx + 1}';
          final startDay = weekIdx * 7 + 1;
          final endDay = weekIdx == 3 ? lastDayOfMonth.day : (weekIdx + 1) * 7;
          final acts = monthActivities.where((a) {
            final d = a.timestamp.toLocal().day;
            return d >= startDay && d <= endDay;
          });

          if (_selectedMetric == 'Steps') {
            final actSteps = acts.fold<double>(0.0, (sum, a) => sum + (a.steps ?? 0));
            final goalSteps = (goal.monthlySteps[weekKey] ?? 0).toDouble();
            return goalSteps > 0 ? goalSteps : actSteps;
          } else if (_selectedMetric == 'Calories') {
            final actCal = acts.fold<double>(0.0, (sum, a) => sum + a.caloriesBurned);
            final goalCal = (goal.monthlyCalories[weekKey] ?? 0).toDouble();
            return goalCal > 0 ? goalCal : actCal;
          } else {
            final actDur = acts.fold<double>(0.0, (sum, a) => sum + a.durationMinutes);
            final goalDur = (goal.monthlyDuration[weekKey] ?? 0).toDouble();
            return goalDur > 0 ? goalDur : actDur;
          }
        });
      }

      // Calorie Trend 7-day data (Mon - Sun)
      final calorieTrend = _weekDays.map((d) {
        final dayActs = weekActivities.where((a) => DateFormat('EEE').format(a.timestamp.toLocal()) == d);
        return dayActs.fold<double>(0.0, (s, a) => s + a.caloriesBurned);
      }).toList();

      final overviewTitle = _timeRange == 'Week' ? 'This Week Overview' : 'This Month Overview';
      final dateRangeStr = _timeRange == 'Week'
          ? '${DateFormat('MMM d').format(mondayThisWeek)} - ${DateFormat('MMM d, yyyy').format(sundayThisWeek)}'
          : DateFormat('MMMM yyyy').format(now);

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
            bottom: 100,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header with Title & Week/Month Pill Switcher
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Progress',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Track your fitness growth',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),

                  // Week / Month Toggle Pills
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF10332F) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _RangePill(
                          label: 'Week',
                          isSelected: _timeRange == 'Week',
                          isDark: isDark,
                          onTap: () => setState(() {
                            _timeRange = 'Week';
                            _selectedBarIndex = _getCurrentWeekDayIndex();
                          }),
                        ),
                        _RangePill(
                          label: 'Month',
                          isSelected: _timeRange == 'Month',
                          isDark: isDark,
                          onTap: () => setState(() {
                            _timeRange = 'Month';
                            _selectedBarIndex = _getCurrentMonthWeekIndex();
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. Overview Card (3 Circular Progress Rings)
              _ThisWeekOverviewCard(
                title: overviewTitle,
                dateRange: dateRangeStr,
                stepsPercent: stepsPercent,
                stepsValue: totalOverviewSteps > 0 ? '$totalOverviewSteps' : '0',
                caloriesPercent: caloriesPercent,
                caloriesValue: totalOverviewCalories > 0 ? '$totalOverviewCalories' : '0',
                durationPercent: durationPercent,
                durationValue: '$totalOverviewDuration min',
                isDark: isDark,
              ),
              const SizedBox(height: 18),

              // 3. Metric Selector Chips (Steps, Calories, Duration)
              Row(
                children: [
                  _MetricChip(
                    label: 'Steps',
                    icon: Icons.directions_walk_rounded,
                    activeColor: const Color(0xFF00A896),
                    isSelected: _selectedMetric == 'Steps',
                    isDark: isDark,
                    onTap: () => setState(() => _selectedMetric = 'Steps'),
                  ),
                  const SizedBox(width: 8),
                  _MetricChip(
                    label: 'Calories',
                    icon: Icons.local_fire_department_rounded,
                    activeColor: const Color(0xFFFF7A00),
                    isSelected: _selectedMetric == 'Calories',
                    isDark: isDark,
                    onTap: () => setState(() => _selectedMetric = 'Calories'),
                  ),
                  const SizedBox(width: 8),
                  _MetricChip(
                    label: 'Duration',
                    icon: Icons.timer_outlined,
                    activeColor: const Color(0xFF0284C7),
                    isSelected: _selectedMetric == 'Duration',
                    isDark: isDark,
                    onTap: () => setState(() => _selectedMetric = 'Duration'),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 4. Interactive Bar Chart Card (Dynamic to Metric & Time Range)
              _WeeklyBarChartCard(
                metricName: _selectedMetric,
                timeRange: _timeRange,
                days: chartLabels,
                data: chartData,
                selectedIndex: _selectedBarIndex.clamp(0, chartLabels.isEmpty ? 0 : chartLabels.length - 1),
                isDark: isDark,
                onBarTap: (index) => setState(() => _selectedBarIndex = index),
              ),
              const SizedBox(height: 16),

              // 5. Calorie Trend Spline / Wave Chart Card
              _CalorieTrendChartCard(
                days: _weekDays,
                data: calorieTrend,
                isDark: isDark,
              ),
              const SizedBox(height: 16),

              // 6. Goal Progress Card (Linear Horizontal Progress Bars)
              _GoalProgressCard(
                currentSteps: goal.currentSteps,
                targetSteps: goal.targetSteps,
                currentCalories: goal.caloriesBurned,
                targetCalories: goal.targetCalories,
                currentDuration: goal.activeDurationMinutes,
                targetDuration: goal.targetDurationMinutes,
                isDark: isDark,
              ),
              const SizedBox(height: 20),

              // 7. Achievements Section (Calculated dynamically from real Firestore workouts)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Achievements',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    '${[
                      activities.isNotEmpty,
                      totalOverviewCalories >= 1000,
                      totalOverviewDuration >= 100,
                      totalOverviewSteps >= 10000,
                      activities.length >= 5,
                    ].where((bool d) => d).length}/5 Unlocked',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF00A896),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Achievement 1: First Workout Logged
              _AchievementTile(
                icon: Icons.flag_rounded,
                iconColor: const Color(0xFF00A896),
                bgColor: isDark ? const Color(0xFF133B36) : const Color(0xFFE6F7F5),
                title: 'First Sweat',
                subtitle: 'Log your first workout session',
                progress: activities.isNotEmpty ? 1.0 : 0.0,
                progressLabel: activities.isNotEmpty ? '1 / 1 workout' : '0 / 1 workout',
                isCompleted: activities.isNotEmpty,
                isDark: isDark,
              ),
              const SizedBox(height: 10),

              // Achievement 2: 1,000 kcal Burned
              _AchievementTile(
                icon: Icons.local_fire_department_rounded,
                iconColor: const Color(0xFFFF7A00),
                bgColor: isDark ? const Color(0xFF382312) : const Color(0xFFFFF4EB),
                title: 'Calorie Crusher',
                subtitle: 'Burn 1,000 total calories',
                progress: (totalOverviewCalories / 1000.0).clamp(0.0, 1.0),
                progressLabel: '$totalOverviewCalories / 1,000 kcal',
                isCompleted: totalOverviewCalories >= 1000,
                isDark: isDark,
              ),
              const SizedBox(height: 10),

              // Achievement 3: 100 Active Minutes
              _AchievementTile(
                icon: Icons.timer_outlined,
                iconColor: const Color(0xFF0284C7),
                bgColor: isDark ? const Color(0xFF10334C) : const Color(0xFFE0F2FE),
                title: 'Century Club',
                subtitle: 'Log 100 total active minutes',
                progress: (totalOverviewDuration / 100.0).clamp(0.0, 1.0),
                progressLabel: '$totalOverviewDuration / 100 min',
                isCompleted: totalOverviewDuration >= 100,
                isDark: isDark,
              ),
              const SizedBox(height: 10),

              // Achievement 4: 10K Steps
              _AchievementTile(
                icon: Icons.directions_walk_rounded,
                iconColor: const Color(0xFF10B981),
                bgColor: isDark ? const Color(0xFF12382B) : const Color(0xFFD1FAE5),
                title: 'Step Champion',
                subtitle: 'Reach 10,000 total steps',
                progress: (totalOverviewSteps / 10000.0).clamp(0.0, 1.0),
                progressLabel: '$totalOverviewSteps / 10,000 steps',
                isCompleted: totalOverviewSteps >= 10000,
                isDark: isDark,
              ),
              const SizedBox(height: 10),

              // Achievement 5: Workout Warrior (5 Sessions)
              _AchievementTile(
                icon: Icons.bolt_rounded,
                iconColor: const Color(0xFFA855F7),
                bgColor: isDark ? const Color(0xFF2E1A47) : const Color(0xFFF3E8FF),
                title: 'Workout Warrior',
                subtitle: 'Complete 5 workout sessions',
                progress: (activities.length / 5.0).clamp(0.0, 1.0),
                progressLabel: '${activities.length} / 5 sessions',
                isCompleted: activities.length >= 5,
                isDark: isDark,
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _RangePill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _RangePill({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00A896) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? Colors.white
                : isDark
                    ? const Color(0xFF99E2DA)
                    : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color activeColor;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _MetricChip({
    required this.label,
    required this.icon,
    required this.activeColor,
    required this.isSelected,
    required this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor
              : isDark
                  ? const Color(0xFF10332F)
                  : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? activeColor
                : isDark
                    ? const Color(0xFF1B4E47)
                    : const Color(0xFFE2E8F0),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected
                  ? Colors.white
                  : isDark
                      ? const Color(0xFF99E2DA)
                      : const Color(0xFF64748B),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : isDark
                        ? const Color(0xFF99E2DA)
                        : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThisWeekOverviewCard extends StatelessWidget {
  final String title;
  final String dateRange;
  final double stepsPercent;
  final String stepsValue;
  final double caloriesPercent;
  final String caloriesValue;
  final double durationPercent;
  final String durationValue;
  final bool isDark;

  const _ThisWeekOverviewCard({
    this.title = 'This Week Overview',
    required this.dateRange,
    required this.stepsPercent,
    required this.stepsValue,
    required this.caloriesPercent,
    required this.caloriesValue,
    required this.durationPercent,
    required this.durationValue,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10332F) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.2)
                : const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            dateRange,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 18),

          // 3 Circular Rings Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _CircularStat(
                percent: stepsPercent,
                percentText: '${(stepsPercent * 100).toInt()}%',
                ringColor: const Color(0xFF00A896),
                trackColor: isDark ? const Color(0xFF163E39) : const Color(0xFFE6F7F5),
                value: stepsValue,
                label: 'Steps',
                isDark: isDark,
              ),
              _CircularStat(
                percent: caloriesPercent,
                percentText: '${(caloriesPercent * 100).toInt()}%',
                ringColor: const Color(0xFFFF7A00),
                trackColor: isDark ? const Color(0xFF382312) : const Color(0xFFFFF4EB),
                value: caloriesValue,
                label: 'Calories',
                isDark: isDark,
              ),
              _CircularStat(
                percent: durationPercent,
                percentText: '${(durationPercent * 100).toInt()}%',
                ringColor: const Color(0xFF0284C7),
                trackColor: isDark ? const Color(0xFF10344C) : const Color(0xFFE0F2FE),
                value: durationValue,
                label: 'Duration',
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircularStat extends StatelessWidget {
  final double percent;
  final String percentText;
  final Color ringColor;
  final Color trackColor;
  final String value;
  final String label;
  final bool isDark;

  const _CircularStat({
    required this.percent,
    required this.percentText,
    required this.ringColor,
    required this.trackColor,
    required this.value,
    required this.label,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 68,
          height: 68,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: percent,
                strokeWidth: 6,
                backgroundColor: trackColor,
                valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                strokeCap: StrokeCap.round,
              ),
              Text(
                percentText,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }
}

class _WeeklyBarChartCard extends StatelessWidget {
  final String metricName;
  final String timeRange;
  final List<String> days;
  final List<double> data;
  final int selectedIndex;
  final Function(int) onBarTap;
  final bool isDark;

  const _WeeklyBarChartCard({
    required this.metricName,
    this.timeRange = 'Week',
    required this.days,
    required this.data,
    required this.selectedIndex,
    required this.onBarTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = data.fold<double>(0.0, math.max);
    final totalVal = data.fold<double>(0.0, (s, v) => s + v).toInt();

    final Color primaryColor;
    final Color trackColor;
    final Color shadowColor;
    final String unit;

    if (metricName == 'Calories') {
      primaryColor = const Color(0xFFFF7A00);
      trackColor = isDark ? const Color(0xFF382312) : const Color(0xFFFF7A00).withValues(alpha: 0.22);
      shadowColor = const Color(0xFFFF7A00).withValues(alpha: 0.35);
      unit = 'kcal';
    } else if (metricName == 'Duration') {
      primaryColor = const Color(0xFF0284C7);
      trackColor = isDark ? const Color(0xFF10334C) : const Color(0xFF0284C7).withValues(alpha: 0.22);
      shadowColor = const Color(0xFF0284C7).withValues(alpha: 0.35);
      unit = 'min';
    } else {
      primaryColor = const Color(0xFF00A896);
      trackColor = isDark ? const Color(0xFF163E39) : const Color(0xFF00A896).withValues(alpha: 0.22);
      shadowColor = const Color(0xFF00A896).withValues(alpha: 0.35);
      unit = 'steps';
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10332F) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.2)
                : const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$metricName — $timeRange',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    'Total $timeRange: ${NumberFormat('#,###').format(totalVal)} $unit',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Tooltip dynamically positioned above the selected day bar
          SizedBox(
            height: 52,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final safeIndex = selectedIndex.clamp(0, days.length - 1);
                final colWidth = constraints.maxWidth / (days.isEmpty ? 1 : days.length);
                final selectedCenterX = (safeIndex + 0.5) * colWidth;
                final alignX = constraints.maxWidth > 0
                    ? (selectedCenterX / constraints.maxWidth) * 2.0 - 1.0
                    : 0.0;

                return Align(
                  alignment: Alignment(alignX, 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF143F3A) : const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(10),
                      border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black26
                              : const Color(0xFF0F172A).withValues(alpha: 0.15),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          days.isNotEmpty ? days[safeIndex] : '',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF94A3B8),
                          ),
                        ),
                        Text(
                          '${data.isNotEmpty ? data[safeIndex].toInt() : 0} $unit',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Bars
          SizedBox(
            height: 130,
            child: Row(
              children: List.generate(days.length, (i) {
                final heightFactor = maxVal > 0 ? (data[i] / maxVal).clamp(0.15, 1.0) : 0.15;
                final isSelected = i == selectedIndex;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => onBarTap(i),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: timeRange == 'Month' ? 36 : 22,
                          height: 100 * heightFactor,
                          decoration: BoxDecoration(
                            color: isSelected ? primaryColor : trackColor,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: shadowColor,
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          days[i],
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
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalorieTrendChartCard extends StatelessWidget {
  final List<String> days;
  final List<double> data;
  final bool isDark;

  const _CalorieTrendChartCard({
    required this.days,
    required this.data,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10332F) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.2)
                : const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Calorie Trend',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          Text(
            'Daily calories burned this week',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 14),

          // Line chart representation
          SizedBox(
            height: 90,
            width: double.infinity,
            child: CustomPaint(
              painter: _SmoothLineChartPainter(
                data: data,
                lineColor: const Color(0xFFFF7A00),
                isDark: isDark,
              ),
            ),
          ),
          const SizedBox(height: 6),

          // Days row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days
                .map(
                  (d) => Text(
                    d,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _SmoothLineChartPainter extends CustomPainter {
  final List<double> data;
  final Color lineColor;
  final bool isDark;

  _SmoothLineChartPainter({
    required this.data,
    required this.lineColor,
    this.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = isDark ? const Color(0xFF10332F) : Colors.white
      ..style = PaintingStyle.fill;

    final dotBorderPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final maxVal = data.reduce(math.max);
    final minVal = data.reduce(math.min);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final path = Path();
    final points = <Offset>[];

    for (int i = 0; i < data.length; i++) {
      final x = i * (size.width / (data.length - 1));
      final y = size.height - ((data[i] - minVal) / range) * (size.height - 20) - 10;
      points.add(Offset(x, y));
    }

    path.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final cx = (p0.dx + p1.dx) / 2;
      path.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }

    canvas.drawPath(path, paint);

    // Draw dots
    for (final p in points) {
      canvas.drawCircle(p, 4.5, dotPaint);
      canvas.drawCircle(p, 4.5, dotBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _GoalProgressCard extends StatelessWidget {
  final int currentSteps;
  final int targetSteps;
  final int currentCalories;
  final int targetCalories;
  final int currentDuration;
  final int targetDuration;
  final bool isDark;

  const _GoalProgressCard({
    required this.currentSteps,
    required this.targetSteps,
    required this.currentCalories,
    required this.targetCalories,
    required this.currentDuration,
    required this.targetDuration,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10332F) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.2)
                : const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Goal Progress',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),

          // Daily Steps Bar
          _LinearGoalRow(
            label: 'Daily Steps',
            valueText: '$currentSteps / $targetSteps steps',
            percent: (currentSteps / targetSteps).clamp(0.0, 1.0),
            color: const Color(0xFF00A896),
            isDark: isDark,
          ),
          const SizedBox(height: 14),

          // Calories Goal Bar
          _LinearGoalRow(
            label: 'Calories Goal',
            valueText: '$currentCalories / $targetCalories kcal',
            percent: (currentCalories / targetCalories).clamp(0.0, 1.0),
            color: const Color(0xFFFF7A00),
            isDark: isDark,
          ),
          const SizedBox(height: 14),

          // Active Time Bar
          _LinearGoalRow(
            label: 'Active Time',
            valueText: '$currentDuration / $targetDuration min',
            percent: (currentDuration / targetDuration).clamp(0.0, 1.0),
            color: const Color(0xFF0284C7),
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _LinearGoalRow extends StatelessWidget {
  final String label;
  final String valueText;
  final double percent;
  final Color color;
  final bool isDark;

  const _LinearGoalRow({
    required this.label,
    required this.valueText,
    required this.percent,
    required this.color,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF475569),
              ),
            ),
            Text(
              valueText,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percent,
            minHeight: 7,
            backgroundColor: isDark ? const Color(0xFF163E39) : const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String subtitle;
  final String progressLabel;
  final double progress;
  final bool isCompleted;
  final bool isDark;

  const _AchievementTile({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.subtitle,
    required this.progressLabel,
    required this.progress,
    required this.isCompleted,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10332F) : Colors.white,
        borderRadius: BorderRadius.circular(18),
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
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        const Spacer(),
                        if (isCompleted)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF133B36) : const Color(0xFFE6F7F5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_rounded,
                                  size: 11,
                                  color: Color(0xFF00A896),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'Done',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF00A896),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: isDark ? const Color(0xFF163E39) : const Color(0xFFF1F5F9),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isCompleted ? const Color(0xFF00A896) : iconColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                progressLabel,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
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
}

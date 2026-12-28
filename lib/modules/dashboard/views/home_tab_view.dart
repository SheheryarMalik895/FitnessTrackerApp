import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../widgets/daily_goal_card.dart';
import '../widgets/recent_activities_list.dart';
import '../widgets/stat_cards_row.dart';
import '../widgets/weekly_activity_chart.dart';

class HomeTabView extends GetView<DashboardViewModel> {
  const HomeTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final goal = controller.dailyGoal.value;
      final activities = controller.recentActivities;

      return RefreshIndicator(
        onRefresh: controller.loadDashboardData,
        color: const Color(0xFF00A896),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Daily Goal Card (Hero)
              DailyGoalCard(goal: goal),
              const SizedBox(height: 16),

              // 2. Metrics Summary (Calories, Duration, Workouts)
              StatCardsRow(
                calories: goal.caloriesBurned,
                durationMinutes: goal.activeDurationMinutes,
                workouts: goal.workoutsCount,
              ),
              const SizedBox(height: 16),

              // 3. Weekly Activity Chart
              WeeklyActivityChart(
                weeklySteps: goal.weeklySteps,
                activeDay: DateFormat('EEE').format(DateTime.now()),
                onSeeAll: () => controller.changeTab(2), // Switch to Progress
              ),
              const SizedBox(height: 16),

              // 4. Recent Activities
              RecentActivitiesList(
                activities: activities.take(5).toList(),
                onViewAll: () => controller.changeTab(1), // Switch to History
              ),
              const SizedBox(height: 80), // Extra space for FAB & Nav bar
            ],
          ),
        ),
      );
    });
  }
}

import 'package:fitnesstrack/core/utils/name_utils.dart';
import 'package:fitnesstrack/data/models/activity_model.dart';
import 'package:fitnesstrack/data/models/daily_goal_model.dart';
import 'package:fitnesstrack/data/services/fitness_service.dart';
import 'package:fitnesstrack/modules/auth/viewmodels/register_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

ActivityModel workout(DateTime time, {int steps = 1000}) => ActivityModel(
      id: time.toIso8601String(),
      title: 'Walking',
      type: ActivityType.walking,
      durationMinutes: 10,
      caloriesBurned: 50,
      steps: steps,
      timestamp: time,
    );

void main() {
  group('DailyGoalModel.fromActivities', () {
    // Wednesday; the week starts on Monday, June 29.
    final now = DateTime(2026, 7, 1, 20);

    test('splits workouts into today, this week and this month', () {
      final goal = DailyGoalModel.fromActivities(
        [
          workout(DateTime(2026, 7, 1, 8)),
          workout(DateTime(2026, 6, 29, 0, 0)), // this week, last month
          workout(DateTime(2026, 6, 28, 23, 59)), // last week
        ],
        targets: DailyGoalModel.initial(),
        now: now,
      );

      expect(goal.currentSteps, 1000);
      expect(goal.workoutsCount, 1);
      expect(goal.weeklySteps['Mon'], 1000);
      expect(goal.weeklySteps['Wed'], 1000);
      expect(goal.totalWeeklySteps, 2000);
      expect(goal.monthlySteps, {'W1': 1000, 'W2': 0, 'W3': 0, 'W4': 0});
    });

    test("does not carry yesterday's saved progress into today", () {
      final saved = DailyGoalModel.initial().copyWith(
        currentSteps: 12000,
        targetSteps: 8000,
        date: '2026-06-30',
      );
      final goal = DailyGoalModel.fromActivities([], targets: saved, now: now);

      expect(goal.currentSteps, 0);
      expect(goal.targetSteps, 8000);
    });

    test('counts the last days of a long month as week 4', () {
      final goal = DailyGoalModel.fromActivities(
        [workout(DateTime(2026, 7, 31, 9))],
        targets: DailyGoalModel.initial(),
        now: DateTime(2026, 7, 31, 20),
      );
      expect(goal.monthlySteps['W4'], 1000);
    });
  });

  test('streak counts back from today or yesterday and stops at a gap', () {
    final service = FitnessService();
    final now = DateTime(2026, 7, 2, 9);
    int streak(List<DateTime> days) =>
        service.calculateStreak(days.map(workout).toList(), now: now);

    expect(streak([]), 0);
    expect(streak([DateTime(2026, 7, 2, 7), DateTime(2026, 7, 1), DateTime(2026, 6, 30)]), 3);
    expect(streak([DateTime(2026, 7, 1, 22), DateTime(2026, 6, 29)]), 1);
    expect(streak([DateTime(2026, 6, 30)]), 0);
  });

  test('initials survive unusual names', () {
    expect(initialsOf('Alex Johnson'), 'AJ');
    expect(initialsOf('Ali '), 'AL');
    expect(initialsOf('  Sara   Khan '), 'SK');
    expect(initialsOf('X'), 'X');
    expect(initialsOf('   '), '?');
  });

  test('activity numbers saved as doubles are accepted', () {
    final activity = ActivityModel.fromJson({
      'durationMinutes': 30.0,
      'caloriesBurned': 210.6,
      'steps': 3000.0,
    });
    expect(activity.durationMinutes, 30);
    expect(activity.caloriesBurned, 211);
    expect(activity.steps, 3000);
  });

  test('password strength looks at variety as well as length', () {
    PasswordStrength of(String p) => RegisterViewModel.strengthOf(p);
    expect(of('aaaaaaaaaaaa'), PasswordStrength.weak);
    expect(of('abc12'), PasswordStrength.weak);
    expect(of('abcdef12'), PasswordStrength.medium);
    expect(of('Abcdef123!'), PasswordStrength.strong);
  });
}

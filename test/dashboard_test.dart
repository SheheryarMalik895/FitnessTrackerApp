import 'dart:async';
import 'package:fitnesstrack/data/models/activity_model.dart';
import 'package:fitnesstrack/data/models/daily_goal_model.dart';
import 'package:fitnesstrack/data/models/notification_model.dart';
import 'package:fitnesstrack/data/repositories/fitness_repository.dart';
import 'package:fitnesstrack/modules/dashboard/viewmodels/dashboard_viewmodel.dart';
import 'package:fitnesstrack/modules/dashboard/views/dashboard_view.dart';
import 'package:fitnesstrack/modules/dashboard/widgets/add_activity_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// In-memory stand-in for Firestore.
class FakeFitnessRepository extends FitnessRepository {
  final List<ActivityModel> activities;
  final savedNotifications = <NotificationModel>[];
  final notificationStream = StreamController<List<NotificationModel>>.broadcast();
  DailyGoalModel? savedGoal;
  bool failWrites = false;

  FakeFitnessRepository([List<ActivityModel>? initial]) : activities = [...?initial];

  @override
  Stream<List<NotificationModel>>? streamNotifications() => notificationStream.stream;

  @override
  Future<List<ActivityModel>> getRecentActivities() async => [...activities];

  @override
  Future<DailyGoalModel> getDailyGoal() async =>
      savedGoal ?? DailyGoalModel.initial();

  // Reminders depend on the time of day, so they are switched off here.
  @override
  Future<Map<String, dynamic>?> getPreferences() async =>
      {'workoutReminders': false, 'weeklyDigest': false};

  @override
  Future<void> addActivity(ActivityModel activity) async {
    if (failWrites) throw Exception('offline');
    activities.insert(0, activity);
  }

  @override
  Future<void> deleteActivity(String activityId) async {
    if (failWrites) throw Exception('offline');
    activities.removeWhere((a) => a.id == activityId);
  }

  @override
  Future<void> saveDailyGoal(DailyGoalModel goal) async {
    if (failWrites) throw Exception('offline');
    savedGoal = goal;
  }

  @override
  Future<void> addNotification(NotificationModel notification) async =>
      savedNotifications.add(notification);
}

ActivityModel run({String id = 'a', int steps = 4000, String? notes}) => ActivityModel(
      id: id,
      title: 'Running',
      type: ActivityType.running,
      durationMinutes: 30,
      caloriesBurned: 345,
      steps: steps,
      notes: notes,
      timestamp: DateTime.now(),
    );

Future<DashboardViewModel> openDashboard(
  WidgetTester tester,
  FakeFitnessRepository repository, {
  Size size = const Size(360, 690),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(Get.reset);

  final viewModel = Get.put(DashboardViewModel(fitnessRepository: repository));
  await tester.pumpWidget(GetMaterialApp(home: const DashboardView()));
  await tester.pump();
  repository.notificationStream.add([]);
  await tester.pumpAndSettle();
  return viewModel;
}

final _sheetScrollable = find
    .descendant(
      of: find.byType(AddActivityBottomSheet),
      matching: find.byType(Scrollable),
    )
    .first;

/// Lets snackbars finish so that no timers are left behind.
Future<void> closeSnackbars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('every tab fits a small phone (dark: $dark)', (tester) async {
      final viewModel = await openDashboard(
        tester,
        FakeFitnessRepository([run(notes: 'Felt great'), run(id: 'b', steps: 123456)]),
        size: const Size(320, 640),
      );
      viewModel.userName.value = 'Ali ';
      viewModel.isDarkMode.value = dark;

      for (final tab in ['History', 'Progress', 'Profile', 'Home']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$tab tab');
      }
    });
  }

  testWidgets('logging a workout updates the totals', (tester) async {
    final repository = FakeFitnessRepository();
    final viewModel = await openDashboard(tester, repository);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '20');
    await tester.scrollUntilVisible(
      find.text('Log Workout'),
      200,
      scrollable: _sheetScrollable,
    );
    await tester.tap(find.text('Log Workout'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(repository.activities.single.durationMinutes, 20);
    expect(viewModel.dailyGoal.value.workoutsCount, 1);
    expect(viewModel.dailyGoal.value.currentSteps, 20 * 115);
    await closeSnackbars(tester);
  });

  testWidgets('a workout without a duration is not logged', (tester) async {
    final repository = FakeFitnessRepository();
    await openDashboard(tester, repository);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '');
    await tester.scrollUntilVisible(
      find.text('Log Workout'),
      200,
      scrollable: _sheetScrollable,
    );
    await tester.tap(find.text('Log Workout'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter how long you trained'), findsOneWidget);
    expect(repository.activities, isEmpty);
  });

  testWidgets('a workout that cannot be saved is taken back', (tester) async {
    final repository = FakeFitnessRepository()..failWrites = true;
    final viewModel = await openDashboard(tester, repository);

    await viewModel.addNewActivity(run());
    await tester.pump(const Duration(milliseconds: 500));

    expect(viewModel.recentActivities, isEmpty);
    expect(viewModel.dailyGoal.value.currentSteps, 0);
    expect(find.text('Workout not saved'), findsOneWidget);
    // Neither a success message nor a goal notification for a lost workout.
    expect(repository.savedNotifications, isEmpty);
    for (var i = 0; i < 10; i++) {
      expect(find.text('Workout Logged! 🎉'), findsNothing);
      await tester.pump(const Duration(milliseconds: 500));
    }
    await closeSnackbars(tester);
  });

  testWidgets('a saved workout is confirmed and completes the goal', (tester) async {
    final repository = FakeFitnessRepository();
    final viewModel = await openDashboard(tester, repository);

    await viewModel.addNewActivity(run(steps: 12000));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Workout Logged! 🎉'), findsOneWidget);
    expect(repository.savedNotifications.map((n) => n.type),
        contains(NotificationType.goalSteps));
    await closeSnackbars(tester);
  });

  testWidgets('a goal that cannot be saved is taken back', (tester) async {
    final repository = FakeFitnessRepository();
    final viewModel = await openDashboard(tester, repository);
    final before = viewModel.dailyGoal.value;

    repository.failWrites = true;
    final saved = await viewModel.updateGoal(before.copyWith(targetSteps: 4321));
    await tester.pump(const Duration(milliseconds: 500));

    expect(saved, isFalse);
    expect(viewModel.dailyGoal.value.targetSteps, before.targetSteps);
    expect(find.text('Goal not saved'), findsOneWidget);
    await closeSnackbars(tester);
  });

  testWidgets('swiping a workout away deletes it after confirming', (tester) async {
    final repository = FakeFitnessRepository([run()]);
    final viewModel = await openDashboard(tester, repository);
    viewModel.changeTab(1);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Dismissible), const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.activities, isEmpty);
    expect(viewModel.dailyGoal.value.currentSteps, 0);
    expect(find.text('No workouts yet'), findsOneWidget);
  });

  testWidgets('cleared goal notifications do not come back', (tester) async {
    final repository = FakeFitnessRepository([run(steps: 12000)]);
    final viewModel = await openDashboard(tester, repository);
    expect(viewModel.notifications.map((n) => n.type), [NotificationType.goalSteps]);
    expect(viewModel.hasUnreadNotifications, isTrue);

    await viewModel.clearAllNotifications();
    await viewModel.loadDashboardData();
    await tester.pumpAndSettle();

    expect(viewModel.notifications, isEmpty);
    expect(repository.savedNotifications, hasLength(1));
  });

  testWidgets('notifications cleared earlier today stay cleared after a restart',
      (tester) async {
    final repository = FakeFitnessRepository([run(steps: 12000)]);
    final now = DateTime.now();
    final today = '${now.year}-${now.month.toString().padLeft(2, '0')}'
        '-${now.day.toString().padLeft(2, '0')}';

    addTearDown(Get.reset);
    final viewModel = Get.put(DashboardViewModel(fitnessRepository: repository));
    await tester.pump();
    // The activities are loaded, but the notifications are not there yet.
    expect(repository.savedNotifications, isEmpty);

    repository.notificationStream.add([
      NotificationModel(
        id: 'steps_$today',
        title: '',
        body: '',
        type: NotificationType.goalSteps,
        timestamp: now,
        isCleared: true,
      ),
    ]);
    await tester.pump();

    expect(viewModel.notifications, isEmpty);
    expect(repository.savedNotifications, isEmpty);
  });
}

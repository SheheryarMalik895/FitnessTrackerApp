import 'dart:async';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/activity_model.dart';
import '../../../data/models/daily_goal_model.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/fitness_repository.dart';

class DashboardViewModel extends GetxController {
  final FitnessRepository _fitnessRepository;
  final AuthRepository _authRepository;

  DashboardViewModel({
    FitnessRepository? fitnessRepository,
    AuthRepository? authRepository,
  })  : _fitnessRepository = fitnessRepository ?? FitnessRepository(),
        _authRepository = authRepository ?? AuthRepository();

  /// Hour of the day from which reminders and the weekly digest are shown.
  static const int _eveningHour = 18;

  /// How long to wait for the server's answer to a write.
  static const Duration _writeTimeout = Duration(seconds: 3);

  /// Writes the server has not answered yet. Goal notifications wait for them.
  int _pendingWrites = 0;

  final RxInt currentTabIndex = 0.obs;
  final RxBool isLoading = false.obs;

  final Rx<DailyGoalModel> dailyGoal = DailyGoalModel.initial().obs;
  final RxList<ActivityModel> recentActivities = <ActivityModel>[].obs;
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;

  final RxString userName = 'Athlete'.obs;
  final RxString userEmail = ''.obs;
  final RxString memberSince = ''.obs;
  final RxString dateLabel = ''.obs;
  final RxString greetingText = ''.obs;
  final RxBool isDarkMode = false.obs;

  // Profile Stats & Preferences
  final RxInt currentStreak = 0.obs;
  final RxInt thisMonthWorkouts = 0.obs;
  final RxInt userRating = 0.obs;
  final RxBool workoutReminders = true.obs;
  final RxBool goalAlerts = true.obs;
  final RxBool weeklyDigest = true.obs;

  StreamSubscription<DailyGoalModel>? _goalSubscription;
  StreamSubscription<List<ActivityModel>>? _activitiesSubscription;
  StreamSubscription<List<NotificationModel>>? _notificationsSubscription;
  AppLifecycleListener? _lifecycleListener;

  // Notifications are only created once everything they depend on is loaded.
  // Otherwise ones the user already saw or cleared would be created again.
  bool _activitiesReady = false;
  bool _notificationsReady = false;
  bool _preferencesReady = false;
  final Set<String> _knownNotificationIds = {};

  bool get hasUnreadNotifications => notifications.any((n) => !n.isRead);

  @override
  void onInit() {
    super.onInit();
    _initHeaderData();
    _setupFirestoreStreams();
    loadDashboardData();
    _loadUserProfileAndPreferences();

    // The app may stay open overnight: move on to the new day when it returns.
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        _initHeaderData();
        _recomputeStats();
        _checkNotifications();
      },
    );
  }

  void _setupFirestoreStreams() {
    _cancelSubscriptions();

    _goalSubscription = _fitnessRepository.streamDailyGoal()?.listen(
      (goal) {
        _recomputeStats(targets: goal);
        _checkNotifications();
      },
      onError: (Object e) => debugPrint('Goal stream error: $e'),
    );

    _activitiesSubscription = _fitnessRepository.streamRecentActivities()?.listen(
      _onActivitiesLoaded,
      onError: (Object e) => debugPrint('Activity stream error: $e'),
    );

    final notificationStream = _fitnessRepository.streamNotifications();
    _notificationsReady = notificationStream == null;
    _notificationsSubscription = notificationStream?.listen(
      (loaded) {
        _knownNotificationIds.addAll(loaded.map((n) => n.id));
        notifications.assignAll(loaded.where((n) => !n.isCleared));
        if (!_notificationsReady) {
          _notificationsReady = true;
          _checkNotifications();
        }
      },
      onError: (Object e) => debugPrint('Notification stream error: $e'),
    );
  }

  void _cancelSubscriptions() {
    _goalSubscription?.cancel();
    _activitiesSubscription?.cancel();
    _notificationsSubscription?.cancel();
  }

  void _onActivitiesLoaded(List<ActivityModel> activities) {
    recentActivities.assignAll(activities);
    _activitiesReady = true;
    _recomputeStats();
    _checkNotifications();
  }

  /// Everything shown on the dashboard is derived from the activity list.
  void _recomputeStats({DailyGoalModel? targets}) {
    dailyGoal.value = DailyGoalModel.fromActivities(
      recentActivities,
      targets: targets ?? dailyGoal.value,
    );
    currentStreak.value = _fitnessRepository.calculateStreak(recentActivities);
    thisMonthWorkouts.value =
        _fitnessRepository.calculateThisMonthWorkouts(recentActivities);
  }

  Future<void> _loadUserProfileAndPreferences() async {
    try {
      final rating = await _fitnessRepository.getRating();
      if (rating != null && rating > 0) userRating.value = rating;

      final prefs = await _fitnessRepository.getPreferences();
      if (prefs != null) {
        final dark = prefs['isDarkMode'];
        if (dark is bool) {
          isDarkMode.value = dark;
          Get.changeThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
        }
        workoutReminders.value = prefs['workoutReminders'] as bool? ?? true;
        goalAlerts.value = prefs['goalAlerts'] as bool? ?? true;
        weeklyDigest.value = prefs['weeklyDigest'] as bool? ?? true;
      }
    } catch (e) {
      debugPrint('Error loading user profile & preferences: $e');
    }
    _preferencesReady = true;
    _checkNotifications();
  }

  void toggleTheme(bool value) {
    isDarkMode.value = value;
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
    savePreferencesSettings();
  }

  Future<void> savePreferencesSettings({
    bool? reminders,
    bool? alerts,
    bool? digest,
  }) async {
    if (reminders != null) workoutReminders.value = reminders;
    if (alerts != null) goalAlerts.value = alerts;
    if (digest != null) weeklyDigest.value = digest;

    await _fitnessRepository.savePreferences({
      'workoutReminders': workoutReminders.value,
      'goalAlerts': goalAlerts.value,
      'weeklyDigest': weeklyDigest.value,
      'isDarkMode': isDarkMode.value,
    });
  }

  /// Returns false when the rating could not be saved.
  Future<bool> submitRating(int rating, {String? feedback}) {
    final previousRating = userRating.value;
    userRating.value = rating;
    return _write(
      _fitnessRepository.saveRating(rating, feedback: feedback),
      errorTitle: 'Rating not saved',
      undo: () => userRating.value = previousRating,
    );
  }

  /// Returns false when the new name could not be saved.
  Future<bool> updateUserName(String newName) async {
    try {
      await _fitnessRepository.updateProfileName(newName);
      userName.value = newName;
      return true;
    } catch (e) {
      debugPrint('Error updating profile name: $e');
      return false;
    }
  }

  Future<void> sendPasswordReset() {
    return _authRepository.sendPasswordReset(userEmail.value);
  }

  Future<bool> submitSupportTicket({
    required String subject,
    required String message,
    String? category,
  }) {
    return _fitnessRepository.sendSupportMessage(
      subject: subject,
      message: message,
      category: category,
      userEmail: userEmail.value.isNotEmpty ? userEmail.value : null,
      userName: userName.value,
    );
  }

  void _initHeaderData() {
    final now = DateTime.now();

    // Format: "Saturday, Aug 19"
    dateLabel.value = DateFormat('EEEE, MMM d').format(now);

    if (now.hour < 12) {
      greetingText.value = 'Good morning ☀️';
    } else if (now.hour < 17) {
      greetingText.value = 'Good afternoon 🌤️';
    } else {
      greetingText.value = 'Good evening 🌙';
    }

    final user = _authRepository.currentUser;
    if (user == null) return;

    final email = user.email ?? '';
    final displayName = user.displayName?.trim() ?? '';
    final createdAt = user.metadata.creationTime;

    userEmail.value = email;
    if (createdAt != null) {
      memberSince.value = DateFormat('MMM yyyy').format(createdAt.toLocal());
    }
    if (displayName.isNotEmpty) {
      userName.value = displayName;
    } else if (email.isNotEmpty) {
      userName.value = email.split('@').first.capitalizeFirst!;
    }
  }

  Future<void> loadDashboardData() async {
    isLoading.value = true;
    try {
      final targets = await _fitnessRepository.getDailyGoal();
      final activities = await _fitnessRepository.getRecentActivities();
      if (isClosed) return;
      _recomputeStats(targets: targets);
      _onActivitiesLoaded(activities);
    } catch (e) {
      // Keep what is on screen; the streams deliver data once back online.
      debugPrint('Error loading dashboard data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  Future<void> addNewActivity(ActivityModel activity) async {
    // Update the screen first and take the workout back if it is refused.
    recentActivities.insert(0, activity);
    _recomputeStats();

    final saved = await _write(
      _fitnessRepository.addActivity(activity),
      errorTitle: 'Workout not saved',
      undo: () {
        recentActivities.removeWhere((a) => a.id == activity.id);
        _recomputeStats();
      },
    );
    if (isClosed) return;
    if (saved) {
      _showSuccess(
        'Workout Logged! 🎉',
        '${activity.title} (${activity.caloriesBurned} kcal) has been added to your history.',
      );
    }
    _checkNotifications(showPopup: saved);
  }

  Future<void> deleteActivity(ActivityModel activity) async {
    final index = recentActivities.indexWhere((a) => a.id == activity.id);
    if (index == -1) return;
    recentActivities.removeAt(index);
    _recomputeStats();

    await _write(
      _fitnessRepository.deleteActivity(activity.id),
      errorTitle: 'Workout not deleted',
      undo: () {
        if (recentActivities.any((a) => a.id == activity.id)) return;
        recentActivities.insert(index.clamp(0, recentActivities.length), activity);
        _recomputeStats();
      },
    );
  }

  /// Returns false when the new goal could not be saved.
  Future<bool> updateGoal(DailyGoalModel updatedGoal) async {
    final previousGoal = dailyGoal.value;
    _recomputeStats(targets: updatedGoal);

    final saved = await _write(
      _fitnessRepository.saveDailyGoal(dailyGoal.value),
      errorTitle: 'Goal not saved',
      undo: () => _recomputeStats(targets: previousGoal),
    );
    if (!isClosed) _checkNotifications(showPopup: saved);
    return saved;
  }

  /// Waits for the server. If it refuses the write, runs [undo], shows an
  /// error and returns false. Offline there is no answer: Firestore keeps the
  /// write and sends it later, so that counts as saved.
  Future<bool> _write(
    Future<void> operation, {
    required String errorTitle,
    required VoidCallback undo,
  }) async {
    _pendingWrites++;
    final result = operation.then((_) => true, onError: (Object e) {
      debugPrint('$errorTitle: $e');
      if (isClosed) return false;
      undo();
      _showError(
        errorTitle,
        e is FirebaseException && e.code == 'permission-denied'
            ? 'The server refused the change. Please try again later.'
            : 'Please check your connection and try again.',
      );
      return false;
    });
    final saved = await result.timeout(_writeTimeout, onTimeout: () => true);
    _pendingWrites--;
    return saved;
  }

  void _checkNotifications({bool showPopup = false}) {
    if (!_activitiesReady || !_notificationsReady || !_preferencesReady) return;
    if (_pendingWrites > 0) return;

    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);
    final goal = dailyGoal.value;

    if (goalAlerts.value) {
      if (goal.targetSteps > 0 && goal.currentSteps >= goal.targetSteps) {
        _notify(
          id: 'steps_$today',
          title: '🎯 Daily Steps Goal Completed!',
          body: 'Congratulations! You reached your goal of ${goal.targetSteps} steps today! 👟🎉',
          type: NotificationType.goalSteps,
          showPopup: showPopup,
        );
      }
      if (goal.targetDurationMinutes > 0 &&
          goal.activeDurationMinutes >= goal.targetDurationMinutes) {
        _notify(
          id: 'duration_$today',
          title: '⏱️ Active Time Goal Achieved!',
          body: 'Superb stamina! You completed ${goal.targetDurationMinutes} active minutes today! 🌟',
          type: NotificationType.goalDuration,
          showPopup: showPopup,
        );
      }
      if (goal.targetCalories > 0 && goal.caloriesBurned >= goal.targetCalories) {
        _notify(
          id: 'calories_$today',
          title: '🔥 Daily Calorie Goal Smashed!',
          body: 'Awesome burn! You reached your goal of ${goal.targetCalories} kcal burned today! ⚡',
          type: NotificationType.goalCalories,
          showPopup: showPopup,
        );
      }
    }

    if (now.hour < _eveningHour) return;

    if (workoutReminders.value && goal.workoutsCount == 0) {
      _notify(
        id: 'reminder_$today',
        title: '💪 Time to move',
        body: 'You have not logged a workout today. Even a short walk counts!',
        type: NotificationType.general,
      );
    }

    if (weeklyDigest.value && now.weekday == DateTime.sunday) {
      final monday = DateTime(now.year, now.month, now.day - 6);
      final workouts = recentActivities
          .where((a) => !a.timestamp.toLocal().isBefore(monday))
          .length;
      _notify(
        id: 'digest_$today',
        title: '📊 Your week in review',
        body: '$workouts ${workouts == 1 ? 'workout' : 'workouts'}, '
            '${goal.totalWeeklyCalories} kcal burned and '
            '${goal.totalWeeklyDuration} active minutes this week.',
        type: NotificationType.general,
      );
    }
  }

  /// Creates a notification unless one with the same [id] already exists.
  void _notify({
    required String id,
    required String title,
    required String body,
    required NotificationType type,
    bool showPopup = false,
  }) {
    if (!_knownNotificationIds.add(id)) return;

    final notification = NotificationModel(
      id: id,
      title: title,
      body: body,
      type: type,
      timestamp: DateTime.now(),
    );
    notifications.insert(0, notification);
    _fitnessRepository.addNotification(notification);

    if (!showPopup) return;
    Future.delayed(const Duration(milliseconds: 600), () {
      if (isClosed) return;
      Get.snackbar(
        title,
        body,
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFF0F172A),
        colorText: Colors.white,
        icon: const Icon(
          Icons.emoji_events_rounded,
          color: Color(0xFFFFD700),
          size: 28,
        ),
        margin: const EdgeInsets.all(16),
        borderRadius: 16,
        duration: const Duration(seconds: 4),
        boxShadows: [
          BoxShadow(
            color: const Color(0xFF00A896).withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      );
    });
  }

  void _showSuccess(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF00A896),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
  }

  void _showError(String title, String message) {
    if (isClosed) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFFEF4444),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  Future<void> markNotificationsAsRead() async {
    final unread = notifications.where((n) => !n.isRead).map((n) => n.id).toList();
    if (unread.isEmpty) return;
    notifications.assignAll(
      notifications.map((n) => n.copyWith(isRead: true)).toList(),
    );
    await _fitnessRepository.markNotificationsAsRead(unread);
  }

  Future<void> clearAllNotifications() async {
    notifications.clear();
    await _fitnessRepository.clearAllNotifications();
  }

  Future<void> logout() async {
    _cancelSubscriptions();
    try {
      await _authRepository.logout();
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
    // The sign-in screens are designed for the light theme only.
    Get.changeThemeMode(ThemeMode.light);
    Get.offAllNamed(Routes.login);
  }

  @override
  void onClose() {
    _cancelSubscriptions();
    _lifecycleListener?.dispose();
    super.onClose();
  }
}

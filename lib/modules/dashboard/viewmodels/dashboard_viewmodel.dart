import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/activity_model.dart';
import '../../../data/models/daily_goal_model.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/repositories/fitness_repository.dart';

class DashboardViewModel extends GetxController {
  final FitnessRepository _fitnessRepository;

  DashboardViewModel({FitnessRepository? fitnessRepository})
      : _fitnessRepository = fitnessRepository ?? FitnessRepository();

  final RxInt currentTabIndex = 0.obs;
  final RxBool isLoading = false.obs;

  final Rx<DailyGoalModel> dailyGoal = DailyGoalModel.initial().obs;
  final RxList<ActivityModel> recentActivities = <ActivityModel>[].obs;
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;

  final RxString userName = 'Alex'.obs;
  final RxString dateLabel = ''.obs;
  final RxString greetingText = 'Good morning ☀️'.obs;
  final RxBool isDarkMode = false.obs;

  // Profile Stats & Preferences
  final RxInt currentStreak = 0.obs;
  final RxInt thisMonthWorkouts = 0.obs;
  final RxInt userRating = 5.obs;
  final RxBool hasRated = false.obs;
  final RxBool workoutReminders = true.obs;
  final RxBool goalAlerts = true.obs;
  final RxBool weeklyDigest = true.obs;
  final RxBool twoFactorEnabled = false.obs;
  final RxString memberSince = 'Jan 2026'.obs;
  final RxBool isProMember = true.obs;

  StreamSubscription<DailyGoalModel>? _goalSubscription;
  StreamSubscription<List<ActivityModel>>? _activitiesSubscription;
  StreamSubscription<List<NotificationModel>>? _notificationsSubscription;

  void toggleTheme(bool value) {
    isDarkMode.value = value;
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
    savePreferencesSettings(isDarkModeVal: value);
  }

  @override
  void onInit() {
    super.onInit();
    _initHeaderData();
    loadDashboardData();
    _setupFirestoreStreams();
    _loadUserProfileAndPreferences();
  }

  void _setupFirestoreStreams() {
    _goalSubscription?.cancel();
    _activitiesSubscription?.cancel();
    _notificationsSubscription?.cancel();

    final goalStream = _fitnessRepository.streamDailyGoal();
    if (goalStream != null) {
      _goalSubscription = goalStream.listen((g) {
        dailyGoal.value = g;
        _syncGoalMilestones(g, showPopup: false);
      });
    }

    final activitiesStream = _fitnessRepository.streamRecentActivities();
    if (activitiesStream != null) {
      _activitiesSubscription = activitiesStream.listen((acts) {
        recentActivities.assignAll(acts);
        _recalculateProfileStats(acts);
      });
    }

    final notifStream = _fitnessRepository.streamNotifications();
    if (notifStream != null) {
      _notificationsSubscription = notifStream.listen((notifs) {
        notifications.assignAll(notifs);
      });
    }
  }

  void _recalculateProfileStats(List<ActivityModel> acts) {
    currentStreak.value = _fitnessRepository.calculateStreak(acts);
    thisMonthWorkouts.value = _fitnessRepository.calculateThisMonthWorkouts(acts);
  }

  Future<void> _loadUserProfileAndPreferences() async {
    try {
      final rating = await _fitnessRepository.getRating();
      if (rating != null && rating > 0) {
        userRating.value = rating;
        hasRated.value = true;
      }

      final prefs = await _fitnessRepository.getPreferences();
      if (prefs != null) {
        if (prefs['isDarkMode'] != null) {
          final dark = prefs['isDarkMode'] as bool;
          isDarkMode.value = dark;
          Get.changeThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
        }
        if (prefs['workoutReminders'] != null) {
          workoutReminders.value = prefs['workoutReminders'] as bool;
        }
        if (prefs['goalAlerts'] != null) {
          goalAlerts.value = prefs['goalAlerts'] as bool;
        }
        if (prefs['weeklyDigest'] != null) {
          weeklyDigest.value = prefs['weeklyDigest'] as bool;
        }
        if (prefs['twoFactorEnabled'] != null) {
          twoFactorEnabled.value = prefs['twoFactorEnabled'] as bool;
        }
      }
    } catch (e) {
      debugPrint('Error loading user profile & preferences: $e');
    }
  }

  Future<void> savePreferencesSettings({
    bool? reminders,
    bool? alerts,
    bool? digest,
    bool? twoFactor,
    bool? isDarkModeVal,
  }) async {
    if (reminders != null) workoutReminders.value = reminders;
    if (alerts != null) goalAlerts.value = alerts;
    if (digest != null) weeklyDigest.value = digest;
    if (twoFactor != null) twoFactorEnabled.value = twoFactor;
    if (isDarkModeVal != null) isDarkMode.value = isDarkModeVal;

    await _fitnessRepository.savePreferences({
      'workoutReminders': workoutReminders.value,
      'goalAlerts': goalAlerts.value,
      'weeklyDigest': weeklyDigest.value,
      'twoFactorEnabled': twoFactorEnabled.value,
      'isDarkMode': isDarkMode.value,
    });
  }

  Future<void> submitRating(int rating, {String? feedback}) async {
    userRating.value = rating;
    hasRated.value = true;
    await _fitnessRepository.saveRating(rating, feedback: feedback);
  }

  Future<void> updateUserName(String newName) async {
    userName.value = newName;
    await _fitnessRepository.updateProfileName(newName);
  }

  Future<bool> submitSupportTicket({
    required String subject,
    required String message,
    String? category,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    final success = await _fitnessRepository.sendSupportMessage(
      subject: subject,
      message: message,
      category: category,
      userEmail: user?.email,
      userName: userName.value.isNotEmpty ? userName.value : user?.displayName,
    );
    return success;
  }

  void _initHeaderData() {
    final now = DateTime.now();

    // Format: "Saturday, Aug 19"
    dateLabel.value = DateFormat('EEEE, MMM d').format(now);

    final hour = now.hour;
    if (hour < 12) {
      greetingText.value = 'Good morning ☀️';
    } else if (hour < 17) {
      greetingText.value = 'Good afternoon 🌤️';
    } else {
      greetingText.value = 'Good evening 🌙';
    }

    // Try to get current user name from FirebaseAuth
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        if (user.metadata.creationTime != null) {
          memberSince.value = DateFormat('MMM yyyy').format(user.metadata.creationTime!.toLocal());
        }
        if (user.displayName != null && user.displayName!.isNotEmpty) {
          userName.value = user.displayName!;
        } else if (user.email != null && user.email!.isNotEmpty) {
          final prefix = user.email!.split('@').first;
          userName.value = prefix[0].toUpperCase() + prefix.substring(1);
        }
      }
    } catch (_) {}
  }

  Future<void> loadDashboardData() async {
    try {
      isLoading.value = true;
      final activities = await _fitnessRepository.getRecentActivities();
      recentActivities.assignAll(activities);
      _recalculateProfileStats(activities);

      final goal = await _fitnessRepository.recalculateDailyGoal();
      dailyGoal.value = goal;
      _syncGoalMilestones(goal, showPopup: false);
    } catch (e) {
      debugPrint('Error loading dashboard data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  Future<void> addNewActivity(ActivityModel activity) async {
    recentActivities.insert(0, activity);

    // Persist to Cloud Firestore and recalculate real aggregated goal
    await _fitnessRepository.addActivity(activity);

    final recalculated = await _fitnessRepository.getDailyGoal();
    dailyGoal.value = recalculated;

    // Check completed goals, notify and store in Firestore
    _syncGoalMilestones(recalculated, showPopup: true);
  }

  void _syncGoalMilestones(DailyGoalModel goal, {bool showPopup = false}) {
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

    // 1. Steps Goal (e.g. 5730 >= 5000)
    if (goal.currentSteps >= goal.targetSteps && goal.targetSteps > 0) {
      final notifId = 'steps_$todayStr';
      final alreadyExists = notifications.any((n) =>
          n.id == notifId ||
          (n.type == NotificationType.goalSteps &&
              DateFormat('yyyy-MM-dd').format(n.timestamp) == todayStr));
      if (!alreadyExists) {
        _triggerGoalCelebration(
          id: notifId,
          title: '🎯 Daily Steps Goal Completed!',
          body: 'Congratulations! You reached your goal of ${goal.targetSteps} steps today! 👟🎉',
          type: NotificationType.goalSteps,
          showPopup: showPopup,
        );
      }
    }

    // 2. Active Minutes Goal (e.g. 222 >= 80)
    if (goal.activeDurationMinutes >= goal.targetDurationMinutes &&
        goal.targetDurationMinutes > 0) {
      final notifId = 'duration_$todayStr';
      final alreadyExists = notifications.any((n) =>
          n.id == notifId ||
          (n.type == NotificationType.goalDuration &&
              DateFormat('yyyy-MM-dd').format(n.timestamp) == todayStr));
      if (!alreadyExists) {
        _triggerGoalCelebration(
          id: notifId,
          title: '⏱️ Active Time Goal Achieved!',
          body: 'Superb stamina! You completed ${goal.targetDurationMinutes} active minutes today! 🌟',
          type: NotificationType.goalDuration,
          showPopup: showPopup,
        );
      }
    }

    // 3. Calories Goal (e.g. 1734 >= 4000)
    if (goal.caloriesBurned >= goal.targetCalories && goal.targetCalories > 0) {
      final notifId = 'calories_$todayStr';
      final alreadyExists = notifications.any((n) =>
          n.id == notifId ||
          (n.type == NotificationType.goalCalories &&
              DateFormat('yyyy-MM-dd').format(n.timestamp) == todayStr));
      if (!alreadyExists) {
        _triggerGoalCelebration(
          id: notifId,
          title: '🔥 Daily Calorie Goal Smashed!',
          body: 'Awesome burn! You reached your goal of ${goal.targetCalories} kcal burned today! ⚡',
          type: NotificationType.goalCalories,
          showPopup: showPopup,
        );
      }
    }
  }

  void _triggerGoalCelebration({
    String? id,
    required String title,
    required String body,
    required NotificationType type,
    bool showPopup = true,
  }) {
    final notifId = id ?? 'notif_${DateTime.now().millisecondsSinceEpoch}';
    final notif = NotificationModel(
      id: notifId,
      title: title,
      body: body,
      type: type,
      timestamp: DateTime.now(),
      isRead: false,
    );

    // Immediately insert into observable list so badge & modal update in real-time
    if (!notifications.any((n) => n.id == notifId)) {
      notifications.insert(0, notif);
    }

    // Save to Firestore
    _fitnessRepository.addNotification(notif);

    // Special In-App Celebratory Notification Snack
    if (showPopup) {
      Future.delayed(const Duration(milliseconds: 600), () {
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
  }

  Future<void> clearAllNotifications() async {
    notifications.clear();
    await _fitnessRepository.clearAllNotifications();
  }

  Future<void> updateGoal(DailyGoalModel updatedGoal) async {
    dailyGoal.value = updatedGoal;
    _syncGoalMilestones(updatedGoal, showPopup: true);
    await _fitnessRepository.saveDailyGoal(updatedGoal);
  }

  void logout() async {
    try {
      _goalSubscription?.cancel();
      _activitiesSubscription?.cancel();
      _notificationsSubscription?.cancel();
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    Get.offAllNamed(Routes.login);
  }

  @override
  void onClose() {
    _goalSubscription?.cancel();
    _activitiesSubscription?.cancel();
    _notificationsSubscription?.cancel();
    super.onClose();
  }
}

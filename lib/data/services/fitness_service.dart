import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/activity_model.dart';
import '../models/daily_goal_model.dart';
import '../models/notification_model.dart';

class FitnessService {
  FirebaseFirestore? get _firestore {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseFirestore.instance;
      }
    } catch (_) {}
    return null;
  }

  String? get _currentUserId {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAuth.instance.currentUser?.uid;
      }
    } catch (_) {}
    return null;
  }

  bool get isFirestoreAvailable => _firestore != null && _currentUserId != null;

  // Real-time Stream of Daily Goal
  Stream<DailyGoalModel>? streamDailyGoal() {
    if (!isFirestoreAvailable) return null;

    try {
      return _firestore!
          .collection('users')
          .doc(_currentUserId)
          .collection('goals')
          .doc('today')
          .snapshots()
          .map((snapshot) {
        if (snapshot.exists && snapshot.data() != null) {
          return DailyGoalModel.fromJson(snapshot.data()!);
        }
        return DailyGoalModel.initial();
      });
    } catch (e) {
      debugPrint('Error streaming daily goal: $e');
      return null;
    }
  }

  // Real-time Stream of Activities directly from Firestore
  Stream<List<ActivityModel>>? streamRecentActivities() {
    if (!isFirestoreAvailable) return null;

    try {
      return _firestore!
          .collection('users')
          .doc(_currentUserId)
          .collection('activities')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => ActivityModel.fromJson({...doc.data(), 'id': doc.id}))
            .toList();
      });
    } catch (e) {
      debugPrint('Error streaming activities from Firestore: $e');
      return null;
    }
  }

  // Fetch Daily Goal directly from Firestore (computed from real activities if goal doc missing, stale, or incomplete)
  Future<DailyGoalModel> getDailyGoal() async {
    if (isFirestoreAvailable) {
      try {
        final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
        final doc = await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .collection('goals')
            .doc('today')
            .get();

        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          if (data['date'] == todayStr &&
              data['weeklyCalories'] != null &&
              data['weeklyDuration'] != null &&
              data['monthlyCalories'] != null &&
              data['monthlyDuration'] != null &&
              data['monthlySteps'] != null) {
            return DailyGoalModel.fromJson(data);
          }
        }
        // Recompute from real activities in Firestore for today and sync to Firestore
        return await recalculateDailyGoal();
      } catch (e) {
        debugPrint('Firestore getDailyGoal error: $e');
      }
    }

    return DailyGoalModel.initial();
  }

  // Fetch Recent Activities directly from Firestore
  Future<List<ActivityModel>> getRecentActivities() async {
    if (isFirestoreAvailable) {
      try {
        final query = await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .collection('activities')
            .orderBy('timestamp', descending: true)
            .get();

        return query.docs
            .map((d) => ActivityModel.fromJson({...d.data(), 'id': d.id}))
            .toList();
      } catch (e) {
        debugPrint('Firestore getRecentActivities error: $e');
      }
    }

    return <ActivityModel>[];
  }

  // Add new workout activity to Firestore and recalculate real daily stats
  Future<void> addActivity(ActivityModel activity) async {
    if (isFirestoreAvailable) {
      try {
        await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .collection('activities')
            .doc(activity.id)
            .set(activity.toJson(), SetOptions(merge: true));

        // Automatically recalculate real aggregated goal in Firestore
        await recalculateDailyGoal();
        debugPrint('Activity saved to Firestore: ${activity.title}');
      } catch (e) {
        debugPrint('Error saving activity to Firestore: $e');
      }
    }
  }

  // Recalculate daily goal from actual user activities logged in Firestore
  Future<DailyGoalModel> recalculateDailyGoal() async {
    if (!isFirestoreAvailable) return DailyGoalModel.initial();

    try {
      final query = await _firestore!
          .collection('users')
          .doc(_currentUserId)
          .collection('activities')
          .get();

      final now = DateTime.now();
      final todayStr = DateFormat('yyyy-MM-dd').format(now);
      final todayStart = DateTime(now.year, now.month, now.day);
      final mondayThisWeek = todayStart.subtract(Duration(days: now.weekday - 1));
      final nextMonday = mondayThisWeek.add(const Duration(days: 7));

      int todaySteps = 0;
      int todayCalories = 0;
      int todayMinutes = 0;
      int todayWorkouts = 0;

      final firstDayOfMonth = DateTime(now.year, now.month, 1);
      final lastDayOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

      final Map<String, int> weeklySteps = {
        'Mon': 0,
        'Tue': 0,
        'Wed': 0,
        'Thu': 0,
        'Fri': 0,
        'Sat': 0,
        'Sun': 0,
      };

      final Map<String, int> weeklyCalories = {
        'Mon': 0,
        'Tue': 0,
        'Wed': 0,
        'Thu': 0,
        'Fri': 0,
        'Sat': 0,
        'Sun': 0,
      };

      final Map<String, int> weeklyDuration = {
        'Mon': 0,
        'Tue': 0,
        'Wed': 0,
        'Thu': 0,
        'Fri': 0,
        'Sat': 0,
        'Sun': 0,
      };

      final Map<String, int> monthlySteps = {
        'W1': 0,
        'W2': 0,
        'W3': 0,
        'W4': 0,
      };

      final Map<String, int> monthlyCalories = {
        'W1': 0,
        'W2': 0,
        'W3': 0,
        'W4': 0,
      };

      final Map<String, int> monthlyDuration = {
        'W1': 0,
        'W2': 0,
        'W3': 0,
        'W4': 0,
      };

      for (final doc in query.docs) {
        final act = ActivityModel.fromJson({...doc.data(), 'id': doc.id});
        final actDate = act.timestamp.toLocal();

        // Check if activity is from today
        if (actDate.year == now.year && actDate.month == now.month && actDate.day == now.day) {
          todaySteps += act.steps ?? 0;
          todayCalories += act.caloriesBurned;
          todayMinutes += act.durationMinutes;
          todayWorkouts += 1;
        }

        // Aggregate weekly steps, calories, and duration for current calendar week (Mon - Sun)
        if (!actDate.isBefore(mondayThisWeek) && actDate.isBefore(nextMonday)) {
          final dayName = DateFormat('EEE').format(actDate); // Mon, Tue, etc.
          if (weeklySteps.containsKey(dayName)) {
            weeklySteps[dayName] = (weeklySteps[dayName] ?? 0) + (act.steps ?? 0);
            weeklyCalories[dayName] = (weeklyCalories[dayName] ?? 0) + act.caloriesBurned;
            weeklyDuration[dayName] = (weeklyDuration[dayName] ?? 0) + act.durationMinutes;
          }
        }

        // Aggregate monthly steps, calories, and duration for current calendar month
        if (!actDate.isBefore(firstDayOfMonth) && !actDate.isAfter(lastDayOfMonth)) {
          final dayNum = actDate.day;
          final String weekKey;
          if (dayNum <= 7) {
            weekKey = 'W1';
          } else if (dayNum <= 14) {
            weekKey = 'W2';
          } else if (dayNum <= 21) {
            weekKey = 'W3';
          } else {
            weekKey = 'W4';
          }

          monthlySteps[weekKey] = (monthlySteps[weekKey] ?? 0) + (act.steps ?? 0);
          monthlyCalories[weekKey] = (monthlyCalories[weekKey] ?? 0) + act.caloriesBurned;
          monthlyDuration[weekKey] = (monthlyDuration[weekKey] ?? 0) + act.durationMinutes;
        }
      }

      // Fetch user's existing target settings if any
      final goalDoc = await _firestore!
          .collection('users')
          .doc(_currentUserId)
          .collection('goals')
          .doc('today')
          .get();

      int targetSteps = 10000;
      int targetCalories = 500;
      int targetMinutes = 45;
      int targetWorkouts = 5;

      if (goalDoc.exists && goalDoc.data() != null) {
        final data = goalDoc.data()!;
        targetSteps = (data['targetSteps'] as num?)?.toInt() ?? 10000;
        targetCalories = (data['targetCalories'] as num?)?.toInt() ?? 500;
        targetMinutes = (data['targetDurationMinutes'] as num?)?.toInt() ?? 45;
        targetWorkouts = (data['targetWorkouts'] as num?)?.toInt() ?? 5;
      }

      final computedGoal = DailyGoalModel(
        currentSteps: todaySteps,
        targetSteps: targetSteps,
        caloriesBurned: todayCalories,
        targetCalories: targetCalories,
        activeDurationMinutes: todayMinutes,
        targetDurationMinutes: targetMinutes,
        workoutsCount: todayWorkouts,
        targetWorkouts: targetWorkouts,
        weeklySteps: weeklySteps,
        weeklyCalories: weeklyCalories,
        weeklyDuration: weeklyDuration,
        monthlySteps: monthlySteps,
        monthlyCalories: monthlyCalories,
        monthlyDuration: monthlyDuration,
        date: todayStr,
      );

      // Save computed goal to Firestore
      await _firestore!
          .collection('users')
          .doc(_currentUserId)
          .collection('goals')
          .doc('today')
          .set(computedGoal.toJson(), SetOptions(merge: true));

      return computedGoal;
    } catch (e) {
      debugPrint('Error recalculating goal from Firestore: $e');
      return DailyGoalModel.initial();
    }
  }

  // Save or update daily goal targets in Firestore
  Future<void> saveDailyGoal(DailyGoalModel goal) async {
    if (isFirestoreAvailable) {
      try {
        await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .collection('goals')
            .doc('today')
            .set(goal.toJson(), SetOptions(merge: true));
        debugPrint('Daily goal successfully synced to Firestore');
      } catch (e) {
        debugPrint('Error saving daily goal to Firestore: $e');
      }
    }
  }

  // Delete activity from Firestore and recompute
  Future<void> deleteActivity(String activityId) async {
    if (isFirestoreAvailable) {
      try {
        await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .collection('activities')
            .doc(activityId)
            .delete();
        await recalculateDailyGoal();
      } catch (e) {
        debugPrint('Error deleting activity from Firestore: $e');
      }
    }
  }

  // Stream notifications in real-time from Firestore
  Stream<List<NotificationModel>>? streamNotifications() {
    if (isFirestoreAvailable) {
      return _firestore!
          .collection('users')
          .doc(_currentUserId)
          .collection('notifications')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return NotificationModel.fromJson({...data, 'id': doc.id});
        }).toList();
      });
    }
    return null;
  }

  // Save special goal completion notification to Firestore
  Future<void> addNotification(NotificationModel notification) async {
    if (isFirestoreAvailable) {
      try {
        await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .collection('notifications')
            .doc(notification.id)
            .set(notification.toJson(), SetOptions(merge: true));
        debugPrint('Goal notification saved to Firestore: ${notification.title}');
      } catch (e) {
        debugPrint('Error saving notification to Firestore: $e');
      }
    }
  }

  // Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    if (isFirestoreAvailable) {
      try {
        await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .collection('notifications')
            .doc(notificationId)
            .update({'isRead': true});
      } catch (e) {
        debugPrint('Error marking notification as read: $e');
      }
    }
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    if (isFirestoreAvailable) {
      try {
        final query = await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .collection('notifications')
            .get();
        for (final doc in query.docs) {
          await doc.reference.delete();
        }
      } catch (e) {
        debugPrint('Error clearing notifications: $e');
      }
    }
  }

  // Calculate real consecutive workout day streak
  int calculateStreak(List<ActivityModel> activities) {
    if (activities.isEmpty) return 0;

    final Set<String> distinctDays = activities
        .map((a) => DateFormat('yyyy-MM-dd').format(a.timestamp.toLocal()))
        .toSet();

    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final yesterdayStr = DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 1)));

    if (!distinctDays.contains(todayStr) && !distinctDays.contains(yesterdayStr)) {
      return 0;
    }

    int streak = 0;
    DateTime checkDate = distinctDays.contains(todayStr)
        ? now
        : now.subtract(const Duration(days: 1));

    while (distinctDays.contains(DateFormat('yyyy-MM-dd').format(checkDate))) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return streak;
  }

  // Calculate real workouts count for the current calendar month
  int calculateThisMonthWorkouts(List<ActivityModel> activities) {
    final now = DateTime.now();
    return activities.where((a) {
      final d = a.timestamp.toLocal();
      return d.year == now.year && d.month == now.month;
    }).length;
  }

  // Save app rating to Firestore
  Future<void> saveRating(int rating, {String? feedback}) async {
    if (isFirestoreAvailable) {
      try {
        await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .set({
          'rating': rating,
          'ratingFeedback': feedback,
          'ratedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        await _firestore!
            .collection('app_ratings')
            .doc(_currentUserId)
            .set({
          'userId': _currentUserId,
          'rating': rating,
          'feedback': feedback,
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        debugPrint('App rating ($rating stars) saved to Firestore');
      } catch (e) {
        debugPrint('Error saving rating to Firestore: $e');
      }
    }
  }

  // Get user's saved rating from Firestore
  Future<int?> getRating() async {
    if (isFirestoreAvailable) {
      try {
        final doc = await _firestore!.collection('users').doc(_currentUserId).get();
        if (doc.exists && doc.data() != null) {
          return doc.data()?['rating'] as int?;
        }
      } catch (e) {
        debugPrint('Error getting rating: $e');
      }
    }
    return null;
  }

  // Save user preferences (notifications, 2FA, units)
  Future<void> savePreferences(Map<String, dynamic> preferences) async {
    if (isFirestoreAvailable) {
      try {
        await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .set({
          'preferences': preferences,
        }, SetOptions(merge: true));
        debugPrint('Preferences saved to Firestore');
      } catch (e) {
        debugPrint('Error saving preferences: $e');
      }
    }
  }

  // Get user preferences from Firestore
  Future<Map<String, dynamic>?> getPreferences() async {
    if (isFirestoreAvailable) {
      try {
        final doc = await _firestore!.collection('users').doc(_currentUserId).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          if (data['preferences'] is Map<String, dynamic>) {
            return Map<String, dynamic>.from(data['preferences']);
          }
        }
      } catch (e) {
        debugPrint('Error getting preferences: $e');
      }
    }
    return null;
  }

  // Save Support / Contact message to Firestore
  Future<bool> sendSupportMessage({
    required String subject,
    required String message,
    String? category,
    String? userEmail,
    String? userName,
  }) async {
    if (isFirestoreAvailable) {
      try {
        final email = userEmail ?? FirebaseAuth.instance.currentUser?.email ?? 'anonymous@fittrack.com';
        final name = userName ?? FirebaseAuth.instance.currentUser?.displayName ?? 'FitTrack User';
        final ticketData = {
          'userId': _currentUserId,
          'userName': name,
          'userEmail': email,
          'category': category ?? 'General Support',
          'subject': subject,
          'message': message,
          'status': 'open',
          'createdAt': FieldValue.serverTimestamp(),
        };

        // 1. Save to global 'support_tickets' collection for admin
        await _firestore!.collection('support_tickets').add(ticketData);

        // 2. Also save to user's subcollection for personal history
        await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .collection('support_messages')
            .add(ticketData);

        debugPrint('Support message saved to Firestore successfully');
        return true;
      } catch (e) {
        debugPrint('Error saving support message to Firestore: $e');
        return false;
      }
    }
    return false;
  }

  // Update user name in Firebase Auth & Firestore
  Future<void> updateProfileName(String newName) async {
    if (isFirestoreAvailable) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        await user?.updateDisplayName(newName);

        await _firestore!
            .collection('users')
            .doc(_currentUserId)
            .set({
          'name': newName,
        }, SetOptions(merge: true));
        debugPrint('Profile name updated to $newName');
      } catch (e) {
        debugPrint('Error updating profile name: $e');
      }
    }
  }
}

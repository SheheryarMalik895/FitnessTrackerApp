import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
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

  // Fetch the saved goal targets. Progress is always computed from activities.
  Future<DailyGoalModel> getDailyGoal() async {
    if (!isFirestoreAvailable) return DailyGoalModel.initial();

    final doc = await _firestore!
        .collection('users')
        .doc(_currentUserId)
        .collection('goals')
        .doc('today')
        .get();
    final data = doc.data();
    return data == null ? DailyGoalModel.initial() : DailyGoalModel.fromJson(data);
  }

  // Fetch all activities, newest first
  Future<List<ActivityModel>> getRecentActivities() async {
    if (!isFirestoreAvailable) return <ActivityModel>[];

    final query = await _firestore!
        .collection('users')
        .doc(_currentUserId)
        .collection('activities')
        .orderBy('timestamp', descending: true)
        .get();

    return query.docs
        .map((d) => ActivityModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  // Save a workout. Errors are passed on so that the UI can report them.
  Future<void> addActivity(ActivityModel activity) async {
    if (!isFirestoreAvailable) return;

    await _firestore!
        .collection('users')
        .doc(_currentUserId)
        .collection('activities')
        .doc(activity.id)
        .set(activity.toJson(), SetOptions(merge: true));
  }

  // Save or update daily goal targets in Firestore
  Future<void> saveDailyGoal(DailyGoalModel goal) async {
    if (!isFirestoreAvailable) return;

    await _firestore!
        .collection('users')
        .doc(_currentUserId)
        .collection('goals')
        .doc('today')
        .set(goal.toJson(), SetOptions(merge: true));
  }

  // Delete a workout from Firestore
  Future<void> deleteActivity(String activityId) async {
    if (!isFirestoreAvailable) return;

    await _firestore!
        .collection('users')
        .doc(_currentUserId)
        .collection('activities')
        .doc(activityId)
        .delete();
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

  // Mark notifications as read
  Future<void> markNotificationsAsRead(Iterable<String> notificationIds) async {
    if (!isFirestoreAvailable) return;
    try {
      final collection = _firestore!
          .collection('users')
          .doc(_currentUserId)
          .collection('notifications');
      final batch = _firestore!.batch();
      for (final id in notificationIds) {
        batch.set(collection.doc(id), {'isRead': true}, SetOptions(merge: true));
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error marking notifications as read: $e');
    }
  }

  // Clear all notifications. Today's are only hidden, otherwise the goal check
  // would create them again; older ones are deleted.
  Future<void> clearAllNotifications() async {
    if (!isFirestoreAvailable) return;
    try {
      final query = await _firestore!
          .collection('users')
          .doc(_currentUserId)
          .collection('notifications')
          .get();
      final now = DateTime.now();
      final batch = _firestore!.batch();
      for (final doc in query.docs) {
        final date = NotificationModel.fromJson(doc.data()).timestamp.toLocal();
        final isToday =
            date.year == now.year && date.month == now.month && date.day == now.day;
        if (isToday) {
          batch.update(doc.reference, {'isCleared': true, 'isRead': true});
        } else {
          batch.delete(doc.reference);
        }
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error clearing notifications: $e');
    }
  }

  // Number of consecutive days with a workout, ending today or yesterday
  int calculateStreak(List<ActivityModel> activities, {DateTime? now}) {
    final days = activities.map((a) {
      final d = a.timestamp.toLocal();
      return DateTime(d.year, d.month, d.day);
    }).toSet();

    final today = now ?? DateTime.now();
    var day = DateTime(today.year, today.month, today.day);
    if (!days.contains(day)) {
      day = DateTime(day.year, day.month, day.day - 1);
    }

    var streak = 0;
    while (days.contains(day)) {
      streak++;
      day = DateTime(day.year, day.month, day.day - 1);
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
          return (doc.data()?['rating'] as num?)?.toInt();
        }
      } catch (e) {
        debugPrint('Error getting rating: $e');
      }
    }
    return null;
  }

  // Save user preferences (notifications, theme)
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
    if (!isFirestoreAvailable) return;

    await FirebaseAuth.instance.currentUser?.updateDisplayName(newName);
    await _firestore!
        .collection('users')
        .doc(_currentUserId)
        .set({'name': newName}, SetOptions(merge: true));
  }
}

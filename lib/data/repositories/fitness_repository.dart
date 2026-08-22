import '../models/activity_model.dart';
import '../models/daily_goal_model.dart';
import '../models/notification_model.dart';
import '../services/fitness_service.dart';

class FitnessRepository {
  final FitnessService _fitnessService;

  FitnessRepository({FitnessService? fitnessService})
      : _fitnessService = fitnessService ?? FitnessService();

  Stream<DailyGoalModel>? streamDailyGoal() {
    return _fitnessService.streamDailyGoal();
  }

  Stream<List<ActivityModel>>? streamRecentActivities() {
    return _fitnessService.streamRecentActivities();
  }

  Stream<List<NotificationModel>>? streamNotifications() {
    return _fitnessService.streamNotifications();
  }

  Future<DailyGoalModel> getDailyGoal() {
    return _fitnessService.getDailyGoal();
  }

  Future<DailyGoalModel> recalculateDailyGoal() {
    return _fitnessService.recalculateDailyGoal();
  }

  Future<List<ActivityModel>> getRecentActivities() {
    return _fitnessService.getRecentActivities();
  }

  Future<void> addActivity(ActivityModel activity) {
    return _fitnessService.addActivity(activity);
  }

  Future<void> saveDailyGoal(DailyGoalModel goal) {
    return _fitnessService.saveDailyGoal(goal);
  }

  Future<void> deleteActivity(String activityId) {
    return _fitnessService.deleteActivity(activityId);
  }

  Future<void> addNotification(NotificationModel notification) {
    return _fitnessService.addNotification(notification);
  }

  Future<void> markNotificationAsRead(String notificationId) {
    return _fitnessService.markNotificationAsRead(notificationId);
  }

  Future<void> clearAllNotifications() {
    return _fitnessService.clearAllNotifications();
  }

  int calculateStreak(List<ActivityModel> activities) {
    return _fitnessService.calculateStreak(activities);
  }

  int calculateThisMonthWorkouts(List<ActivityModel> activities) {
    return _fitnessService.calculateThisMonthWorkouts(activities);
  }

  Future<void> saveRating(int rating, {String? feedback}) {
    return _fitnessService.saveRating(rating, feedback: feedback);
  }

  Future<int?> getRating() {
    return _fitnessService.getRating();
  }

  Future<void> savePreferences(Map<String, dynamic> preferences) {
    return _fitnessService.savePreferences(preferences);
  }

  Future<Map<String, dynamic>?> getPreferences() {
    return _fitnessService.getPreferences();
  }

  Future<void> updateProfileName(String newName) {
    return _fitnessService.updateProfileName(newName);
  }

  Future<bool> sendSupportMessage({
    required String subject,
    required String message,
    String? category,
    String? userEmail,
    String? userName,
  }) {
    return _fitnessService.sendSupportMessage(
      subject: subject,
      message: message,
      category: category,
      userEmail: userEmail,
      userName: userName,
    );
  }
}

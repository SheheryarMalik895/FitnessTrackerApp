import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum NotificationType { goalSteps, goalCalories, goalDuration, general }

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;

  /// Dismissed by the user. Kept for the rest of the day so that the same
  /// notification is not created again right after "Clear All".
  final bool isCleared;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.isCleared = false,
  });

  String get relativeTimeAgo {
    final now = DateTime.now();
    final localTime = timestamp.toLocal();
    final diff = now.difference(localTime);

    if (diff.isNegative || diff.inSeconds < 60) {
      return 'Just now';
    } else if (diff.inMinutes < 60) {
      final mins = diff.inMinutes;
      return '$mins ${mins == 1 ? 'min' : 'mins'} ago';
    } else if (diff.inHours < 24 &&
        localTime.year == now.year &&
        localTime.month == now.month &&
        localTime.day == now.day) {
      final hrs = diff.inHours;
      return '$hrs ${hrs == 1 ? 'hr' : 'hrs'} ago';
    } else {
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final isYesterday = localTime.year == yesterday.year &&
          localTime.month == yesterday.month &&
          localTime.day == yesterday.day;
      if (isYesterday) {
        return 'Yesterday, ${DateFormat('h:mm a').format(localTime)}';
      } else if (diff.inDays < 7) {
        return DateFormat('EEE, h:mm a').format(localTime);
      } else {
        return DateFormat('MMM d, h:mm a').format(localTime);
      }
    }
  }

  IconData get icon {
    switch (type) {
      case NotificationType.goalSteps:
        return Icons.directions_walk_rounded;
      case NotificationType.goalCalories:
        return Icons.local_fire_department_rounded;
      case NotificationType.goalDuration:
        return Icons.timer_rounded;
      case NotificationType.general:
        return Icons.notifications_active_rounded;
    }
  }

  Color get iconColor {
    switch (type) {
      case NotificationType.goalSteps:
        return const Color(0xFF00A896);
      case NotificationType.goalCalories:
        return const Color(0xFFFF7A00);
      case NotificationType.goalDuration:
        return const Color(0xFF0284C7);
      case NotificationType.general:
        return const Color(0xFFA855F7);
    }
  }

  Color get iconBgColor {
    switch (type) {
      case NotificationType.goalSteps:
        return const Color(0xFFE6F7F5);
      case NotificationType.goalCalories:
        return const Color(0xFFFFF4EB);
      case NotificationType.goalDuration:
        return const Color(0xFFE0F2FE);
      case NotificationType.general:
        return const Color(0xFFF3E8FF);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'isCleared': isCleared,
    };
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.general,
      ),
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
      isCleared: json['isCleared'] as bool? ?? false,
    );
  }

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    NotificationType? type,
    DateTime? timestamp,
    bool? isRead,
    bool? isCleared,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      isCleared: isCleared ?? this.isCleared,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum ActivityType { running, cycling, swimming, gym, yoga, walking, hiit, jumpRope }

class ActivityModel {
  final String id;
  final String title;
  final ActivityType type;
  final int durationMinutes;
  final int caloriesBurned;
  final DateTime timestamp;
  final String? timeLabel;
  final double? distanceKm;
  final int? steps;
  final String? notes;

  const ActivityModel({
    required this.id,
    required this.title,
    required this.type,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.timestamp,
    this.timeLabel,
    this.distanceKm,
    this.steps,
    this.notes,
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

  String get formattedSubtitle {
    return '$durationMinutes min · $relativeTimeAgo';
  }

  IconData get icon {
    switch (type) {
      case ActivityType.running:
        return Icons.directions_run_rounded;
      case ActivityType.cycling:
        return Icons.directions_bike_rounded;
      case ActivityType.yoga:
        return Icons.self_improvement_rounded;
      case ActivityType.walking:
        return Icons.directions_walk_rounded;
      case ActivityType.swimming:
        return Icons.pool_rounded;
      case ActivityType.gym:
        return Icons.fitness_center_rounded;
      case ActivityType.hiit:
        return Icons.bolt_rounded;
      case ActivityType.jumpRope:
        return Icons.all_inclusive_rounded;
    }
  }

  Color get iconColor {
    switch (type) {
      case ActivityType.running:
        return const Color(0xFF00A896);
      case ActivityType.cycling:
        return const Color(0xFF0284C7);
      case ActivityType.yoga:
        return const Color(0xFF0D9488);
      case ActivityType.walking:
        return const Color(0xFFF59E0B);
      case ActivityType.swimming:
        return const Color(0xFF06B6D4);
      case ActivityType.gym:
        return const Color(0xFF9333EA);
      case ActivityType.hiit:
        return const Color(0xFFFF7A00);
      case ActivityType.jumpRope:
        return const Color(0xFF6366F1);
    }
  }

  Color get iconBackgroundColor {
    switch (type) {
      case ActivityType.running:
        return const Color(0xFFE6F7F5);
      case ActivityType.cycling:
        return const Color(0xFFE0F2FE);
      case ActivityType.yoga:
        return const Color(0xFFCCFBF1);
      case ActivityType.walking:
        return const Color(0xFFFEF3C7);
      case ActivityType.swimming:
        return const Color(0xFFE0F7FA);
      case ActivityType.gym:
        return const Color(0xFFF3E8FF);
      case ActivityType.hiit:
        return const Color(0xFFFFF4EB);
      case ActivityType.jumpRope:
        return const Color(0xFFEEF2FF);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type.name,
      'durationMinutes': durationMinutes,
      'caloriesBurned': caloriesBurned,
      'timestamp': timestamp.toIso8601String(),
      'timeLabel': timeLabel,
      'distanceKm': distanceKm,
      'steps': steps,
      'notes': notes,
    };
  }

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Activity',
      type: ActivityType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ActivityType.running,
      ),
      durationMinutes: (json['durationMinutes'] as num?)?.round() ?? 0,
      caloriesBurned: (json['caloriesBurned'] as num?)?.round() ?? 0,
      timestamp: json['timestamp'] != null
          ? (DateTime.tryParse(json['timestamp'] as String)?.toLocal() ?? DateTime.now())
          : DateTime.now(),
      timeLabel: json['timeLabel'] as String?,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      steps: (json['steps'] as num?)?.round(),
      notes: json['notes'] as String?,
    );
  }
}

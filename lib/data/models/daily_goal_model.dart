class DailyGoalModel {
  final int currentSteps;
  final int targetSteps;
  final int caloriesBurned;
  final int targetCalories;
  final int activeDurationMinutes;
  final int targetDurationMinutes;
  final int workoutsCount;
  final int targetWorkouts;
  final Map<String, int> weeklySteps; // e.g. {'Mon': 0, 'Tue': 0, ...}
  final Map<String, int> weeklyCalories; // e.g. {'Mon': 0, 'Tue': 0, ...}
  final Map<String, int> weeklyDuration; // e.g. {'Mon': 0, 'Tue': 0, ...}
  final Map<String, int> monthlySteps; // e.g. {'W1': 0, 'W2': 0, 'W3': 0, 'W4': 0}
  final Map<String, int> monthlyCalories; // e.g. {'W1': 0, 'W2': 0, 'W3': 0, 'W4': 0}
  final Map<String, int> monthlyDuration; // e.g. {'W1': 0, 'W2': 0, 'W3': 0, 'W4': 0}
  final String? date; // 'yyyy-MM-dd'

  const DailyGoalModel({
    required this.currentSteps,
    required this.targetSteps,
    required this.caloriesBurned,
    this.targetCalories = 500,
    required this.activeDurationMinutes,
    this.targetDurationMinutes = 45,
    required this.workoutsCount,
    this.targetWorkouts = 5,
    required this.weeklySteps,
    this.weeklyCalories = const {
      'Mon': 0,
      'Tue': 0,
      'Wed': 0,
      'Thu': 0,
      'Fri': 0,
      'Sat': 0,
      'Sun': 0,
    },
    this.weeklyDuration = const {
      'Mon': 0,
      'Tue': 0,
      'Wed': 0,
      'Thu': 0,
      'Fri': 0,
      'Sat': 0,
      'Sun': 0,
    },
    this.monthlySteps = const {
      'W1': 0,
      'W2': 0,
      'W3': 0,
      'W4': 0,
    },
    this.monthlyCalories = const {
      'W1': 0,
      'W2': 0,
      'W3': 0,
      'W4': 0,
    },
    this.monthlyDuration = const {
      'W1': 0,
      'W2': 0,
      'W3': 0,
      'W4': 0,
    },
    this.date,
  });

  double get completionPercentage {
    if (targetSteps == 0) return 0.0;
    final ratio = currentSteps / targetSteps;
    return ratio > 1.0 ? 1.0 : ratio;
  }

  int get completionPercentInt => (completionPercentage * 100).round();

  int get stepsRemaining {
    final diff = targetSteps - currentSteps;
    return diff > 0 ? diff : 0;
  }

  int get totalWeeklySteps {
    return weeklySteps.values.fold(0, (sum, steps) => sum + steps);
  }

  int get totalWeeklyCalories {
    return weeklyCalories.values.fold(0, (sum, cal) => sum + cal);
  }

  int get totalWeeklyDuration {
    return weeklyDuration.values.fold(0, (sum, dur) => sum + dur);
  }

  int get totalMonthlySteps {
    return monthlySteps.values.fold(0, (sum, steps) => sum + steps);
  }

  int get totalMonthlyCalories {
    return monthlyCalories.values.fold(0, (sum, cal) => sum + cal);
  }

  int get totalMonthlyDuration {
    return monthlyDuration.values.fold(0, (sum, dur) => sum + dur);
  }

  DailyGoalModel copyWith({
    int? currentSteps,
    int? targetSteps,
    int? caloriesBurned,
    int? targetCalories,
    int? activeDurationMinutes,
    int? targetDurationMinutes,
    int? workoutsCount,
    int? targetWorkouts,
    Map<String, int>? weeklySteps,
    Map<String, int>? weeklyCalories,
    Map<String, int>? weeklyDuration,
    Map<String, int>? monthlySteps,
    Map<String, int>? monthlyCalories,
    Map<String, int>? monthlyDuration,
    String? date,
  }) {
    return DailyGoalModel(
      currentSteps: currentSteps ?? this.currentSteps,
      targetSteps: targetSteps ?? this.targetSteps,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      targetCalories: targetCalories ?? this.targetCalories,
      activeDurationMinutes: activeDurationMinutes ?? this.activeDurationMinutes,
      targetDurationMinutes: targetDurationMinutes ?? this.targetDurationMinutes,
      workoutsCount: workoutsCount ?? this.workoutsCount,
      targetWorkouts: targetWorkouts ?? this.targetWorkouts,
      weeklySteps: weeklySteps ?? this.weeklySteps,
      weeklyCalories: weeklyCalories ?? this.weeklyCalories,
      weeklyDuration: weeklyDuration ?? this.weeklyDuration,
      monthlySteps: monthlySteps ?? this.monthlySteps,
      monthlyCalories: monthlyCalories ?? this.monthlyCalories,
      monthlyDuration: monthlyDuration ?? this.monthlyDuration,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentSteps': currentSteps,
      'targetSteps': targetSteps,
      'caloriesBurned': caloriesBurned,
      'targetCalories': targetCalories,
      'activeDurationMinutes': activeDurationMinutes,
      'targetDurationMinutes': targetDurationMinutes,
      'workoutsCount': workoutsCount,
      'targetWorkouts': targetWorkouts,
      'weeklySteps': weeklySteps,
      'weeklyCalories': weeklyCalories,
      'weeklyDuration': weeklyDuration,
      'monthlySteps': monthlySteps,
      'monthlyCalories': monthlyCalories,
      'monthlyDuration': monthlyDuration,
      'date': date,
    };
  }

  factory DailyGoalModel.fromJson(Map<String, dynamic> json) {
    Map<String, int> parseMap(dynamic map, Map<String, int> fallback) {
      if (map is Map) {
        return map.map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
      }
      return fallback;
    }

    const defaultWeekly = {
      'Mon': 0,
      'Tue': 0,
      'Wed': 0,
      'Thu': 0,
      'Fri': 0,
      'Sat': 0,
      'Sun': 0,
    };

    const defaultMonthly = {
      'W1': 0,
      'W2': 0,
      'W3': 0,
      'W4': 0,
    };

    return DailyGoalModel(
      currentSteps: (json['currentSteps'] as num?)?.toInt() ?? 0,
      targetSteps: (json['targetSteps'] as num?)?.toInt() ?? 10000,
      caloriesBurned: (json['caloriesBurned'] as num?)?.toInt() ?? 0,
      targetCalories: (json['targetCalories'] as num?)?.toInt() ?? 500,
      activeDurationMinutes: (json['activeDurationMinutes'] as num?)?.toInt() ?? 0,
      targetDurationMinutes: (json['targetDurationMinutes'] as num?)?.toInt() ?? 45,
      workoutsCount: (json['workoutsCount'] as num?)?.toInt() ?? 0,
      targetWorkouts: (json['targetWorkouts'] as num?)?.toInt() ?? 5,
      weeklySteps: parseMap(json['weeklySteps'], defaultWeekly),
      weeklyCalories: parseMap(json['weeklyCalories'], defaultWeekly),
      weeklyDuration: parseMap(json['weeklyDuration'], defaultWeekly),
      monthlySteps: parseMap(json['monthlySteps'], defaultMonthly),
      monthlyCalories: parseMap(json['monthlyCalories'], defaultMonthly),
      monthlyDuration: parseMap(json['monthlyDuration'], defaultMonthly),
      date: json['date'] as String?,
    );
  }

  static DailyGoalModel initial() {
    return const DailyGoalModel(
      currentSteps: 0,
      targetSteps: 10000,
      caloriesBurned: 0,
      targetCalories: 500,
      activeDurationMinutes: 0,
      targetDurationMinutes: 45,
      workoutsCount: 0,
      targetWorkouts: 5,
      weeklySteps: {
        'Mon': 0,
        'Tue': 0,
        'Wed': 0,
        'Thu': 0,
        'Fri': 0,
        'Sat': 0,
        'Sun': 0,
      },
      weeklyCalories: {
        'Mon': 0,
        'Tue': 0,
        'Wed': 0,
        'Thu': 0,
        'Fri': 0,
        'Sat': 0,
        'Sun': 0,
      },
      weeklyDuration: {
        'Mon': 0,
        'Tue': 0,
        'Wed': 0,
        'Thu': 0,
        'Fri': 0,
        'Sat': 0,
        'Sun': 0,
      },
      monthlySteps: {
        'W1': 0,
        'W2': 0,
        'W3': 0,
        'W4': 0,
      },
      monthlyCalories: {
        'W1': 0,
        'W2': 0,
        'W3': 0,
        'W4': 0,
      },
      monthlyDuration: {
        'W1': 0,
        'W2': 0,
        'W3': 0,
        'W4': 0,
      },
    );
  }
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final int dailyStepGoal;
  final int dailyCalorieGoal;
  final int dailyWorkoutGoalMinutes;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    this.dailyStepGoal = 10000,
    this.dailyCalorieGoal = 500,
    this.dailyWorkoutGoalMinutes = 45,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json, {String? id}) {
    return UserModel(
      id: id ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      profileImage: json['profileImage'],
      dailyStepGoal: (json['dailyStepGoal'] as num?)?.toInt() ?? 10000,
      dailyCalorieGoal: (json['dailyCalorieGoal'] as num?)?.toInt() ?? 500,
      dailyWorkoutGoalMinutes:
          (json['dailyWorkoutGoalMinutes'] as num?)?.toInt() ?? 45,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'dailyStepGoal': dailyStepGoal,
      'dailyCalorieGoal': dailyCalorieGoal,
      'dailyWorkoutGoalMinutes': dailyWorkoutGoalMinutes,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? profileImage,
    int? dailyStepGoal,
    int? dailyCalorieGoal,
    int? dailyWorkoutGoalMinutes,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      dailyWorkoutGoalMinutes:
          dailyWorkoutGoalMinutes ?? this.dailyWorkoutGoalMinutes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

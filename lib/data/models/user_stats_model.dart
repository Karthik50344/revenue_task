import 'package:equatable/equatable.dart';

class UserStatsModel extends Equatable {
  final int tasksCompletedToday;
  final int totalTasksCompleted;
  final int currentPoints;
  final int dailyTaskLimit;
  final DateTime lastTaskCompletedAt;

  const UserStatsModel({
    required this.tasksCompletedToday,
    required this.totalTasksCompleted,
    required this.currentPoints,
    required this.dailyTaskLimit,
    required this.lastTaskCompletedAt,
  });

  factory UserStatsModel.fromJson(Map<String, dynamic> json) {
    return UserStatsModel(
      tasksCompletedToday: json['tasksCompletedToday'] as int? ?? 0,
      totalTasksCompleted: json['totalTasksCompleted'] as int? ?? 0,
      currentPoints: json['currentPoints'] as int? ?? 0,
      dailyTaskLimit: json['dailyTaskLimit'] as int? ?? 10,
      lastTaskCompletedAt: json['lastTaskCompletedAt'] != null
          ? DateTime.parse(json['lastTaskCompletedAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tasksCompletedToday': tasksCompletedToday,
      'totalTasksCompleted': totalTasksCompleted,
      'currentPoints': currentPoints,
      'dailyTaskLimit': dailyTaskLimit,
      'lastTaskCompletedAt': lastTaskCompletedAt.toIso8601String(),
    };
  }

  UserStatsModel copyWith({
    int? tasksCompletedToday,
    int? totalTasksCompleted,
    int? currentPoints,
    int? dailyTaskLimit,
    DateTime? lastTaskCompletedAt,
  }) {
    return UserStatsModel(
      tasksCompletedToday: tasksCompletedToday ?? this.tasksCompletedToday,
      totalTasksCompleted: totalTasksCompleted ?? this.totalTasksCompleted,
      currentPoints: currentPoints ?? this.currentPoints,
      dailyTaskLimit: dailyTaskLimit ?? this.dailyTaskLimit,
      lastTaskCompletedAt: lastTaskCompletedAt ?? this.lastTaskCompletedAt,
    );
  }

  int get remainingTasks => dailyTaskLimit - tasksCompletedToday;

  @override
  List<Object?> get props => [
    tasksCompletedToday,
    totalTasksCompleted,
    currentPoints,
    dailyTaskLimit,
    lastTaskCompletedAt,
  ];

  @override
  String toString() {
    return 'UserStatsModel(tasksToday: $tasksCompletedToday, points: $currentPoints)';
  }
}
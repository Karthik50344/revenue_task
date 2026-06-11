import 'package:equatable/equatable.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/use_task_model.dart';

abstract class TasksState extends Equatable {
  const TasksState();
  @override
  List<Object?> get props => [];
}

class TasksInitial extends TasksState {}

class TasksLoading extends TasksState {}

class TasksLoaded extends TasksState {
  final List<TaskModel> tasks;
  final List<UserTaskModel> completedToday;
  final int totalPoints;
  final int dailyLimit;

  const TasksLoaded({
    required this.tasks,
    required this.completedToday,
    required this.totalPoints,
    this.dailyLimit = 10,
  });

  int get completedTodayCount => completedToday.length;
  int get remainingToday => (dailyLimit - completedTodayCount).clamp(0, dailyLimit);
  bool get dailyLimitReached => completedTodayCount >= dailyLimit;

  Set<String> get completedTaskIds =>
      completedToday.map((t) => t.taskId).toSet();

  bool isTaskCompletedToday(String taskId) =>
      completedTaskIds.contains(taskId);

  TasksLoaded copyWith({
    List<TaskModel>? tasks,
    List<UserTaskModel>? completedToday,
    int? totalPoints,
    int? dailyLimit,
  }) {
    return TasksLoaded(
      tasks: tasks ?? this.tasks,
      completedToday: completedToday ?? this.completedToday,
      totalPoints: totalPoints ?? this.totalPoints,
      dailyLimit: dailyLimit ?? this.dailyLimit,
    );
  }

  @override
  List<Object?> get props =>
      [tasks, completedToday, totalPoints, dailyLimit];
}

class TasksError extends TasksState {
  final String message;
  const TasksError(this.message);
  @override
  List<Object?> get props => [message];
}

class TaskInProgress extends TasksState {
  final String taskId;
  const TaskInProgress(this.taskId);
  @override
  List<Object?> get props => [taskId];
}

class TaskCompleted extends TasksState {
  final String taskId;
  final int pointsEarned;
  final TasksLoaded updatedState;
  const TaskCompleted(
      {required this.taskId,
        required this.pointsEarned,
        required this.updatedState});
  @override
  List<Object?> get props => [taskId, pointsEarned, updatedState];
}

class TaskCompletionError extends TasksState {
  final String message;
  final TasksLoaded previousState;
  const TaskCompletionError(
      {required this.message, required this.previousState});
  @override
  List<Object?> get props => [message, previousState];
}
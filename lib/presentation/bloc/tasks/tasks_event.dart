import 'package:equatable/equatable.dart';

abstract class TasksEvent extends Equatable {
  const TasksEvent();
  @override
  List<Object?> get props => [];
}

class LoadTasks extends TasksEvent {
  final String userId;
  const LoadTasks(this.userId);
  @override
  List<Object?> get props => [userId];
}

class RefreshTasks extends TasksEvent {
  final String userId;
  const RefreshTasks(this.userId);
  @override
  List<Object?> get props => [userId];
}

class StartTask extends TasksEvent {
  final String taskId;
  final String userId;
  const StartTask({required this.taskId, required this.userId});
  @override
  List<Object?> get props => [taskId, userId];
}

class CompleteTask extends TasksEvent {
  final String taskId;
  final String userId;
  final int points;
  const CompleteTask(
      {required this.taskId, required this.userId, required this.points});
  @override
  List<Object?> get props => [taskId, userId, points];
}

class AdWatched extends TasksEvent {
  final String taskId;
  final String userId;
  final int points;
  const AdWatched(
      {required this.taskId, required this.userId, required this.points});
  @override
  List<Object?> get props => [taskId, userId, points];
}

class AdFailed extends TasksEvent {
  final String reason;
  const AdFailed(this.reason);
  @override
  List<Object?> get props => [reason];
}
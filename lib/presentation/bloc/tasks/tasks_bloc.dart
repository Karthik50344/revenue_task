import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/use_task_model.dart';
import '../../../data/repositories/task_repository.dart';
import 'tasks_event.dart';
import 'tasks_state.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  final TaskRepository taskRepository;

  TasksBloc({required this.taskRepository}) : super(TasksInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<RefreshTasks>(_onRefreshTasks);
    on<StartTask>(_onStartTask);
    on<CompleteTask>(_onCompleteTask);
    on<AdWatched>(_onAdWatched);
    on<AdFailed>(_onAdFailed);
  }

  Future<void> _onLoadTasks(
      LoadTasks event, Emitter<TasksState> emit) async {
    emit(TasksLoading());
    await _fetchAndEmit(event.userId, emit);
  }

  Future<void> _onRefreshTasks(
      RefreshTasks event, Emitter<TasksState> emit) async {
    await _fetchAndEmit(event.userId, emit);
  }

  Future<void> _fetchAndEmit(
      String userId, Emitter<TasksState> emit) async {
    final tasksResult = await taskRepository.getActiveTasks();
    final completedResult = await taskRepository.getTodayUserTasks(userId);
    final pointsResult = await taskRepository.getUserPoints(userId);

    tasksResult.fold(
          (failure) => emit(TasksError(failure.message)),
          (tasks) {
        final completed = completedResult.getOrElse(() => []);
        final points = pointsResult.getOrElse(() => 0);
        emit(TasksLoaded(
          tasks: tasks,
          completedToday: completed,
          totalPoints: points,
        ));
      },
    );
  }

  Future<void> _onStartTask(
      StartTask event, Emitter<TasksState> emit) async {
    emit(TaskInProgress(event.taskId));
  }

  Future<void> _onCompleteTask(
      CompleteTask event, Emitter<TasksState> emit) async {
    final result = await taskRepository.completeTask(
        event.userId, event.taskId, event.points);

    await result.fold(
          (failure) async {
        // Reload state on error
        await _fetchAndEmit(event.userId, emit);
        final currentLoaded = state;
        if (currentLoaded is TasksLoaded) {
          emit(TaskCompletionError(
              message: failure.message, previousState: currentLoaded));
        } else {
          emit(TasksError(failure.message));
        }
      },
          (userTask) async {
        // Reload fresh data after completing
        final tasksResult = await taskRepository.getActiveTasks();
        final completedResult =
        await taskRepository.getTodayUserTasks(event.userId);
        final pointsResult = await taskRepository.getUserPoints(event.userId);

        final tasks = tasksResult.getOrElse(() => []);
        final completedList =
        completedResult.getOrElse(() => <UserTaskModel>[]);
        final points = pointsResult.getOrElse(() => 0);

        final updatedState = TasksLoaded(
          tasks: tasks,
          completedToday: completedList,
          totalPoints: points,
        );
        emit(TaskCompleted(
          taskId: event.taskId,
          pointsEarned: event.points,
          updatedState: updatedState,
        ));
      },
    );
  }

  Future<void> _onAdWatched(
      AdWatched event, Emitter<TasksState> emit) async {
    // Ad watched successfully — complete the task
    add(CompleteTask(
        taskId: event.taskId,
        userId: event.userId,
        points: event.points));
  }

  Future<void> _onAdFailed(
      AdFailed event, Emitter<TasksState> emit) async {
    final current = state;
    if (current is TasksLoaded) {
      emit(TaskCompletionError(
          message: 'Ad failed: ${event.reason}', previousState: current));
    }
  }
}
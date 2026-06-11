import 'package:dartz/dartz.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../datasources/remote/task_datasource.dart';
import '../models/task_model.dart';
import '../models/use_task_model.dart';

abstract class TaskRepository {
  Future<Either<Failure, List<TaskModel>>> getActiveTasks();
  Future<Either<Failure, List<UserTaskModel>>> getTodayUserTasks(String userId);
  Future<Either<Failure, UserTaskModel>> completeTask(
      String userId, String taskId, int points);
  Future<Either<Failure, int>> getUserPoints(String userId);
}

class TaskRepositoryImpl implements TaskRepository {
  final TaskDataSource taskDataSource;
  final NetworkInfo networkInfo;

  TaskRepositoryImpl({
    required this.taskDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<TaskModel>>> getActiveTasks() async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final tasks = await taskDataSource.getActiveTasks();
      return Right(tasks);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<UserTaskModel>>> getTodayUserTasks(
      String userId) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final tasks = await taskDataSource.getTodayUserTasks(userId);
      return Right(tasks);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserTaskModel>> completeTask(
      String userId, String taskId, int points) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final userTask =
      await taskDataSource.completeTask(userId, taskId, points);
      return Right(userTask);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getUserPoints(String userId) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final points = await taskDataSource.getUserPoints(userId);
      return Right(points);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
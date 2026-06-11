import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/task_model.dart';
import '../../models/transaction_model.dart';
import '../../models/use_task_model.dart';

abstract class TaskDataSource {
  Future<List<TaskModel>> getActiveTasks();
  Future<List<UserTaskModel>> getTodayUserTasks(String userId);
  Future<UserTaskModel> completeTask(
      String userId, String taskId, int points);
  Future<int> getUserPoints(String userId);
}

class TaskDataSourceImpl implements TaskDataSource {
  final FirebaseFirestore firestore;

  TaskDataSourceImpl({required this.firestore});

  @override
  Future<List<TaskModel>> getActiveTasks() async {
    try {
      final snapshot = await firestore
          .collection(AppConstants.tasksCollection)
          .where('isActive', isEqualTo: true)
          .get();
      return snapshot.docs
          .map((doc) => TaskModel.fromJson(doc.data(), doc.id))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException('Failed to load tasks: ${e.message}');
    }
  }

  @override
  Future<List<UserTaskModel>> getTodayUserTasks(String userId) async {
    try {
      final todayStart = DateTime.now();
      final start =
      DateTime(todayStart.year, todayStart.month, todayStart.day);
      final end = start.add(const Duration(days: 1));

      final snapshot = await firestore
          .collection(AppConstants.userTasksCollection)
          .where('userId', isEqualTo: userId)
          .where('completedAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('completedAt', isLessThan: Timestamp.fromDate(end))
          .get();

      return snapshot.docs
          .map((doc) => UserTaskModel.fromJson(doc.data(), doc.id))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException('Failed to load user tasks: ${e.message}');
    }
  }

  @override
  Future<UserTaskModel> completeTask(
      String userId, String taskId, int points) async {
    try {
      final batch = firestore.batch();

      // 1. Record completed user task
      final userTaskRef =
      firestore.collection(AppConstants.userTasksCollection).doc();
      final userTask = UserTaskModel(
        id: userTaskRef.id,
        userId: userId,
        taskId: taskId,
        completedAt: DateTime.now(),
        pointsEarned: points,
        status: 'completed',
      );
      batch.set(userTaskRef, userTask.toJson());

      // 2. Record earning transaction
      final txRef =
      firestore.collection(AppConstants.transactionsCollection).doc();
      final tx = TransactionModel(
        id: txRef.id,
        userId: userId,
        type: AppConstants.transactionTypeEarning,
        amount: points * AppConstants.pointToDollarRate,
        status: AppConstants.transactionStatusCompleted,
        description: 'Task completion reward',
        createdAt: DateTime.now(),
      );
      batch.set(txRef, tx.toJson());

      // 3. Update wallet balance and totalEarned
      final walletRef =
      firestore.collection(AppConstants.walletsCollection).doc(userId);
      batch.update(walletRef, {
        'balance':
        FieldValue.increment(points * AppConstants.pointToDollarRate),
        'totalEarned':
        FieldValue.increment(points * AppConstants.pointToDollarRate),
        'lastUpdated': Timestamp.now(),
      });

      await batch.commit();
      return userTask;
    } on FirebaseException catch (e) {
      throw ServerException('Failed to complete task: ${e.message}');
    }
  }

  @override
  Future<int> getUserPoints(String userId) async {
    try {
      final snapshot = await firestore
          .collection(AppConstants.userTasksCollection)
          .where('userId', isEqualTo: userId)
          .get();
      return snapshot.docs.fold<int>(
        0,
            (sum, doc) => sum + (doc.data()['pointsEarned'] as int? ?? 0),
      );
    } on FirebaseException catch (e) {
      throw ServerException('Failed to get points: ${e.message}');
    }
  }
}
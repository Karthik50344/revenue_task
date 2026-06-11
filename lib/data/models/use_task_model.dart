import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class UserTaskModel extends Equatable {
  final String id;
  final String userId;
  final String taskId;
  final DateTime completedAt;
  final int pointsEarned;
  final String status; // completed / pending

  const UserTaskModel({
    required this.id,
    required this.userId,
    required this.taskId,
    required this.completedAt,
    required this.pointsEarned,
    this.status = 'completed',
  });

  factory UserTaskModel.fromJson(Map<String, dynamic> json, String docId) {
    return UserTaskModel(
      id: docId,
      userId: json['userId'] as String,
      taskId: json['taskId'] as String,
      completedAt: (json['completedAt'] as Timestamp).toDate(),
      pointsEarned: json['pointsEarned'] as int? ?? 0,
      status: json['status'] as String? ?? 'completed',
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'taskId': taskId,
    'completedAt': Timestamp.fromDate(completedAt),
    'pointsEarned': pointsEarned,
    'status': status,
  };

  @override
  List<Object?> get props =>
      [id, userId, taskId, completedAt, pointsEarned, status];
}
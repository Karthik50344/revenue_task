import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import '../../core/constants/app_constants.dart';

class TransactionModel extends Equatable {
  final String id;
  final String userId;
  final String type; // earning / withdrawal / bonus
  final double amount;
  final String status; // pending / completed / failed
  final String description;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.status,
    required this.description,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json, String docId) {
    return TransactionModel(
      id: docId,
      userId: json['userId'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      description: json['description'] as String? ?? '',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'type': type,
      'amount': amount,
      'status': status,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  bool get isEarning => type == AppConstants.transactionTypeEarning;
  bool get isWithdrawal => type == AppConstants.transactionTypeWithdrawal;
  bool get isBonus => type == AppConstants.transactionTypeBonus;
  bool get isPending => status == AppConstants.transactionStatusPending;
  bool get isCompleted => status == AppConstants.transactionStatusCompleted;
  bool get isFailed => status == AppConstants.transactionStatusFailed;

  @override
  List<Object?> get props =>
      [id, userId, type, amount, status, description, createdAt];
}
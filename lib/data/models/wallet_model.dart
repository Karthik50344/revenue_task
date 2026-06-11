import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class WalletModel extends Equatable {
  final String userId;
  final double balance;
  final double totalEarned;
  final double totalWithdrawn;
  final String currency;
  final DateTime lastUpdated;

  const WalletModel({
    required this.userId,
    required this.balance,
    required this.totalEarned,
    required this.totalWithdrawn,
    this.currency = 'USD',
    required this.lastUpdated,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      userId: json['userId'] as String,
      balance: (json['balance'] as num).toDouble(),
      totalEarned: (json['totalEarned'] as num).toDouble(),
      totalWithdrawn: (json['totalWithdrawn'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      lastUpdated: (json['lastUpdated'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'balance': balance,
      'totalEarned': totalEarned,
      'totalWithdrawn': totalWithdrawn,
      'currency': currency,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }

  WalletModel copyWith({
    String? userId,
    double? balance,
    double? totalEarned,
    double? totalWithdrawn,
    String? currency,
    DateTime? lastUpdated,
  }) {
    return WalletModel(
      userId: userId ?? this.userId,
      balance: balance ?? this.balance,
      totalEarned: totalEarned ?? this.totalEarned,
      totalWithdrawn: totalWithdrawn ?? this.totalWithdrawn,
      currency: currency ?? this.currency,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    balance,
    totalEarned,
    totalWithdrawn,
    currency,
    lastUpdated,
  ];

  @override
  String toString() {
    return 'WalletModel(userId: $userId, balance: $balance, totalEarned: $totalEarned)';
  }
}
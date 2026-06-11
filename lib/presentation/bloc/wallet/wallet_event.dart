import 'package:equatable/equatable.dart';

abstract class WalletEvent extends Equatable {
  const WalletEvent();
  @override
  List<Object?> get props => [];
}

class LoadWallet extends WalletEvent {
  final String userId;
  const LoadWallet(this.userId);
  @override
  List<Object?> get props => [userId];
}

class LoadTransactions extends WalletEvent {
  final String userId;
  const LoadTransactions(this.userId);
  @override
  List<Object?> get props => [userId];
}

class RequestWithdrawal extends WalletEvent {
  final String userId;
  final double amount;
  final String paymentMethod;
  final String paymentDetails;

  const RequestWithdrawal({
    required this.userId,
    required this.amount,
    required this.paymentMethod,
    required this.paymentDetails,
  });

  @override
  List<Object?> get props => [userId, amount, paymentMethod, paymentDetails];
}

class RefreshWallet extends WalletEvent {
  final String userId;
  const RefreshWallet(this.userId);
  @override
  List<Object?> get props => [userId];
}
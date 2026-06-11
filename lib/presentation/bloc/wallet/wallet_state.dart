import 'package:equatable/equatable.dart';
import '../../../data/models/wallet_model.dart';
import '../../../data/models/transaction_model.dart';

abstract class WalletState extends Equatable {
  const WalletState();
  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final WalletModel wallet;
  final List<TransactionModel> transactions;

  const WalletLoaded({
    required this.wallet,
    required this.transactions,
  });

  WalletLoaded copyWith({
    WalletModel? wallet,
    List<TransactionModel>? transactions,
  }) {
    return WalletLoaded(
      wallet: wallet ?? this.wallet,
      transactions: transactions ?? this.transactions,
    );
  }

  @override
  List<Object?> get props => [wallet, transactions];
}

class WalletError extends WalletState {
  final String message;
  const WalletError(this.message);
  @override
  List<Object?> get props => [message];
}

class WithdrawalLoading extends WalletState {}

class WithdrawalSuccess extends WalletState {
  final String transactionId;
  const WithdrawalSuccess(this.transactionId);
  @override
  List<Object?> get props => [transactionId];
}

class WithdrawalError extends WalletState {
  final String message;
  const WithdrawalError(this.message);
  @override
  List<Object?> get props => [message];
}
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/wallet_repository.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final WalletRepository walletRepository;

  WalletBloc({required this.walletRepository}) : super(WalletInitial()) {
    on<LoadWallet>(_onLoadWallet);
    on<LoadTransactions>(_onLoadTransactions);
    on<RequestWithdrawal>(_onRequestWithdrawal);
    on<RefreshWallet>(_onRefreshWallet);
  }

  Future<void> _onLoadWallet(
      LoadWallet event, Emitter<WalletState> emit) async {
    emit(WalletLoading());
    final walletResult = await walletRepository.getWallet(event.userId);
    await walletResult.fold(
          (failure) async => emit(WalletError(failure.message)),
          (wallet) async {
        final txResult = await walletRepository.getTransactions(event.userId);
        txResult.fold(
              (failure) =>
              emit(WalletLoaded(wallet: wallet, transactions: const [])),
              (transactions) =>
              emit(WalletLoaded(wallet: wallet, transactions: transactions)),
        );
      },
    );
  }

  Future<void> _onLoadTransactions(
      LoadTransactions event, Emitter<WalletState> emit) async {
    if (state is WalletLoaded) {
      final currentState = state as WalletLoaded;
      final result =
      await walletRepository.getTransactions(event.userId);
      result.fold(
            (failure) => null,
            (transactions) =>
            emit(currentState.copyWith(transactions: transactions)),
      );
    }
  }

  Future<void> _onRequestWithdrawal(
      RequestWithdrawal event, Emitter<WalletState> emit) async {
    final currentState = state;
    emit(WithdrawalLoading());

    final result = await walletRepository.requestWithdrawal(
      event.userId,
      event.amount,
      event.paymentMethod,
      event.paymentDetails,
    );

    result.fold(
          (failure) => emit(WithdrawalError(failure.message)),
          (txId) async {
        emit(WithdrawalSuccess(txId));
        // Reload wallet after successful withdrawal
        add(LoadWallet(event.userId));
      },
    );
  }

  Future<void> _onRefreshWallet(
      RefreshWallet event, Emitter<WalletState> emit) async {
    final walletResult = await walletRepository.getWallet(event.userId);
    await walletResult.fold(
          (failure) async => emit(WalletError(failure.message)),
          (wallet) async {
        final txResult =
        await walletRepository.getTransactions(event.userId);
        txResult.fold(
              (failure) =>
              emit(WalletLoaded(wallet: wallet, transactions: const [])),
              (transactions) =>
              emit(WalletLoaded(wallet: wallet, transactions: transactions)),
        );
      },
    );
  }
}
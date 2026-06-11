import 'package:dartz/dartz.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../datasources/remote/wallet_datasource.dart';
import '../models/wallet_model.dart';
import '../models/transaction_model.dart';

abstract class WalletRepository {
  Future<Either<Failure, WalletModel>> getWallet(String userId);
  Future<Either<Failure, List<TransactionModel>>> getTransactions(String userId,
      {int limit = 15});
  Future<Either<Failure, String>> requestWithdrawal(
      String userId, double amount, String paymentMethod, String paymentDetails);
}

class WalletRepositoryImpl implements WalletRepository {
  final WalletDataSource walletDataSource;
  final NetworkInfo networkInfo;

  WalletRepositoryImpl({
    required this.walletDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, WalletModel>> getWallet(String userId) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      var wallet = await walletDataSource.getWallet(userId);
      if (wallet == null) {
        await walletDataSource.createWallet(userId);
        wallet = await walletDataSource.getWallet(userId);
      }
      return Right(wallet!);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TransactionModel>>> getTransactions(
      String userId, {int limit = 15}) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final transactions =
      await walletDataSource.getTransactions(userId, limit: limit);
      return Right(transactions);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> requestWithdrawal(String userId,
      double amount, String paymentMethod, String paymentDetails) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final txId = await walletDataSource.requestWithdrawal(
          userId, amount, paymentMethod, paymentDetails);
      return Right(txId);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
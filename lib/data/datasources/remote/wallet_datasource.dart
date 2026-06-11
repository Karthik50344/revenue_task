import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/wallet_model.dart';
import '../../models/transaction_model.dart';

abstract class WalletDataSource {
  Future<WalletModel?> getWallet(String userId);
  Future<void> createWallet(String userId);
  Future<List<TransactionModel>> getTransactions(String userId, {int limit = 15});
  Future<String> requestWithdrawal(
      String userId, double amount, String paymentMethod, String paymentDetails);
}

class WalletDataSourceImpl implements WalletDataSource {
  final FirebaseFirestore firestore;

  WalletDataSourceImpl({required this.firestore});

  @override
  Future<WalletModel?> getWallet(String userId) async {
    try {
      final doc = await firestore
          .collection(AppConstants.walletsCollection)
          .doc(userId)
          .get();

      if (!doc.exists) return null;
      return WalletModel.fromJson(doc.data()!);
    } on FirebaseException catch (e) {
      throw ServerException('Failed to get wallet: ${e.message}');
    }
  }

  @override
  Future<void> createWallet(String userId) async {
    try {
      final wallet = WalletModel(
        userId: userId,
        balance: 0.0,
        totalEarned: 0.0,
        totalWithdrawn: 0.0,
        lastUpdated: DateTime.now(),
      );
      await firestore
          .collection(AppConstants.walletsCollection)
          .doc(userId)
          .set(wallet.toJson());
    } on FirebaseException catch (e) {
      throw ServerException('Failed to create wallet: ${e.message}');
    }
  }

  @override
  Future<List<TransactionModel>> getTransactions(String userId,
      {int limit = 15}) async {
    try {
      final snapshot = await firestore
          .collection(AppConstants.transactionsCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => TransactionModel.fromJson(doc.data(), doc.id))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException('Failed to get transactions: ${e.message}');
    }
  }

  @override
  Future<String> requestWithdrawal(String userId, double amount,
      String paymentMethod, String paymentDetails) async {
    try {
      // Check wallet balance first
      final wallet = await getWallet(userId);
      if (wallet == null || wallet.balance < amount) {
        throw ServerException('Insufficient balance');
      }

      // Create withdrawal transaction document
      final docRef =
      firestore.collection(AppConstants.transactionsCollection).doc();
      final transaction = TransactionModel(
        id: docRef.id,
        userId: userId,
        type: AppConstants.transactionTypeWithdrawal,
        amount: amount,
        status: AppConstants.transactionStatusPending,
        description: 'Withdrawal via $paymentMethod',
        createdAt: DateTime.now(),
      );

      // Write both in a batch: deduct balance + add transaction
      final batch = firestore.batch();
      batch.set(docRef, transaction.toJson());
      batch.update(
        firestore.collection(AppConstants.walletsCollection).doc(userId),
        {
          'balance': FieldValue.increment(-amount),
          'totalWithdrawn': FieldValue.increment(amount),
          'lastUpdated': Timestamp.now(),
        },
      );
      await batch.commit();

      return docRef.id;
    } on FirebaseException catch (e) {
      throw ServerException('Withdrawal failed: ${e.message}');
    }
  }
}
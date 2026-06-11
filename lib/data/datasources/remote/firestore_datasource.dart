import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/user_model.dart';

abstract class FirestoreDataSource {
  Future<void> createUser(UserModel user);
  Future<UserModel?> getUser(String userId);
  Future<void> updateUser(UserModel user);
  Future<void> updateLastLogin(String userId);
  Future<void> acceptTermsAndConditions(String userId);
}

class FirestoreDataSourceImpl implements FirestoreDataSource {
  final FirebaseFirestore firestore;

  FirestoreDataSourceImpl({required this.firestore});

  @override
  Future<void> createUser(UserModel user) async {
    try {
      await firestore
          .collection(AppConstants.usersCollection)
          .doc(user.id)
          .set(user.toJson());
    } on FirebaseException catch (e) {
      throw ServerException('Failed to create user: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to create user: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (!doc.exists) {
        return null;
      }

      return UserModel.fromJson(doc.data()!);
    } on FirebaseException catch (e) {
      throw ServerException('Failed to get user: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to get user: ${e.toString()}');
    }
  }

  @override
  Future<void> updateUser(UserModel user) async {
    try {
      await firestore
          .collection(AppConstants.usersCollection)
          .doc(user.id)
          .update(user.toJson());
    } on FirebaseException catch (e) {
      throw ServerException('Failed to update user: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to update user: ${e.toString()}');
    }
  }

  @override
  Future<void> updateLastLogin(String userId) async {
    try {
      await firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'lastLoginAt': Timestamp.now(),
      });
    } on FirebaseException catch (e) {
      throw ServerException('Failed to update last login: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to update last login: ${e.toString()}');
    }
  }

  @override
  Future<void> acceptTermsAndConditions(String userId) async {
    try {
      await firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'hasAcceptedTerms': true,
      });
    } on FirebaseException catch (e) {
      throw ServerException('Failed to accept terms: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to accept terms: ${e.toString()}');
    }
  }
}
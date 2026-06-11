import 'package:dartz/dartz.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../datasources/local/local_storage_datasource.dart';
import '../datasources/remote/firebase_auth_datasource.dart';
import '../datasources/remote/firestore_datasource.dart';
import '../models/user_model.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserModel>> signInWithEmailAndPassword(
      String email,
      String password,
      );
  Future<Either<Failure, UserModel>> signUpWithEmailAndPassword(
      String email,
      String password,
      String name,
      );
  Future<Either<Failure, UserModel>> signInWithGoogle();
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);
  Future<Either<Failure, UserModel?>> getCurrentUser();
  Future<Either<Failure, void>> acceptTermsAndConditions(String userId);
  Future<bool> isLoggedIn();
}

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource authDataSource;
  final FirestoreDataSource firestoreDataSource;
  final LocalStorageDataSource localStorageDataSource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.authDataSource,
    required this.firestoreDataSource,
    required this.localStorageDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, UserModel>> signInWithEmailAndPassword(
      String email,
      String password,
      ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final firebaseUser =
      await authDataSource.signInWithEmailAndPassword(email, password);

      if (firebaseUser == null) {
        return const Left(AuthFailure('Sign in failed'));
      }

      final userModel = await firestoreDataSource.getUser(firebaseUser.uid);

      if (userModel == null) {
        return const Left(AuthFailure('User data not found'));
      }

      await firestoreDataSource.updateLastLogin(firebaseUser.uid);
      await localStorageDataSource.saveUserId(firebaseUser.uid);
      await localStorageDataSource.saveLoginStatus(true);

      return Right(userModel);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel>> signUpWithEmailAndPassword(
      String email,
      String password,
      String name,
      ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final firebaseUser =
      await authDataSource.signUpWithEmailAndPassword(email, password);

      if (firebaseUser == null) {
        return const Left(AuthFailure('Sign up failed'));
      }

      final userModel = UserModel(
        id: firebaseUser.uid,
        email: email,
        name: name,
        photoUrl: firebaseUser.photoURL,
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
        hasAcceptedTerms: false,
        isActive: true,
      );

      await firestoreDataSource.createUser(userModel);
      await localStorageDataSource.saveUserId(firebaseUser.uid);
      await localStorageDataSource.saveLoginStatus(true);

      return Right(userModel);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel>> signInWithGoogle() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final firebaseUser = await authDataSource.signInWithGoogle();

      if (firebaseUser == null) {
        return const Left(AuthFailure('Google sign in failed'));
      }

      UserModel? userModel = await firestoreDataSource.getUser(firebaseUser.uid);

      if (userModel == null) {
        userModel = UserModel(
          id: firebaseUser.uid,
          email: firebaseUser.email!,
          name: firebaseUser.displayName ?? 'User',
          photoUrl: firebaseUser.photoURL,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
          hasAcceptedTerms: false,
          isActive: true,
        );

        await firestoreDataSource.createUser(userModel);
      } else {
        await firestoreDataSource.updateLastLogin(firebaseUser.uid);
      }

      await localStorageDataSource.saveUserId(firebaseUser.uid);
      await localStorageDataSource.saveLoginStatus(true);

      return Right(userModel);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await authDataSource.signOut();
      await localStorageDataSource.clearAll();
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await authDataSource.sendPasswordResetEmail(email);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel?>> getCurrentUser() async {
    try {
      final userId = await localStorageDataSource.getUserId();
      if (userId == null) {
        return const Right(null);
      }

      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure());
      }

      final userModel = await firestoreDataSource.getUser(userId);
      return Right(userModel);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> acceptTermsAndConditions(String userId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await firestoreDataSource.acceptTermsAndConditions(userId);
      await localStorageDataSource.saveTermsAcceptance(true);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      return await localStorageDataSource.getLoginStatus();
    } catch (e) {
      return false;
    }
  }
}
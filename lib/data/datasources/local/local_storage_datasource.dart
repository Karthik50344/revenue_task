import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';

abstract class LocalStorageDataSource {
  Future<void> saveUserId(String userId);
  Future<String?> getUserId();
  Future<void> saveLoginStatus(bool isLoggedIn);
  Future<bool> getLoginStatus();
  Future<void> saveTermsAcceptance(bool accepted);
  Future<bool> getTermsAcceptance();
  Future<void> clearAll();
}

class LocalStorageDataSourceImpl implements LocalStorageDataSource {
  final SharedPreferences sharedPreferences;
  final FlutterSecureStorage secureStorage;

  LocalStorageDataSourceImpl({
    required this.sharedPreferences,
    required this.secureStorage,
  });

  @override
  Future<void> saveUserId(String userId) async {
    try {
      await secureStorage.write(
        key: AppConstants.userIdKey,
        value: userId,
      );
    } catch (e) {
      throw CacheException('Failed to save user ID: ${e.toString()}');
    }
  }

  @override
  Future<String?> getUserId() async {
    try {
      return await secureStorage.read(key: AppConstants.userIdKey);
    } catch (e) {
      throw CacheException('Failed to get user ID: ${e.toString()}');
    }
  }

  @override
  Future<void> saveLoginStatus(bool isLoggedIn) async {
    try {
      await sharedPreferences.setBool(
        AppConstants.isLoggedInKey,
        isLoggedIn,
      );
    } catch (e) {
      throw CacheException('Failed to save login status: ${e.toString()}');
    }
  }

  @override
  Future<bool> getLoginStatus() async {
    try {
      return sharedPreferences.getBool(AppConstants.isLoggedInKey) ?? false;
    } catch (e) {
      throw CacheException('Failed to get login status: ${e.toString()}');
    }
  }

  @override
  Future<void> saveTermsAcceptance(bool accepted) async {
    try {
      await sharedPreferences.setBool(
        AppConstants.hasAcceptedTermsKey,
        accepted,
      );
    } catch (e) {
      throw CacheException('Failed to save terms acceptance: ${e.toString()}');
    }
  }

  @override
  Future<bool> getTermsAcceptance() async {
    try {
      return sharedPreferences.getBool(AppConstants.hasAcceptedTermsKey) ??
          false;
    } catch (e) {
      throw CacheException('Failed to get terms acceptance: ${e.toString()}');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await Future.wait([
        sharedPreferences.clear(),
        secureStorage.deleteAll(),
      ]);
    } catch (e) {
      throw CacheException('Failed to clear storage: ${e.toString()}');
    }
  }
}
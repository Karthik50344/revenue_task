import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/theme/app_theme.dart';
import 'core/network/network_info.dart';
import 'data/datasources/remote/firebase_auth_datasource.dart';
import 'data/datasources/remote/firestore_datasource.dart';
import 'data/datasources/remote/wallet_datasource.dart';
import 'data/datasources/local/local_storage_datasource.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/wallet_repository.dart';
import 'data/datasources/remote/task_datasource.dart';
import 'data/repositories/task_repository.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/wallet/wallet_bloc.dart';
import 'presentation/bloc/tasks/tasks_bloc.dart';
import 'presentation/routes/app_router.dart';

class MyApp extends StatelessWidget {
  final NetworkInfo networkInfo;
  final SharedPreferences sharedPreferences;
  final FlutterSecureStorage secureStorage;

  const MyApp({
    super.key,
    required this.networkInfo,
    required this.sharedPreferences,
    required this.secureStorage,
  });

  @override
  Widget build(BuildContext context) {
    // Initialize data sources
    final firebaseAuth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    final googleSignIn = GoogleSignIn();

    final firebaseAuthDataSource = FirebaseAuthDataSourceImpl(
      firebaseAuth: firebaseAuth,
      googleSignIn: googleSignIn,
    );

    final firestoreDataSource = FirestoreDataSourceImpl(
      firestore: firestore,
    );

    final localStorageDataSource = LocalStorageDataSourceImpl(
      sharedPreferences: sharedPreferences,
      secureStorage: secureStorage,
    );

    final walletDataSource = WalletDataSourceImpl(firestore: firestore);

    // Initialize repository
    final authRepository = AuthRepositoryImpl(
      authDataSource: firebaseAuthDataSource,
      firestoreDataSource: firestoreDataSource,
      localStorageDataSource: localStorageDataSource,
      networkInfo: networkInfo,
    );

    final taskDataSource = TaskDataSourceImpl(firestore: firestore);

    final walletRepository = WalletRepositoryImpl(
      walletDataSource: walletDataSource,
      networkInfo: networkInfo,
    );

    final taskRepository = TaskRepositoryImpl(
      taskDataSource: taskDataSource,
      networkInfo: networkInfo,
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<NetworkInfo>.value(value: networkInfo),
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<WalletRepository>.value(value: walletRepository),
        RepositoryProvider<TaskRepository>.value(value: taskRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(authRepository: authRepository),
          ),
          BlocProvider<WalletBloc>(
            create: (context) =>
                WalletBloc(walletRepository: walletRepository),
          ),
          BlocProvider<TasksBloc>(
            create: (context) =>
                TasksBloc(taskRepository: taskRepository),
          ),
        ],
        child: MaterialApp.router(
          title: 'TaskRevenue',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
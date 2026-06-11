import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<SignInWithEmailAndPasswordRequested>(_onSignInWithEmailAndPassword);
    on<SignUpWithEmailAndPasswordRequested>(_onSignUpWithEmailAndPassword);
    on<SignInWithGoogleRequested>(_onSignInWithGoogle);
    on<SignOutRequested>(_onSignOut);
    on<SendPasswordResetEmailRequested>(_onSendPasswordResetEmail);
    on<AcceptTermsAndConditions>(_onAcceptTermsAndConditions);
  }

  Future<void> _onCheckAuthStatus(
      CheckAuthStatus event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    final isLoggedIn = await authRepository.isLoggedIn();

    if (!isLoggedIn) {
      emit(Unauthenticated());
      return;
    }

    final result = await authRepository.getCurrentUser();

    result.fold(
          (failure) => emit(Unauthenticated()),
          (user) {
        if (user == null) {
          emit(Unauthenticated());
        } else if (!user.hasAcceptedTerms) {
          emit(TermsAcceptanceRequired(user));
        } else {
          emit(Authenticated(user: user, hasAcceptedTerms: true));
        }
      },
    );
  }

  Future<void> _onSignInWithEmailAndPassword(
      SignInWithEmailAndPasswordRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    final result = await authRepository.signInWithEmailAndPassword(
      event.email,
      event.password,
    );

    result.fold(
          (failure) => emit(AuthError(failure.message)),
          (user) {
        if (!user.hasAcceptedTerms) {
          emit(TermsAcceptanceRequired(user));
        } else {
          emit(Authenticated(user: user, hasAcceptedTerms: true));
        }
      },
    );
  }

  Future<void> _onSignUpWithEmailAndPassword(
      SignUpWithEmailAndPasswordRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    final result = await authRepository.signUpWithEmailAndPassword(
      event.email,
      event.password,
      event.name,
    );

    result.fold(
          (failure) => emit(AuthError(failure.message)),
          (user) => emit(TermsAcceptanceRequired(user)),
    );
  }

  Future<void> _onSignInWithGoogle(
      SignInWithGoogleRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    final result = await authRepository.signInWithGoogle();

    result.fold(
          (failure) => emit(AuthError(failure.message)),
          (user) {
        if (!user.hasAcceptedTerms) {
          emit(TermsAcceptanceRequired(user));
        } else {
          emit(Authenticated(user: user, hasAcceptedTerms: true));
        }
      },
    );
  }

  Future<void> _onSignOut(
      SignOutRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    final result = await authRepository.signOut();

    result.fold(
          (failure) => emit(AuthError(failure.message)),
          (_) => emit(Unauthenticated()),
    );
  }

  Future<void> _onSendPasswordResetEmail(
      SendPasswordResetEmailRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    final result = await authRepository.sendPasswordResetEmail(event.email);

    result.fold(
          (failure) => emit(AuthError(failure.message)),
          (_) => emit(PasswordResetEmailSent()),
    );
  }

  Future<void> _onAcceptTermsAndConditions(
      AcceptTermsAndConditions event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    final result = await authRepository.acceptTermsAndConditions(event.userId);

    result.fold(
          (failure) => emit(AuthError(failure.message)),
          (_) async {
        final userResult = await authRepository.getCurrentUser();
        userResult.fold(
              (failure) => emit(AuthError(failure.message)),
              (user) {
            if (user != null) {
              emit(Authenticated(user: user, hasAcceptedTerms: true));
            }
          },
        );
      },
    );
  }
}
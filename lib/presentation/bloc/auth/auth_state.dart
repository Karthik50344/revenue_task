import 'package:equatable/equatable.dart';
import '../../../data/models/user_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final UserModel user;
  final bool hasAcceptedTerms;

  const Authenticated({
    required this.user,
    required this.hasAcceptedTerms,
  });

  @override
  List<Object?> get props => [user, hasAcceptedTerms];
}

class Unauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

class PasswordResetEmailSent extends AuthState {}

class TermsAcceptanceRequired extends AuthState {
  final UserModel user;

  const TermsAcceptanceRequired(this.user);

  @override
  List<Object?> get props => [user];
}

class TermsAccepted extends AuthState {
  final UserModel user;

  const TermsAccepted(this.user);

  @override
  List<Object?> get props => [user];
}
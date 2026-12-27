import 'package:equatable/equatable.dart';
import '../domain/models/user.dart';
import '../domain/models/session.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, failure }

class AuthState extends Equatable {
  final AuthStatus status;
  final User? user;
  final Session? session;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.session,
    this.errorMessage,
  });

  // Convenience flags to align with web IAM
  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isUnauthenticated => status == AuthStatus.unauthenticated;

  bool get isOperator => (user?.roles ?? const <String>[]).contains('OPERATOR');
  bool get isClient => (user?.roles ?? const <String>[]).contains('CLIENT');
  bool get isDriver => (user?.roles ?? const <String>[]).contains('DRIVER');

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    Session? session,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      session: session ?? this.session,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, session, errorMessage];
}

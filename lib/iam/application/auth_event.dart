import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  // For now this flag is not used on mobile. Session is always persisted,
  // same as the current web frontend.
  final bool rememberMe;

  LoginRequested({
    required this.email,
    required this.password,
    this.rememberMe = false,
  });

  @override
  List<Object?> get props => [email, password, rememberMe];
}

class RegisterRequested extends AuthEvent {
  final Map<String, dynamic> payload;
  RegisterRequested({required this.payload});

  @override
  List<Object?> get props => [payload];
}

class SendRecoveryRequested extends AuthEvent {
  final String email;
  SendRecoveryRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

class VerifyOtpRequested extends AuthEvent {
  final String email;
  final String code;
  VerifyOtpRequested({required this.email, required this.code});

  @override
  List<Object?> get props => [email, code];
}

class ResetPasswordRequested extends AuthEvent {
  final String email;
  final String newPassword;
  final String otpOrToken;

  ResetPasswordRequested({
    required this.email,
    required this.newPassword,
    required this.otpOrToken,
  });

  @override
  List<Object?> get props => [email, newPassword, otpOrToken];
}

class LogoutRequested extends AuthEvent {}

import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Internal: forwarded from the repository's auth-state stream.
final class AuthUserChanged extends AuthEvent {
  final AppUser? user;

  const AuthUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}

/// Internal: forwarded when an OAuth deep-link callback fails on the stream.
final class AuthErrorOccurred extends AuthEvent {
  final String message;

  const AuthErrorOccurred(this.message);

  @override
  List<Object?> get props => [message];
}

final class AuthSignInWithEmailRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthSignInWithEmailRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

final class AuthSignUpRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;

  const AuthSignUpRequested({
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [name, email, password];
}

/// Resends the 6-digit registration OTP via Supabase `resend()`.
final class AuthEmailOtpRequested extends AuthEvent {
  final String email;

  const AuthEmailOtpRequested(this.email);

  @override
  List<Object?> get props => [email];
}

/// Sends a 6-digit login OTP ONLY to an existing verified account
/// (`shouldCreateUser: false`). Fails when no account exists.
final class AuthLoginOtpRequested extends AuthEvent {
  final String email;

  const AuthLoginOtpRequested(this.email);

  @override
  List<Object?> get props => [email];
}

/// Submits the 6-digit OTP code via Supabase `verifyOTP(type: email)`.
final class AuthEmailOtpSubmitted extends AuthEvent {
  final String email;
  final String code;
  final bool isLoginOtp;

  const AuthEmailOtpSubmitted({
    required this.email,
    required this.code,
    this.isLoginOtp = false,
  });

  @override
  List<Object?> get props => [email, code, isLoginOtp];
}

final class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested();
}

/// Persists delivery address, postal code, place, and city for the signed-in user.
final class AuthSaveLocationRequested extends AuthEvent {
  final String city;
  final String postalCode;
  final String place;
  final String label;
  final String street;
  final String? landmark;

  const AuthSaveLocationRequested({
    required this.city,
    required this.postalCode,
    this.place = '',
    this.label = 'Home',
    this.street = '',
    this.landmark,
  });

  @override
  List<Object?> get props => [
        city,
        postalCode,
        place,
        label,
        street,
        landmark,
      ];
}

final class AuthPasswordResetRequested extends AuthEvent {
  final String email;

  const AuthPasswordResetRequested(this.email);

  @override
  List<Object?> get props => [email];
}

final class AuthPasswordRecoveryTriggered extends AuthEvent {
  const AuthPasswordRecoveryTriggered();
}

final class AuthPasswordUpdateSubmitted extends AuthEvent {
  final String newPassword;
  final String? email;
  final String? otpCode;

  const AuthPasswordUpdateSubmitted({
    required this.newPassword,
    this.email,
    this.otpCode,
  });

  @override
  List<Object?> get props => [newPassword, email, otpCode];
}

final class AuthProfileUpdateSubmitted extends AuthEvent {
  final String name;
  final String? phone;
  final String? photoUrl;
  final bool clearPhoto;

  const AuthProfileUpdateSubmitted({
    required this.name,
    this.phone,
    this.photoUrl,
    this.clearPhoto = false,
  });

  @override
  List<Object?> get props => [name, phone, photoUrl, clearPhoto];
}

final class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

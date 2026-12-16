import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  failure,
  passwordResetSent,
  passwordRecovery,
  passwordUpdated,

  /// A 6-digit verification or login OTP was emailed to [otpEmail].
  emailOtpSent,

  /// A new 6-digit OTP was resent cleanly to [otpEmail].
  emailOtpResent,

  /// Delivery location/address was saved.
  locationSaved,

  /// Profile details or avatar were saved.
  profileSaved,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final AppUser? user;
  final String? message;
  final String? otpEmail;

  /// True when the OTP flow was initiated from Login ("Login with Email OTP")
  /// rather than Sign-Up verification.
  final bool isLoginOtp;

  /// Populated when `signInWithPassword` rejects an unverified user so
  /// LoginPage can offer a quick jump to OTP verification.
  final String? unverifiedEmail;

  /// Populated when Login OTP or login finds no existing account so LoginPage
  /// can guide the user to Sign Up.
  final String? accountNotFoundEmail;

  const AuthState({
    required this.status,
    this.user,
    this.message,
    this.otpEmail,
    this.isLoginOtp = false,
    this.unverifiedEmail,
    this.accountNotFoundEmail,
  });

  const AuthState.initial()
      : status = AuthStatus.initial,
        user = null,
        message = null,
        otpEmail = null,
        isLoginOtp = false,
        unverifiedEmail = null,
        accountNotFoundEmail = null;

  const AuthState.loading({this.user})
      : status = AuthStatus.loading,
        message = null,
        otpEmail = null,
        isLoginOtp = false,
        unverifiedEmail = null,
        accountNotFoundEmail = null;

  const AuthState.authenticated(this.user)
      : status = AuthStatus.authenticated,
        message = null,
        otpEmail = null,
        isLoginOtp = false,
        unverifiedEmail = null,
        accountNotFoundEmail = null;

  const AuthState.unauthenticated()
      : status = AuthStatus.unauthenticated,
        user = null,
        message = null,
        otpEmail = null,
        isLoginOtp = false,
        unverifiedEmail = null,
        accountNotFoundEmail = null;

  const AuthState.failure(
    this.message, {
    this.user,
    this.unverifiedEmail,
    this.accountNotFoundEmail,
  })  : status = AuthStatus.failure,
        otpEmail = null,
        isLoginOtp = false;

  const AuthState.passwordResetSent({this.otpEmail})
      : status = AuthStatus.passwordResetSent,
        user = null,
        message = null,
        isLoginOtp = false,
        unverifiedEmail = null,
        accountNotFoundEmail = null;

  const AuthState.passwordRecovery()
      : status = AuthStatus.passwordRecovery,
        user = null,
        message = null,
        otpEmail = null,
        isLoginOtp = false,
        unverifiedEmail = null,
        accountNotFoundEmail = null;

  const AuthState.passwordUpdated()
      : status = AuthStatus.passwordUpdated,
        user = null,
        message = 'Password updated! Please log in with your new password.',
        otpEmail = null,
        isLoginOtp = false,
        unverifiedEmail = null,
        accountNotFoundEmail = null;

  const AuthState.emailOtpSent({
    required String email,
    this.message,
    this.isLoginOtp = false,
  })  : status = AuthStatus.emailOtpSent,
        user = null,
        otpEmail = email,
        unverifiedEmail = null,
        accountNotFoundEmail = null;

  const AuthState.emailOtpResent({
    required String email,
    this.message,
    this.isLoginOtp = false,
  })  : status = AuthStatus.emailOtpResent,
        user = null,
        otpEmail = email,
        unverifiedEmail = null,
        accountNotFoundEmail = null;

  const AuthState.locationSaved({this.user})
      : status = AuthStatus.locationSaved,
        message = null,
        otpEmail = null,
        isLoginOtp = false,
        unverifiedEmail = null,
        accountNotFoundEmail = null;

  const AuthState.profileSaved({this.user})
      : status = AuthStatus.profileSaved,
        message = 'Profile updated successfully.',
        otpEmail = null,
        isLoginOtp = false,
        unverifiedEmail = null,
        accountNotFoundEmail = null;

  bool get isLoading => status == AuthStatus.loading;
  bool get isAuthenticated => user != null;

  @override
  List<Object?> get props => [
        status,
        user,
        message,
        otpEmail,
        isLoginOtp,
        unverifiedEmail,
        accountNotFoundEmail,
      ];
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

export 'auth_event.dart';
export 'auth_state.dart';

/// Single source of truth for authentication powered by Supabase.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;
  late final StreamSubscription<AppUser?> _subscription;
  late final StreamSubscription<void> _recoverySubscription;

  static AuthState _initialState(AuthRepository repository) {
    final user = repository.currentUser;
    if (user == null) return const AuthState.initial();
    return AuthState.authenticated(user);
  }

  AuthBloc(this._repository) : super(_initialState(_repository)) {
    _subscription = _repository.authStateChanges().listen(
      (user) => add(AuthUserChanged(user)),
      onError: (Object error) {
        final message = error is AppFailure
            ? error.message
            : 'Authentication failed. Please try again.';
        add(AuthErrorOccurred(message));
      },
    );

    _recoverySubscription = _repository.passwordRecoveryEvents().listen(
      (_) => add(const AuthPasswordRecoveryTriggered()),
    );

    on<AuthUserChanged>((event, emit) {
      final user = event.user;
      if (user == null) {
        emit(const AuthState.unauthenticated());
      } else {
        emit(AuthState.authenticated(user));
      }
    });

    on<AuthErrorOccurred>((event, emit) {
      emit(AuthState.failure(event.message));
    });

    on<AuthSignInWithEmailRequested>((event, emit) async {
      emit(const AuthState.loading());
      try {
        final user = await _repository.signInWithEmail(
          email: event.email,
          password: event.password,
        );
        emit(AuthState.authenticated(user));
      } on AppFailure catch (failure) {
        emit(
          AuthState.failure(
            failure.message,
            unverifiedEmail: failure.code == 'email_not_confirmed'
                ? event.email.trim()
                : null,
          ),
        );
      } catch (_) {
        emit(
            const AuthState.failure('Something went wrong. Please try again.'));
      }
    });

    on<AuthSignUpRequested>((event, emit) async {
      emit(const AuthState.loading());
      try {
        await _repository.signUpWithEmail(
          name: event.name,
          email: event.email,
          password: event.password,
        );
        emit(
          AuthState.emailOtpSent(
            email: event.email.trim(),
            message: 'A 6-digit OTP code has been sent to ${event.email.trim()}.',
          ),
        );
      } on AppFailure catch (failure) {
        emit(AuthState.failure(failure.message));
      } catch (_) {
        emit(
            const AuthState.failure('Something went wrong. Please try again.'));
      }
    });

    on<AuthEmailOtpRequested>((event, emit) async {
      emit(const AuthState.loading());
      try {
        await _repository.resendEmailOtp(email: event.email);
        emit(
          AuthState.emailOtpResent(
            email: event.email.trim(),
            message: 'A new 6-digit OTP code has been sent to your email.',
          ),
        );
      } on AppFailure catch (failure) {
        emit(AuthState.failure(failure.message));
      } catch (_) {
        emit(const AuthState.failure('Could not resend the verification code.'));
      }
    });

    on<AuthLoginOtpRequested>((event, emit) async {
      emit(const AuthState.loading());
      try {
        await _repository.requestLoginOtp(email: event.email);
        emit(
          AuthState.emailOtpSent(
            email: event.email.trim(),
            isLoginOtp: true,
            message: 'A 6-digit login OTP has been sent to ${event.email.trim()}.',
          ),
        );
      } on AppFailure catch (failure) {
        emit(
          AuthState.failure(
            failure.message,
            accountNotFoundEmail: failure.code == 'account_not_found'
                ? event.email.trim()
                : null,
          ),
        );
      } catch (_) {
        emit(const AuthState.failure('Could not send login OTP. Please try again.'));
      }
    });

    on<AuthEmailOtpSubmitted>((event, emit) async {
      emit(const AuthState.loading());
      try {
        final user = await _repository.verifyEmailOtp(
          email: event.email,
          code: event.code,
          isLoginOtp: event.isLoginOtp,
        );
        emit(AuthState.authenticated(user));
      } on AppFailure catch (failure) {
        emit(AuthState.failure(failure.message));
      } catch (_) {
        emit(const AuthState.failure('Invalid verification code.'));
      }
    });

    on<AuthGoogleSignInRequested>((event, emit) async {
      emit(const AuthState.loading());
      try {
        final user = await _repository.signInWithGoogle();
        if (user != null) {
          emit(AuthState.authenticated(user));
        } else {
          emit(const AuthState.unauthenticated());
        }
      } on AppFailure catch (failure) {
        emit(AuthState.failure(failure.message));
      } catch (_) {
        emit(const AuthState.failure(
            'Google sign-in failed. Please try again.'));
      }
    });

    on<AuthSaveLocationRequested>((event, emit) async {
      final previousUser = state.user;
      emit(AuthState.loading(user: previousUser));
      try {
        await _repository.saveUserLocation(
          city: event.city,
          postalCode: event.postalCode,
          place: event.place,
          label: event.label,
          street: event.street,
          landmark: event.landmark,
        );
        emit(AuthState.locationSaved(user: previousUser));
      } on AppFailure catch (failure) {
        emit(AuthState.failure(failure.message, user: previousUser));
      } catch (_) {
        emit(AuthState.failure(
          'Failed to save your location. Please try again.',
          user: previousUser,
        ));
      }
    });

    on<AuthPasswordResetRequested>((event, emit) async {
      emit(const AuthState.loading());
      try {
        await _repository.sendPasswordResetEmail(event.email);
        emit(AuthState.passwordResetSent(otpEmail: event.email.trim()));
      } on AppFailure catch (failure) {
        emit(AuthState.failure(failure.message));
      } catch (_) {
        emit(
            const AuthState.failure('Something went wrong. Please try again.'));
      }
    });

    on<AuthPasswordRecoveryTriggered>((event, emit) {
      emit(const AuthState.passwordRecovery());
    });

    on<AuthPasswordUpdateSubmitted>((event, emit) async {
      emit(const AuthState.loading());
      try {
        final code = event.otpCode?.trim() ?? '';
        final email = event.email?.trim() ?? '';
        if (code.isNotEmpty) {
          await _repository.verifyRecoveryOtp(email: email, code: code);
        }
        await _repository.updatePassword(event.newPassword);
        await _repository.signOut();
        emit(const AuthState.passwordUpdated());
      } on AppFailure catch (failure) {
        emit(AuthState.failure(failure.message));
      } catch (_) {
        emit(
          const AuthState.failure(
            'Could not update password. Please tap the reset link or re-check your code.',
          ),
        );
      }
    });

    on<AuthProfileUpdateSubmitted>((event, emit) async {
      final previousUser = state.user;
      emit(AuthState.loading(user: previousUser));
      try {
        final updated = await _repository.updateProfile(
          name: event.name,
          phone: event.phone,
          photoUrl: event.photoUrl,
          clearPhoto: event.clearPhoto,
        );
        emit(AuthState.profileSaved(user: updated));
      } on AppFailure catch (failure) {
        emit(AuthState.failure(failure.message, user: previousUser));
      } catch (_) {
        emit(
          AuthState.failure(
            'Could not save your profile. Please try again.',
            user: previousUser,
          ),
        );
      }
    });

    on<AuthSignOutRequested>((event, emit) async {
      final previousUser = state.user;
      emit(AuthState.loading(user: previousUser));
      try {
        await _repository.signOut();
        emit(const AuthState.unauthenticated());
      } on AppFailure catch (failure) {
        emit(AuthState.failure(failure.message, user: previousUser));
      } catch (_) {
        emit(AuthState.failure(
          'Sign-out failed. Please try again.',
          user: previousUser,
        ));
      }
    });
  }

  @override
  Future<void> close() async {
    await _recoverySubscription.cancel();
    await _subscription.cancel();
    return super.close();
  }
}

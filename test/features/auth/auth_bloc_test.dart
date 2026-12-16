import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nectar/core/errors/app_failure.dart';
import 'package:nectar/features/auth/domain/entities/app_user.dart';
import 'package:nectar/features/auth/domain/repositories/auth_repository.dart';
import 'package:nectar/features/auth/presentation/bloc/auth_bloc.dart';

const _returningUser = AppUser(
  id: 'user-1',
  name: 'Test User',
  email: 'user@example.com',
  emailVerified: true,
);

const _newUser = AppUser(
  id: 'user-2',
  name: 'New User',
  email: 'new@example.com',
  isNewUser: true,
  emailVerified: true,
);

class FakeAuthRepository implements AuthRepository {
  final StreamController<AppUser?> controller =
      StreamController<AppUser?>.broadcast();

  bool failSaveLocation = false;
  bool blockUnverifiedLogin = false;
  bool failResendTooManyAttempts = false;
  String? signUpErrorCode;

  String? lastResentEmail;
  String? lastVerifiedEmail;
  String? lastVerifiedCode;

  @override
  AppUser? get currentUser => null;

  @override
  Stream<AppUser?> authStateChanges() => controller.stream;

  @override
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    if (signUpErrorCode == 'user_already_exists') {
      throw const AppFailure(
        'An account with this email already exists. Please log in instead.',
        code: 'user_already_exists',
      );
    }
  }

  @override
  Future<AppUser> verifyEmailOtp({
    required String email,
    required String code,
    bool isLoginOtp = false,
  }) async {
    lastVerifiedEmail = email;
    lastVerifiedCode = code;
    if (code == '000000') {
      throw const AppFailure(
        'Your OTP code has expired. Tap Resend OTP to get a new 6-digit code.',
        code: 'otp_expired',
      );
    }
    if (code != '123456') {
      throw const AppFailure(
        'Invalid 6-digit OTP code. Please check and try again.',
        code: 'invalid_otp',
      );
    }
    return isLoginOtp ? _returningUser : _newUser;
  }

  @override
  Future<void> resendEmailOtp({required String email}) async {
    if (failResendTooManyAttempts) {
      throw const AppFailure(
        'Too many attempts. Please wait a minute and try again.',
        code: 'too_many_attempts',
      );
    }
    lastResentEmail = email;
  }

  @override
  Future<void> requestLoginOtp({required String email}) async {
    if (email == 'missing@example.com') {
      throw const AppFailure(
        "You don't have an account with this email. Please sign up first.",
        code: 'account_not_found',
      );
    }
    lastResentEmail = email;
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (blockUnverifiedLogin) {
      throw const AppFailure(
        'Your email is not verified. Enter the 6-digit OTP sent to your email before logging in.',
        code: 'email_not_confirmed',
      );
    }
    return _returningUser;
  }

  @override
  Future<AppUser?> signInWithGoogle() async => _returningUser;

  @override
  Future<void> saveUserLocation({
    required String city,
    required String postalCode,
    String place = '',
    String label = 'Home',
    String street = '',
    String? landmark,
  }) async {
    if (failSaveLocation) {
      throw const AppFailure('Failed to save your location.');
    }
  }

  final StreamController<void> recoveryController =
      StreamController<void>.broadcast();
  bool updatedPassword = false;

  @override
  Stream<void> passwordRecoveryEvents() => recoveryController.stream;

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> verifyRecoveryOtp({
    required String email,
    required String code,
  }) async {}

  @override
  Future<void> updatePassword(String newPassword) async {
    updatedPassword = true;
  }

  @override
  Future<AppUser> updateProfile({
    required String name,
    String? phone,
    String? photoUrl,
    bool clearPhoto = false,
  }) async =>
      _returningUser.copyWith(
        name: name,
        phoneNumber: phone,
        photoUrl: photoUrl,
        clearPhotoUrl: clearPhoto,
      );

  @override
  Future<void> signOut() async {
    controller.add(null);
  }
}

void main() {
  group('AuthBloc Supabase Email OTP', () {
    late FakeAuthRepository repository;
    late AuthBloc bloc;

    setUp(() {
      repository = FakeAuthRepository();
      bloc = AuthBloc(repository);
      addTearDown(repository.controller.close);
      addTearDown(bloc.close);
    });

    test('sign-up sends 6-digit OTP without logging the user in', () async {
      final otpSent = bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.emailOtpSent,
      );
      bloc.add(
        const AuthSignUpRequested(
          name: 'New User',
          email: 'new@example.com',
          password: 'secret1',
        ),
      );
      final state = await otpSent;

      expect(state.otpEmail, 'new@example.com');
      expect(state.isAuthenticated, isFalse);
      expect(state.user, isNull);
    });

    test('duplicate sign-up emits failure with user-already-exists message',
        () async {
      repository.signUpErrorCode = 'user_already_exists';
      final failed = bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.failure,
      );
      bloc.add(
        const AuthSignUpRequested(
          name: 'New User',
          email: 'existing@example.com',
          password: 'secret1',
        ),
      );
      final state = await failed;

      expect(state.message, contains('already exists'));
      expect(state.user, isNull);
    });

    test('verifyOTP success authenticates and verifies the user', () async {
      final authenticated = bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.authenticated,
      );
      bloc.add(
        const AuthEmailOtpSubmitted(
          email: 'new@example.com',
          code: '123456',
        ),
      );
      final state = await authenticated;

      expect(repository.lastVerifiedEmail, 'new@example.com');
      expect(repository.lastVerifiedCode, '123456');
      expect(state.user, _newUser);
      expect(state.user!.emailVerified, isTrue);
    });

    test('wrong OTP emits failure and keeps user signed out', () async {
      final failed = bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.failure,
      );
      bloc.add(
        const AuthEmailOtpSubmitted(
          email: 'new@example.com',
          code: '999999',
        ),
      );
      final state = await failed;

      expect(state.message, contains('Invalid'));
      expect(state.user, isNull);
    });

    test('expired OTP emits expired failure and keeps user signed out',
        () async {
      final failed = bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.failure,
      );
      bloc.add(
        const AuthEmailOtpSubmitted(
          email: 'new@example.com',
          code: '000000',
        ),
      );
      final state = await failed;

      expect(state.message, contains('expired'));
      expect(state.user, isNull);
    });

    test('resend OTP emits emailOtpResent', () async {
      final resent = bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.emailOtpResent,
      );
      bloc.add(const AuthEmailOtpRequested('new@example.com'));
      final state = await resent;

      expect(repository.lastResentEmail, 'new@example.com');
      expect(state.otpEmail, 'new@example.com');
    });

    test('unverified user login emits failure with unverifiedEmail', () async {
      repository.blockUnverifiedLogin = true;
      final failed = bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.failure,
      );
      bloc.add(
        const AuthSignInWithEmailRequested(
          email: 'unverified@example.com',
          password: 'secret1',
        ),
      );
      final state = await failed;

      expect(state.user, isNull);
      expect(state.unverifiedEmail, 'unverified@example.com');
      expect(state.message, contains('not verified'));
    });

    test('google sign-in emits authenticated', () async {
      final authenticated = bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.authenticated,
      );
      bloc.add(const AuthGoogleSignInRequested());
      final state = await authenticated;

      expect(state.user, _returningUser);
    });
  });

  group('AuthBloc save location', () {
    late FakeAuthRepository repository;
    late AuthBloc bloc;

    setUp(() async {
      repository = FakeAuthRepository();
      bloc = AuthBloc(repository);
      addTearDown(repository.controller.close);
      addTearDown(bloc.close);

      final signedIn = bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.authenticated,
      );
      repository.controller.add(_returningUser);
      await signedIn;
    });

    test('success emits locationSaved and keeps the user', () async {
      final saved = bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.locationSaved,
      );
      bloc.add(
        const AuthSaveLocationRequested(
          city: 'Kochi',
          postalCode: '682001',
          place: 'Fort Kochi',
        ),
      );
      final state = await saved;

      expect(state.user, _returningUser);
    });

    test('failure emits failure but keeps the user signed in', () async {
      repository.failSaveLocation = true;
      final failed = bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.failure,
      );
      bloc.add(
        const AuthSaveLocationRequested(
          city: 'Kochi',
          postalCode: '682001',
          place: 'Fort Kochi',
        ),
      );
      final state = await failed;

      expect(state.message, contains('Failed to save'));
      expect(state.user, _returningUser);
    });
  });

  test('auth stream error becomes a failure state', () async {
    final repository = FakeAuthRepository();
    final bloc = AuthBloc(repository);
    addTearDown(repository.controller.close);
    addTearDown(bloc.close);

    final failed = bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.failure,
    );
    repository.controller.addError(
      const AppFailure('Google sign-in was cancelled.'),
    );
    final state = await failed;

    expect(state.message, 'Google sign-in was cancelled.');
    await repository.recoveryController.close();
  });

  test('password recovery deep link and update emits passwordUpdated', () async {
    final repository = FakeAuthRepository();
    final bloc = AuthBloc(repository);
    addTearDown(repository.controller.close);
    addTearDown(repository.recoveryController.close);
    addTearDown(bloc.close);

    final recoveryFuture = bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.passwordRecovery,
    );
    repository.recoveryController.add(null);
    await recoveryFuture;

    final updatedFuture = bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.passwordUpdated,
    );
    bloc.add(const AuthPasswordUpdateSubmitted(newPassword: 'newSecret1'));
    await updatedFuture;

    expect(repository.updatedPassword, isTrue);
  });

  test('profile update emits profileSaved with new name and photo', () async {
    final repository = FakeAuthRepository();
    final bloc = AuthBloc(repository);
    addTearDown(repository.controller.close);
    addTearDown(repository.recoveryController.close);
    addTearDown(bloc.close);

    final savedFuture = bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.profileSaved,
    );
    bloc.add(
      const AuthProfileUpdateSubmitted(
        name: 'Updated Name',
        phone: '+91 9876543210',
        photoUrl: '/tmp/avatar.jpg',
      ),
    );
    final savedState = await savedFuture;

    expect(savedState.user?.name, 'Updated Name');
    expect(savedState.user?.phoneNumber, '+91 9876543210');
    expect(savedState.user?.photoUrl, '/tmp/avatar.jpg');
  });

  test('login OTP rejects users who do not have an account', () async {
    final repository = FakeAuthRepository();
    final bloc = AuthBloc(repository);
    addTearDown(repository.controller.close);
    addTearDown(repository.recoveryController.close);
    addTearDown(bloc.close);

    final failedFuture = bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.failure,
    );
    bloc.add(const AuthLoginOtpRequested('missing@example.com'));
    final failedState = await failedFuture;

    expect(failedState.accountNotFoundEmail, 'missing@example.com');
    expect(failedState.message, contains("don't have an account"));
    expect(failedState.user, isNull);
  });

  test('login OTP sends code for existing account and signs in without isNewUser', () async {
    final repository = FakeAuthRepository();
    final bloc = AuthBloc(repository);
    addTearDown(repository.controller.close);
    addTearDown(repository.recoveryController.close);
    addTearDown(bloc.close);

    final sentFuture = bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.emailOtpSent,
    );
    bloc.add(const AuthLoginOtpRequested('existing@example.com'));
    final sentState = await sentFuture;

    expect(sentState.isLoginOtp, isTrue);
    expect(sentState.otpEmail, 'existing@example.com');

    final authFuture = bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.authenticated,
    );
    bloc.add(
      const AuthEmailOtpSubmitted(
        email: 'existing@example.com',
        code: '123456',
        isLoginOtp: true,
      ),
    );
    final authState = await authFuture;
    expect(authState.user?.isNewUser, isFalse);
  });
}

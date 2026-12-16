import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../../core/constants/supabase_tables.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/storage/local_user_store.dart';
import '../../domain/entities/app_user.dart';

/// Pure Supabase backend datasource for Auth (Email/Password + 6-digit OTP
/// and Google OAuth) and user delivery profiles (`user_profiles` table).
class AuthRemoteDataSource {
  final sb.SupabaseClient _supabase;
  bool _pendingRecovery = false;

  AuthRemoteDataSource({required sb.SupabaseClient supabase})
      : _supabase = supabase {
    _supabase.auth.onAuthStateChange.listen((authState) {
      if (authState.event == sb.AuthChangeEvent.passwordRecovery) {
        _pendingRecovery = true;
      }
    });
  }

  /// Current verified user, if signed in. Unconfirmed email users are
  /// never treated as authenticated.
  AppUser? get currentUser {
    final user = _supabase.auth.currentUser;
    if (user == null || !_isVerifiedUser(user)) return null;
    return _fromSupabaseUser(user);
  }

  /// Streams verified auth changes and translates Supabase OAuth deep-link
  /// stream errors into [AppFailure].
  Stream<AppUser?> authStateChanges() {
    late StreamController<AppUser?> controller;
    StreamSubscription<sb.AuthState>? sub;

    controller = StreamController<AppUser?>(
      onListen: () {
        sub = _supabase.auth.onAuthStateChange.listen(
          (authState) {
            if (authState.event == sb.AuthChangeEvent.passwordRecovery) {
              return;
            }
            final user = authState.session?.user ?? _supabase.auth.currentUser;
            if (user == null || !_isVerifiedUser(user)) {
              controller.add(null);
            } else {
              controller.add(_fromSupabaseUser(user));
            }
          },
          onError: (Object error) {
            if (error is sb.AuthException) {
              controller.addError(_failureForSupabaseAuth(error));
            } else {
              controller.addError(
                const AppFailure('Google sign-in failed. Please try again.'),
              );
            }
          },
        );
      },
      onCancel: () => sub?.cancel(),
    );

    return controller.stream;
  }

  /// Registers a new account via Supabase `signUp()` and sends a
  /// 6-digit OTP email (`{{ .Token }}`). Does not sign the user in.
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    try {
      final response = await _supabase.auth.signUp(
        email: trimmedEmail,
        password: password,
        data: {
          if (trimmedName.isNotEmpty) 'full_name': trimmedName,
          if (trimmedName.isNotEmpty) 'name': trimmedName,
        },
      );

      final identities = response.user?.identities;
      if (response.user != null && (identities == null || identities.isEmpty)) {
        throw const AppFailure(
          'An account with this email already exists. Please log in instead.',
          code: 'user_already_exists',
        );
      }

      if (response.session != null &&
          response.user?.emailConfirmedAt == null) {
        await _supabase.auth.signOut();
      }
    } on AppFailure {
      rethrow;
    } on sb.AuthException catch (e) {
      throw _failureForSupabaseAuth(e);
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    } on TimeoutException {
      throw const AppFailure(
        'Network timeout. Please check your connection and try again.',
        code: 'network_error',
      );
    } catch (_) {
      throw const AppFailure('Unable to create account. Please try again.');
    }
  }

  /// Verifies the 6-digit email OTP using `verifyOTP(type: OtpType.email)`.
  Future<AppUser> verifyEmailOtp({
    required String email,
    required String code,
    bool isLoginOtp = false,
  }) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        type: sb.OtpType.email,
        email: email.trim(),
        token: code.trim(),
      );
      final user = response.user;
      if (user == null || response.session == null) {
        throw const AppFailure(
          'Invalid 6-digit OTP code. Please check and try again.',
          code: 'invalid_otp',
        );
      }
      return _fromSupabaseUser(user, isNewUser: !isLoginOtp);
    } on AppFailure {
      rethrow;
    } on sb.AuthException catch (e) {
      throw _failureForSupabaseAuth(e, isOtpVerifyContext: true);
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    } on TimeoutException {
      throw const AppFailure(
        'Network timeout. Please check your connection and try again.',
        code: 'network_error',
      );
    } catch (_) {
      throw const AppFailure(
        'Invalid or expired OTP code. Please check and try again.',
      );
    }
  }

  /// Resends the 6-digit signup confirmation OTP using `resend()`.
  Future<void> resendEmailOtp({required String email}) async {
    try {
      await _supabase.auth.resend(
        type: sb.OtpType.signup,
        email: email.trim(),
      );
    } on sb.AuthException catch (e) {
      throw _failureForSupabaseAuth(e, isOtpVerifyContext: true);
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    } on TimeoutException {
      throw const AppFailure(
        'Network timeout. Please check your connection and try again.',
        code: 'network_error',
      );
    } catch (_) {
      throw const AppFailure('Could not resend OTP. Please try again later.');
    }
  }

  /// Sends a 6-digit login OTP to an existing user (`shouldCreateUser: false`).
  /// Ensures users who don't have an account cannot log in or get auto-created.
  Future<void> requestLoginOtp({required String email}) async {
    final trimmed = email.trim();
    try {
      await _supabase.auth.signInWithOtp(
        email: trimmed,
        shouldCreateUser: false,
      );
    } on sb.AuthException catch (e) {
      final code = (e.code ?? '').toLowerCase();
      final msg = e.message.toLowerCase();
      if (code == 'otp_disabled' ||
          msg.contains('signups not allowed') ||
          msg.contains('user not found') ||
          msg.contains('not found')) {
        throw const AppFailure(
          "You don't have an account with this email. Please sign up first.",
          code: 'account_not_found',
        );
      }
      // If the user registered earlier via signUp but never verified their email,
      // resend the verification OTP cleanly instead of failing.
      if (code == 'email_not_confirmed' || msg.contains('not confirmed')) {
        await resendEmailOtp(email: trimmed);
        return;
      }
      throw _failureForSupabaseAuth(e);
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    } on TimeoutException {
      throw const AppFailure(
        'Network timeout. Please check your connection and try again.',
        code: 'network_error',
      );
    } catch (_) {
      throw const AppFailure('Could not send login OTP. Please try again.');
    }
  }

  /// Normal Email + Password login via `signInWithPassword()`.
  /// Rejects unverified users cleanly.
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null || !_isVerifiedUser(user)) {
        await _supabase.auth.signOut();
        throw const AppFailure(
          'Your email is not verified. Enter the 6-digit OTP sent to your email before logging in.',
          code: 'email_not_confirmed',
        );
      }
      return _fromSupabaseUser(user);
    } on AppFailure {
      rethrow;
    } on sb.AuthException catch (e) {
      throw _failureForSupabaseAuth(e);
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    } on TimeoutException {
      throw const AppFailure(
        'Network timeout. Please check your connection and try again.',
        code: 'network_error',
      );
    } catch (_) {
      throw const AppFailure('Login failed. Please try again.');
    }
  }

  /// Starts Google OAuth natively through Supabase Auth (`nectar://google-auth`).
  /// Completion arrives on `authStateChanges()` (`onAuthStateChange`).
  Future<AppUser?> signInWithGoogle() async {
    try {
      final launched = await _supabase.auth.signInWithOAuth(
        sb.OAuthProvider.google,
        redirectTo: 'nectar://google-auth',
        authScreenLaunchMode: sb.LaunchMode.externalApplication,
        queryParams: const {'prompt': 'select_account'},
      );
      if (!launched) {
        throw const AppFailure(
          'Could not open browser for Google sign-in. Please try again.',
        );
      }
      return null;
    } on AppFailure {
      rethrow;
    } on sb.AuthException catch (e) {
      throw _failureForSupabaseAuth(e);
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    } catch (_) {
      throw const AppFailure('Google sign-in failed. Please try again.');
    }
  }

  Future<void> saveUserLocation({
    required String city,
    required String postalCode,
    String place = '',
    String label = 'Home',
    String street = '',
    String? landmark,
  }) async {
    final activeUser = currentUser;
    if (activeUser == null) {
      throw const AppFailure('You must be signed in to save your location.');
    }
    try {
      final trimmedStreet = street.trim();
      final trimmedCity = city.trim();
      final trimmedPostal = postalCode.trim();
      final trimmedPlace = place.trim();
      final trimmedLandmark = landmark?.trim() ?? '';
      final baseRow = <String, dynamic>{
        'id': activeUser.id,
        if (activeUser.name != null) 'display_name': activeUser.name,
        if (activeUser.email != null) 'email': activeUser.email,
        if (activeUser.photoUrl != null) 'photo_url': activeUser.photoUrl,
        'address': {
          'label': label,
          if (trimmedStreet.isNotEmpty) 'street': trimmedStreet,
          if (trimmedCity.isNotEmpty) 'city': trimmedCity,
          if (trimmedPostal.isNotEmpty) 'postalCode': trimmedPostal,
          if (trimmedPlace.isNotEmpty) 'place': trimmedPlace,
          if (trimmedLandmark.isNotEmpty) 'landmark': trimmedLandmark,
        },
        'updated_at': DateTime.now().toIso8601String(),
      };
      try {
        await _supabase.from(SupabaseTables.userProfiles).upsert({
          ...baseRow,
          'city': trimmedCity,
          'postal_code': trimmedPostal,
          if (trimmedPlace.isNotEmpty) 'place': trimmedPlace,
        });
      } on sb.PostgrestException catch (e) {
        final msg = e.message.toLowerCase();
        if (e.code == '42703' ||
            e.code == 'PGRST204' ||
            msg.contains('column') ||
            msg.contains('schema cache')) {
          await _supabase.from(SupabaseTables.userProfiles).upsert(baseRow);
        } else {
          rethrow;
        }
      }
    } on sb.PostgrestException {
      throw const AppFailure('Failed to save your location. Please try again.');
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    } catch (_) {
      throw const AppFailure('Failed to save your location. Please try again.');
    }
  }

  Stream<void> passwordRecoveryEvents() {
    late StreamController<void> controller;
    StreamSubscription<sb.AuthState>? sub;

    controller = StreamController<void>(
      onListen: () {
        if (_pendingRecovery) {
          _pendingRecovery = false;
          controller.add(null);
        }
        sub = _supabase.auth.onAuthStateChange
            .where((state) => state.event == sb.AuthChangeEvent.passwordRecovery)
            .listen((_) {
          _pendingRecovery = false;
          controller.add(null);
        });
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: 'nectar://reset-password',
      );
    } on sb.AuthException catch (e) {
      throw _failureForSupabaseAuth(e);
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    } catch (_) {
      throw const AppFailure('Could not send password reset email.');
    }
  }

  Future<void> verifyRecoveryOtp({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        type: sb.OtpType.recovery,
        email: email.trim(),
        token: code.trim(),
      );
      if (response.session == null && response.user == null) {
        throw const AppFailure(
          'Invalid or expired recovery code. Please request a new reset email.',
          code: 'invalid_otp',
        );
      }
    } on AppFailure {
      rethrow;
    } on sb.AuthException catch (e) {
      throw _failureForSupabaseAuth(e, isOtpVerifyContext: true);
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    } catch (_) {
      throw const AppFailure('Could not verify recovery code.');
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await _supabase.auth.updateUser(
        sb.UserAttributes(password: newPassword),
      );
    } on sb.AuthException catch (e) {
      throw _failureForSupabaseAuth(e);
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    } catch (_) {
      throw const AppFailure('Could not update password. Please try again.');
    }
  }

  Future<AppUser> updateProfile({
    required String name,
    String? phone,
    String? photoUrl,
    bool clearPhoto = false,
  }) async {
    final active = _supabase.auth.currentUser;
    if (active == null) {
      throw const AppFailure('You must be signed in to update your profile.');
    }
    final trimmedName = name.trim();
    final trimmedPhone = phone?.trim();

    await LocalUserStore.instance?.saveProfile(
      active.id,
      name: trimmedName,
      phone: trimmedPhone,
      photoPath: photoUrl,
      clearPhoto: clearPhoto,
    );

    try {
      final response = await _supabase.auth.updateUser(
        sb.UserAttributes(
          data: {
            'full_name': trimmedName,
            if (trimmedPhone != null) 'phone': trimmedPhone,
            if (clearPhoto)
              'avatar_url': null
            else if (photoUrl != null && photoUrl.startsWith('http'))
              'avatar_url': photoUrl,
          },
        ),
      );
      final updatedUser = response.user ?? active;
      await _supabase.from(SupabaseTables.userProfiles).upsert({
        'id': updatedUser.id,
        'display_name': trimmedName,
        if (updatedUser.email != null) 'email': updatedUser.email,
        if (!clearPhoto &&
            (photoUrl ?? updatedUser.userMetadata?['avatar_url']) != null)
          'photo_url':
              photoUrl ?? updatedUser.userMetadata?['avatar_url']?.toString(),
        'updated_at': DateTime.now().toIso8601String(),
      });
      return _fromSupabaseUser(updatedUser).copyWith(
        name: trimmedName,
        phoneNumber: trimmedPhone,
        photoUrl: clearPhoto ? null : photoUrl,
        clearPhotoUrl: clearPhoto,
      );
    } on sb.AuthException catch (e) {
      throw _failureForSupabaseAuth(e);
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    } catch (_) {
      throw const AppFailure('Could not update your profile right now.');
    }
  }

  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } on sb.AuthException catch (e) {
      throw _failureForSupabaseAuth(e);
    } catch (_) {
      throw const AppFailure('Something went wrong. Please try again.');
    }
  }

  bool _isVerifiedUser(sb.User user) {
    final provider = user.appMetadata['provider']?.toString();
    return user.emailConfirmedAt != null ||
        (provider != null && provider != 'email');
  }

  AppUser _fromSupabaseUser(sb.User user, {bool isNewUser = false}) {
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    final local = LocalUserStore.instance?.loadProfile(user.id);
    final metaName = (metadata['full_name'] ?? metadata['name']) as String?;
    final resolvedName = (local?.name != null && local!.name!.isNotEmpty)
        ? local.name
        : ((metaName != null && metaName.trim().isNotEmpty)
            ? metaName.trim()
            : null);
    final metaAvatar = (metadata['avatar_url'] ?? metadata['picture']) as String?;
    final resolvedAvatar =
        (local?.photoPath != null && local!.photoPath!.isNotEmpty)
            ? local.photoPath
            : metaAvatar;
    final metaPhone = (metadata['phone'] as String?) ?? user.phone;
    final resolvedPhone =
        (local?.phone != null && local!.phone!.isNotEmpty)
            ? local.phone
            : metaPhone;

    return AppUser(
      id: user.id,
      name: resolvedName,
      email: user.email,
      photoUrl: resolvedAvatar,
      phoneNumber: resolvedPhone,
      isNewUser: isNewUser,
      emailVerified: _isVerifiedUser(user),
    );
  }

  AppFailure _failureForSupabaseAuth(
    sb.AuthException e, {
    bool isOtpVerifyContext = false,
  }) {
    final code = (e.code ?? '').toLowerCase();
    final msg = e.message.toLowerCase();
    final status = e.statusCode ?? '';

    if (code == 'email_address_not_authorized' ||
        msg.contains('not authorized')) {
      return const AppFailure(
        'Email delivery requires Custom SMTP in Supabase Authentication -> SMTP Settings.',
        code: 'email_not_authorized',
      );
    }

    if (code == 'over_email_send_rate_limit' ||
        msg.contains('email rate limit')) {
      return const AppFailure(
        'Supabase email limit reached. Wait or enable Custom SMTP in Supabase SMTP Settings.',
        code: 'over_email_send_rate_limit',
      );
    }

    if (code == 'over_request_rate_limit' ||
        status == '429' ||
        msg.contains('rate limit') ||
        msg.contains('too many') ||
        msg.contains('security purposes')) {
      return const AppFailure(
        'Too many attempts. Please wait a minute and try again.',
        code: 'too_many_attempts',
      );
    }

    if (code == 'otp_expired' || msg.contains('expired')) {
      return const AppFailure(
        'Your OTP code has expired. Tap Resend OTP to get a new 6-digit code.',
        code: 'otp_expired',
      );
    }

    if (isOtpVerifyContext &&
        (code == 'otp_disabled' ||
            msg.contains('invalid') ||
            msg.contains('token'))) {
      return const AppFailure(
        'Invalid 6-digit OTP code. Please check and try again.',
        code: 'invalid_otp',
      );
    }

    if (code == 'user_already_exists' ||
        code == 'email_exists' ||
        msg.contains('already registered') ||
        msg.contains('already exists')) {
      return const AppFailure(
        'An account with this email already exists. Please log in instead.',
        code: 'user_already_exists',
      );
    }

    if (code == 'email_not_confirmed' || msg.contains('not confirmed')) {
      return const AppFailure(
        'Your email is not verified. Enter the 6-digit OTP sent to your email before logging in.',
        code: 'email_not_confirmed',
      );
    }

    if (code == 'invalid_credentials' ||
        msg.contains('invalid login credentials')) {
      return const AppFailure(
        'Invalid email or password.',
        code: 'invalid_credentials',
      );
    }

    if (code == 'weak_password' || msg.contains('password')) {
      return AppFailure(e.message, code: 'weak_password');
    }

    if (msg.contains('access_denied') || msg.contains('cancel')) {
      return const AppFailure('Google sign-in was cancelled.');
    }

    if (msg.contains('socket') ||
        msg.contains('failed host') ||
        msg.contains('network')) {
      return const AppFailure(
        'Network error. Please check your internet connection and try again.',
        code: 'network_error',
      );
    }

    return AppFailure(
      e.message.isNotEmpty
          ? e.message
          : 'Authentication failed. Please try again.',
      code: e.code,
    );
  }
}

import '../entities/app_user.dart';

/// Authentication and user profile operations powered by Supabase.
abstract interface class AuthRepository {
  /// Synchronously returns the currently verified signed-in user, if any.
  AppUser? get currentUser;

  /// Emits the current verified user, or null when signed out.
  Stream<AppUser?> authStateChanges();

  /// Registers a new account via Supabase `signUp()` and emails a
  /// 6-digit OTP code (the user remains signed out until verified).
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  /// Verifies the 6-digit email OTP via Supabase `verifyOTP(type: OtpType.email)`.
  Future<AppUser> verifyEmailOtp({
    required String email,
    required String code,
    bool isLoginOtp = false,
  });

  /// Resends the 6-digit signup OTP via Supabase `resend()`.
  Future<void> resendEmailOtp({required String email});

  /// Sends a 6-digit login OTP ONLY if an account already exists
  /// (`shouldCreateUser: false`). Fails cleanly when no account exists.
  Future<void> requestLoginOtp({required String email});

  /// Signs in with email + password via Supabase `signInWithPassword()`.
  /// Rejects unverified accounts.
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  /// Starts Google sign-in via Supabase `signInWithOAuth`; returns the
  /// signed-in user or `null` while awaiting the OAuth deep link.
  Future<AppUser?> signInWithGoogle();

  /// Saves delivery address, city, postal code, and place into Supabase `user_profiles`.
  Future<void> saveUserLocation({
    required String city,
    required String postalCode,
    String place = '',
    String label = 'Home',
    String street = '',
    String? landmark,
  });

  /// Emits whenever a Supabase password-recovery deep link is opened.
  Stream<void> passwordRecoveryEvents();

  Future<void> sendPasswordResetEmail(String email);

  /// Verifies a 6-digit password-recovery OTP code from email.
  Future<void> verifyRecoveryOtp({
    required String email,
    required String code,
  });

  /// Updates the active user's password after recovery session/OTP verification.
  Future<void> updatePassword(String newPassword);

  /// Updates the signed-in user's display name, phone number, and avatar URL/path.
  Future<AppUser> updateProfile({
    required String name,
    String? phone,
    String? photoUrl,
    bool clearPhoto = false,
  });

  Future<void> signOut();
}

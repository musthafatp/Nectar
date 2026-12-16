import 'package:equatable/equatable.dart';

/// The signed-in, verified user as the app sees it.
class AppUser extends Equatable {
  final String id;
  final String? name;
  final String? email;
  final String? photoUrl;
  final String? phoneNumber;

  /// True only for a newly verified account on first sign-up so the UI
  /// can offer the optional Address Details step before Home.
  final bool isNewUser;

  /// Whether the user's email has been verified via 6-digit OTP (or
  /// trusted Google OAuth). Unverified users cannot sign in.
  final bool emailVerified;

  const AppUser({
    required this.id,
    this.name,
    this.email,
    this.photoUrl,
    this.phoneNumber,
    this.isNewUser = false,
    this.emailVerified = true,
  });

  AppUser copyWith({
    String? name,
    String? email,
    String? photoUrl,
    bool clearPhotoUrl = false,
    String? phoneNumber,
    bool? isNewUser,
    bool? emailVerified,
  }) =>
      AppUser(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
        phoneNumber: phoneNumber ?? this.phoneNumber,
        isNewUser: isNewUser ?? this.isNewUser,
        emailVerified: emailVerified ?? this.emailVerified,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        photoUrl,
        phoneNumber,
        isNewUser,
        emailVerified,
      ];
}

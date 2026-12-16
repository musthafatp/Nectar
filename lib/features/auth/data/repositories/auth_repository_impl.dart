import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _dataSource;

  const AuthRepositoryImpl(this._dataSource);

  @override
  AppUser? get currentUser => _dataSource.currentUser;

  @override
  Stream<AppUser?> authStateChanges() => _dataSource.authStateChanges();

  @override
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) =>
      _dataSource.signUpWithEmail(
        name: name,
        email: email,
        password: password,
      );

  @override
  Future<AppUser> verifyEmailOtp({
    required String email,
    required String code,
    bool isLoginOtp = false,
  }) =>
      _dataSource.verifyEmailOtp(
        email: email,
        code: code,
        isLoginOtp: isLoginOtp,
      );

  @override
  Future<void> resendEmailOtp({required String email}) =>
      _dataSource.resendEmailOtp(email: email);

  @override
  Future<void> requestLoginOtp({required String email}) =>
      _dataSource.requestLoginOtp(email: email);

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) =>
      _dataSource.signInWithEmail(email: email, password: password);

  @override
  Future<AppUser?> signInWithGoogle() => _dataSource.signInWithGoogle();

  @override
  Future<void> saveUserLocation({
    required String city,
    required String postalCode,
    String place = '',
    String label = 'Home',
    String street = '',
    String? landmark,
  }) =>
      _dataSource.saveUserLocation(
        city: city,
        postalCode: postalCode,
        place: place,
        label: label,
        street: street,
        landmark: landmark,
      );

  @override
  Stream<void> passwordRecoveryEvents() => _dataSource.passwordRecoveryEvents();

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _dataSource.sendPasswordResetEmail(email);

  @override
  Future<void> verifyRecoveryOtp({
    required String email,
    required String code,
  }) =>
      _dataSource.verifyRecoveryOtp(email: email, code: code);

  @override
  Future<void> updatePassword(String newPassword) =>
      _dataSource.updatePassword(newPassword);

  @override
  Future<AppUser> updateProfile({
    required String name,
    String? phone,
    String? photoUrl,
    bool clearPhoto = false,
  }) =>
      _dataSource.updateProfile(
        name: name,
        phone: phone,
        photoUrl: photoUrl,
        clearPhoto: clearPhoto,
      );

  @override
  Future<void> signOut() => _dataSource.signOut();
}

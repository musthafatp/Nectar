/// Reusable form validators (previously there was no validation at all).
abstract final class Validators {
  static String? required(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? email(String? value) {
    final error = required(value, label: 'Email');
    if (error != null) return error;
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!pattern.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    final error = required(value, label: 'Password');
    if (error != null) return error;
    if (value!.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final error = required(value, label: 'Confirm password');
    if (error != null) return error;
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }
}

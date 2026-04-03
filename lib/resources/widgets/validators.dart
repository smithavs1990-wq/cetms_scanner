
class FormValidators {
  static const int maxLength = 255;

  static String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    if (value.trim().length < 3) {
      return 'Username must be at least 3 characters';
    }
    if (value.trim().length > maxLength) {
      return 'Username must not exceed $maxLength characters';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your password';
    }
    if (value.trim().length < 3) {
      return 'Password must be at least 3 characters';
    }
    if (value.trim().length > maxLength) {
      return 'Password must not exceed $maxLength characters';
    }
    return null;
  }
}

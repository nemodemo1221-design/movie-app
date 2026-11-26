class AppValidators {
  AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp _passwordUpperRegex = RegExp(r'[A-Z]');
  static final RegExp _passwordLowerRegex = RegExp(r'[a-z]');
  static final RegExp _passwordDigitRegex = RegExp(r'[0-9]');
  static final RegExp _passwordSpecialRegex = RegExp(r'[!@#\$&*~%^()_\-+=.,?]');
  static final RegExp _phoneRegex = RegExp(r'^(\+?\d{10,15})$');

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your name';
    }
    if (trimmed.length < 3) {
      return 'Name must be at least 3 characters';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter your password';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!_passwordUpperRegex.hasMatch(password)) {
      return 'Password must include an uppercase letter';
    }
    if (!_passwordLowerRegex.hasMatch(password)) {
      return 'Password must include a lowercase letter';
    }
    if (!_passwordDigitRegex.hasMatch(password)) {
      return 'Password must include a number';
    }
    if (!_passwordSpecialRegex.hasMatch(password)) {
      return 'Password must include a special character';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final confirm = value ?? '';
    if (confirm.isEmpty) {
      return 'Please confirm your password';
    }
    if (confirm != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final cleaned = (value ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.isEmpty) {
      return 'Please enter your phone number';
    }
    if (!_phoneRegex.hasMatch(cleaned)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }
}

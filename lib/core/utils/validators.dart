abstract final class Validators {
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _uppercasePattern = RegExp(r'[A-Z]');
  static final RegExp _lowercasePattern = RegExp(r'[a-z]');
  static final RegExp _numberPattern = RegExp(r'\d');
  static final RegExp _specialPattern = RegExp(
    r'[!@#$%^&*(),.?":{}|<>_\-+=/\\[\]`~;]',
  );

  static String? requiredEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Email is required.';
    }
    if (!_emailPattern.hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? requiredLoginPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Password is required.';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    return null;
  }

  static String? requiredFullName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return 'Full name is required.';
    }
    if (name.length < 3) {
      return 'Name must be at least 3 characters.';
    }
    return null;
  }

  static String? strongPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Password is required.';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    if (!_uppercasePattern.hasMatch(password)) {
      return 'Password must contain an uppercase letter.';
    }
    if (!_lowercasePattern.hasMatch(password)) {
      return 'Password must contain a lowercase letter.';
    }
    if (!_numberPattern.hasMatch(password)) {
      return 'Password must contain a number.';
    }
    if (!_specialPattern.hasMatch(password)) {
      return 'Password must contain a special character.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final confirmation = value ?? '';
    if (confirmation.isEmpty) {
      return 'Confirm your password.';
    }
    if (confirmation != password) {
      return 'Passwords must match.';
    }
    return null;
  }
}

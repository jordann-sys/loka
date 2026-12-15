/// Input validation helpers shared across auth and profile forms.
abstract final class LokaValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _usernameRegex = RegExp(r'^[a-z0-9_]{3,20}$');

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Password is required.';
    }
    if (raw.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(raw);
    final hasDigit = RegExp(r'[0-9]').hasMatch(raw);
    if (!hasLetter || !hasDigit) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    if ((value ?? '').isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != originalPassword) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? displayName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Display name is required.';
    }
    if (trimmed.length < 2 || trimmed.length > 40) {
      return 'Display name must be between 2 and 40 characters.';
    }
    return null;
  }

  static String? username(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    if (normalized.isEmpty) {
      return 'Username is required.';
    }
    if (!_usernameRegex.hasMatch(normalized)) {
      return 'Use 3-20 lowercase letters, numbers, or underscores.';
    }
    return null;
  }

  static String? lokaIdSearch(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a username or LOKA ID.';
    }
    if (trimmed.length < 3) {
      return 'Enter at least 3 characters.';
    }
    return null;
  }
}

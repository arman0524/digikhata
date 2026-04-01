class InputValidators {
  InputValidators._();

  static String? validateTenDigitPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 10) {
      return 'Phone number must be exactly 10 digits';
    }

    return null;
  }

  static String? validateGmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Gmail is required';
    }

    final email = value.trim();
    final gmailPattern = RegExp(r'^[A-Za-z0-9._%+-]+@gmail\.com$');
    if (!gmailPattern.hasMatch(email)) {
      return 'Enter a valid Gmail address (example@gmail.com)';
    }

    return null;
  }

  static String? validateStrongPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must include at least one lowercase letter';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must include at least one uppercase letter';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must include at least one number';
    }

    if (!RegExp(r"""[!@#\$%^&*(),.?":{}|<>_\-+=/\\\[\];'`~]""").hasMatch(value)) {
      return 'Password must include at least one special character';
    }

    return null;
  }
}
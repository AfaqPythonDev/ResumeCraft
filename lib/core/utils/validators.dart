class Validators {
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return "Oops! That email doesn't look right";
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters long';
    }
    return null;
  }

  static double getPasswordStrength(String password) {
    if (password.isEmpty) return 0.0;
    double strength = 0.0;
    if (password.length >= 6) strength += 0.3;
    if (password.length >= 8) strength += 0.2;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength += 0.25;
    if (RegExp(r'[0-9]').hasMatch(password)) strength += 0.15;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) strength += 0.1;
    return strength.clamp(0.0, 1.0);
  }

  static String? validateDateRange({
    required String? startDateIso,
    required String? endDateIso,
    required bool isCurrent,
  }) {
    if (startDateIso == null || startDateIso.isEmpty) {
      return 'Start date is required';
    }
    if (!isCurrent) {
      if (endDateIso == null || endDateIso.isEmpty) {
        return 'End date is required unless currently working/studying here';
      }
      try {
        final start = DateTime.parse('$startDateIso-01');
        final end = DateTime.parse('$endDateIso-01');
        if (end.isBefore(start)) {
          return 'End date cannot be earlier than start date';
        }
      } catch (_) {}
    }
    return null;
  }
}

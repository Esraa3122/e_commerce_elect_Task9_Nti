class MyValidators {
  static String? displayNameValidator(String? value) =>
      (value?.trim().length ?? 0) < 3 ? 'Enter your full name' : null;
  static String? emailValidator(String? value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
          ? null
          : 'Enter a valid email address';
  static String? phoneValidator(String? value) =>
      RegExp(r'^01[0125][0-9]{8}$').hasMatch(value?.trim() ?? '')
          ? null
          : 'Enter an 11-digit Egyptian mobile number';
  static String? passwordValidator(String? value) =>
      (value?.length ?? 0) >= 8 ? null : 'Use at least 8 characters';
  static String? nationalIdValidator(String? value) =>
      RegExp(r'^[0-9]{14}$').hasMatch(value?.trim() ?? '')
          ? null
          : 'Enter the 14 digits on your ID';
}

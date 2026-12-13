final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? validateRequired(String? value) {
  return value == null || value.trim().isEmpty ? 'This field is required' : null;
}

String? validateEmail(String? value) {
  final requiredError = validateRequired(value);
  if (requiredError != null) return requiredError;
  return _emailPattern.hasMatch(value!.trim()) ? null : 'Enter a valid email';
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'This field is required';
  return value.length < 8 ? 'Password must be at least 8 characters' : null;
}

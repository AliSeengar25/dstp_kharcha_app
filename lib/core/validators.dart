String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter your name';
  }
  return null;
}

String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter your email';
  }
  final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!emailPattern.hasMatch(value.trim())) {
    return 'Please enter a valid email';
  }
  return null;
}

String? validatePassword(String? value, String emptyMessage) {
  if (value == null || value.isEmpty) {
    return emptyMessage;
  }
  if (value.length < 6) {
    return 'Password must be at least 6 characters';
  }
  return null;
}

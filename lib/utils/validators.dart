// Form checks used by the login, register, task and category screens.

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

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
  if (!_emailPattern.hasMatch(value.trim())) {
    return 'Please enter a valid email';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Please enter your password';
  }
  if (value.length < 6) {
    return 'Password must be at least 6 characters'; // Firebase minimum
  }
  return null;
}

String? validateTaskTitle(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter a task title';
  }
  if (value.trim().length > 80) {
    return 'Title must be 80 characters or less';
  }
  return null;
}

String? validateCategoryName(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter a module name';
  }
  if (value.trim().length > 40) {
    return 'Module name must be 40 characters or less';
  }
  return null;
}

String? validateWeeklyGoal(String? value) {
  final goal = int.tryParse(value?.trim() ?? '');
  if (goal == null) {
    return 'Please enter a whole number';
  }
  if (goal < 1 || goal > 50) {
    return 'Goal must be between 1 and 50';
  }
  return null;
}

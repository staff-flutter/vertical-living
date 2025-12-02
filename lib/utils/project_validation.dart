class ProjectValidation {
  static String? validateProjectName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Project name is required';
    }
    if (value.trim().length < 3) {
      return 'Project name must be at least 3 characters';
    }
    return null;
  }

  static String? validateDuration(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Duration is required';
    }
    final duration = int.tryParse(value);
    if (duration == null) {
      return 'Duration must be a number';
    }
    if (duration <= 0) {
      return 'Duration must be greater than 0';
    }
    if (duration > 365) {
      return 'Duration cannot exceed 365 days';
    }
    return null;
  }

  static String? validateStartDate(DateTime? date) {
    if (date == null) {
      return 'Start date is required';
    }
    final today = DateTime.now();
    if (date.isBefore(DateTime(today.year, today.month, today.day))) {
      return 'Start date cannot be in the past';
    }
    return null;
  }

  static String? validateDescription(String? value) {
    if (value != null && value.length > 500) {
      return 'Description cannot exceed 500 characters';
    }
    return null;
  }
}



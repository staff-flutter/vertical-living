class ErrorHelper {
  /// Convert technical error messages to user-friendly messages
  static String getUserFriendlyError(String errorMessage, int? statusCode) {
    // Convert to lowercase for easier matching
    final lowerError = errorMessage.toLowerCase();
    
    // Handle specific status codes first
    if (statusCode != null) {
      switch (statusCode) {
        case 400:
          if (lowerError.contains('email') && lowerError.contains('exist')) {
            return 'This email is already registered. Please use a different email or try logging in.';
          }
          if (lowerError.contains('invalid') && lowerError.contains('email')) {
            return 'Please enter a valid email address.';
          }
          if (lowerError.contains('password')) {
            return 'Password must be at least 6 characters long.';
          }
          return 'Please check your information and try again.';
          
        case 401:
          if (lowerError.contains('password') || lowerError.contains('credential')) {
            return 'Incorrect email or password. Please check your credentials and try again.';
          }
          return 'Invalid login credentials. Please try again.';
          
        case 403:
          return 'Access denied. Please contact your administrator.';
          
        case 404:
          if (lowerError.contains('user') || lowerError.contains('account')) {
            return 'Account not found. Please check your email or register a new account.';
          }
          return 'The requested resource was not found.';
          
        case 409:
          if (lowerError.contains('email')) {
            return 'This email is already registered. Please use a different email.';
          }
          return 'This information is already in use. Please try different details.';
          
        case 422:
          return 'Please check all required fields and try again.';
          
        case 429:
          return 'Too many attempts. Please wait a few minutes before trying again.';
          
        case 500:
        case 502:
        case 503:
        case 504:
          return 'Server is temporarily unavailable. Please try again later.';
      }
    }
    
    // Handle common error patterns
    if (lowerError.contains('network') || lowerError.contains('connection')) {
      return 'Network connection error. Please check your internet connection and try again.';
    }
    
    if (lowerError.contains('timeout')) {
      return 'Request timed out. Please check your connection and try again.';
    }
    
    if (lowerError.contains('email') && (lowerError.contains('exist') || lowerError.contains('taken') || lowerError.contains('duplicate'))) {
      return 'This email is already registered. Please use a different email or try logging in.';
    }
    
    if (lowerError.contains('password') && lowerError.contains('incorrect')) {
      return 'Incorrect password. Please try again.';
    }
    
    if (lowerError.contains('user') && lowerError.contains('not found')) {
      return 'Account not found. Please check your email or register a new account.';
    }
    
    if (lowerError.contains('invalid') && lowerError.contains('email')) {
      return 'Please enter a valid email address.';
    }
    
    if (lowerError.contains('invalid') && lowerError.contains('password')) {
      return 'Invalid password format. Password must be at least 6 characters long.';
    }
    
    if (lowerError.contains('required') || lowerError.contains('missing')) {
      return 'Please fill in all required fields.';
    }
    
    if (lowerError.contains('unauthorized') || lowerError.contains('access denied')) {
      return 'Access denied. Please check your credentials.';
    }
    
    if (lowerError.contains('server error') || lowerError.contains('internal error')) {
      return 'Server error occurred. Please try again later.';
    }
    
    if (lowerError.contains('validation')) {
      return 'Please check your information and try again.';
    }
    
    // If no specific pattern matches, return a generic user-friendly message
    // but avoid showing technical details
    if (errorMessage.length > 100 || lowerError.contains('exception') || lowerError.contains('error:')) {
      return 'Something went wrong. Please try again or contact support if the problem persists.';
    }
    
    // Return the original message if it's already user-friendly
    return errorMessage;
  }
  
  /// Get user-friendly error for login failures
  static String getLoginError(String errorMessage, int? statusCode) {
    final lowerError = errorMessage.toLowerCase();
    
    if (statusCode == 401 || lowerError.contains('unauthorized') || 
        lowerError.contains('invalid credentials') || lowerError.contains('login failed')) {
      return 'Incorrect email or password. Please check your credentials and try again.';
    }
    
    if (lowerError.contains('account') && lowerError.contains('not found')) {
      return 'Account not found. Please check your email or register a new account.';
    }
    
    if (lowerError.contains('account') && lowerError.contains('disabled')) {
      return 'Your account has been disabled. Please contact support.';
    }
    
    return getUserFriendlyError(errorMessage, statusCode);
  }
  
  /// Get user-friendly error for registration failures
  static String getRegistrationError(String errorMessage, int? statusCode) {
    final lowerError = errorMessage.toLowerCase();
    
    if (lowerError.contains('email') && (lowerError.contains('exist') || lowerError.contains('taken'))) {
      return 'This email is already registered. Please use a different email or try logging in.';
    }
    
    if (lowerError.contains('phone') && lowerError.contains('exist')) {
      return 'This phone number is already registered. Please use a different number.';
    }
    
    if (lowerError.contains('weak password') || lowerError.contains('password too short')) {
      return 'Password is too weak. Please use at least 6 characters with letters and numbers.';
    }
    
    return getUserFriendlyError(errorMessage, statusCode);
  }
}
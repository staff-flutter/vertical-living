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
          
        case 504:
          return 'Server gateway timeout. The server is temporarily overloaded. Please try again in a few moments.';
        case 500:
        case 502:
        case 503:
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

    if (lowerError.contains('gateway time-out') || lowerError.contains('504') || lowerError.contains('<html>')) {
      return 'Server is temporarily overloaded. Please wait a moment and try again, or try uploading a smaller file.';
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

  /// Get user-friendly error for site measurement operations
  static String getSiteMeasurementError(String errorMessage, int? statusCode) {
    final lowerError = errorMessage.toLowerCase();

    // Handle specific site measurement errors
    if (lowerError.contains('access denied') && lowerError.contains('not assigned to this stage')) {
      return 'Access denied: You are not assigned to this stage. Please contact your administrator to assign you to the Site Measurement stage.';
    }

    if (lowerError.contains('access denied') && lowerError.contains('stage')) {
      return 'Access denied: You don\'t have permission to access this stage. Please contact your administrator.';
    }

    if (lowerError.contains('stage not accessible') || lowerError.contains('stage locked')) {
      return 'This stage is currently locked. Please complete previous stages first.';
    }

    if (lowerError.contains('file upload') && lowerError.contains('failed')) {
      return 'File upload failed. Please check your file format and try again.';
    }

    if (lowerError.contains('file too large') || lowerError.contains('size limit')) {
      return 'File is too large. Please select a smaller file.';
    }

    if (lowerError.contains('invalid file type') || lowerError.contains('unsupported format')) {
      return 'Invalid file type. Please upload only supported file formats (PDF, JPG, PNG, MP4, MOV).';
    }

    if (lowerError.contains('room') && lowerError.contains('not found')) {
      return 'Room not found. Please refresh the page and try again.';
    }

    if (lowerError.contains('measurement') && lowerError.contains('invalid')) {
      return 'Invalid measurement values. Please enter valid numeric values.';
    }

    if (lowerError.contains('deadline') && lowerError.contains('past')) {
      return 'Cannot set deadline in the past. Please select a future date.';
    }

    if (lowerError.contains('already completed')) {
      return 'This stage is already completed.';
    }

    if (lowerError.contains('already assigned')) {
      return 'This task is already assigned to another staff member.';
    }

    if (lowerError.contains('network') || lowerError.contains('connection')) {
      return 'Network connection error. Please check your internet connection and try again.';
    }

    if (lowerError.contains('timeout')) {
      return 'Request timed out. Please try again.';
    }

    if (lowerError.contains('server error') || lowerError.contains('internal error')) {
      return 'Server error occurred. Please try again later.';
    }

    // Handle status codes for site measurement
    if (statusCode != null) {
      switch (statusCode) {
        case 400:
          return 'Invalid request. Please check your input and try again.';
        case 401:
          return 'Authentication failed. Please log in again.';
        case 403:
          return 'Access denied. You don\'t have permission to perform this action.';
        case 404:
          return 'Resource not found. Please refresh the page and try again.';
        case 409:
          return 'Conflict occurred. This action may have already been completed.';
        case 422:
          return 'Validation failed. Please check all required fields.';
        case 429:
          return 'Too many requests. Please wait a moment and try again.';
        case 504:
          return 'Server gateway timeout. The server is temporarily overloaded. Please try again in a few moments.';
        case 500:
        case 502:
        case 503:
          return 'Server is temporarily unavailable. Please try again later.';
      }
    }

    // If no specific pattern matches, clean up the message and make it user-friendly
    if (errorMessage.length > 100 || lowerError.contains('exception') || lowerError.contains('error:')) {
      return 'Something went wrong. Please try again or contact support if the problem persists.';
    }

    // Capitalize first letter and clean up common technical terms
    String cleanMessage = errorMessage
        .replaceAll('exception:', '')
        .replaceAll('error:', '')
        .trim();

    if (cleanMessage.isNotEmpty) {
      cleanMessage = cleanMessage[0].toUpperCase() + cleanMessage.substring(1);
    }

    return cleanMessage;
  }

  /// Get user-friendly error for client requirements operations
  static String getClientRequirementsError(String errorMessage, int? statusCode) {
    final lowerError = errorMessage.toLowerCase();

    // Handle specific client requirements errors
    if (lowerError.contains('token') && (lowerError.contains('invalid') || lowerError.contains('expired'))) {
      return 'Session expired. Please refresh the page and try again.';
    }

    if (lowerError.contains('client data') && lowerError.contains('not found')) {
      return 'Client information not found. Please fill in the client details.';
    }

    if (lowerError.contains('form') && lowerError.contains('not found')) {
      return 'Requirement form not found. The form may not be created yet.';
    }

    if (lowerError.contains('already completed')) {
      return 'This requirement form has already been completed.';
    }

    if (lowerError.contains('room') && lowerError.contains('already exists')) {
      return 'A room with this name already exists. Please use a different name.';
    }

    if (lowerError.contains('room') && lowerError.contains('not found')) {
      return 'Room not found. It may have been deleted or doesn\'t exist.';
    }

    if (lowerError.contains('item') && lowerError.contains('not found')) {
      return 'Item not found. It may have been deleted or doesn\'t exist.';
    }

    if (lowerError.contains('file upload') && lowerError.contains('failed')) {
      return 'File upload failed. Please check your file format and try again.';
    }

    if (lowerError.contains('file too large') || lowerError.contains('size limit')) {
      return 'File is too large. Please select a smaller file (max 10MB).';
    }

    if (lowerError.contains('invalid file type') || lowerError.contains('unsupported format')) {
      return 'Invalid file type. Please upload only supported formats (PDF, JPG, PNG, MP4, MOV).';
    }

    if (lowerError.contains('deadline') && lowerError.contains('past')) {
      return 'Cannot set deadline in the past. Please select a future date.';
    }

    if (lowerError.contains('validation') && lowerError.contains('failed')) {
      return 'Please check all required fields and try again.';
    }

    if (lowerError.contains('email') && lowerError.contains('invalid')) {
      return 'Please enter a valid email address.';
    }

    if (lowerError.contains('phone') && lowerError.contains('invalid')) {
      return 'Please enter a valid phone number with country code.';
    }

    if (lowerError.contains('required field') || lowerError.contains('missing')) {
      return 'Please fill in all required fields.';
    }

    // Handle status codes for client requirements
    if (statusCode != null) {
      switch (statusCode) {
        case 400:
          if (lowerError.contains('room')) {
            return 'Invalid room data. Please check the room name and try again.';
          }
          if (lowerError.contains('client')) {
            return 'Invalid client information. Please check all fields and try again.';
          }
          return 'Invalid request. Please check your information and try again.';
        case 401:
          return 'Authentication failed. Please log in again.';
        case 403:
          return 'Access denied. You don\'t have permission to perform this action.';
        case 404:
          return 'Resource not found. Please refresh the page and try again.';
        case 409:
          return 'Conflict occurred. This action may have already been completed.';
        case 422:
          return 'Validation failed. Please check all required fields.';
        case 429:
          return 'Too many requests. Please wait a moment and try again.';
        case 500:
        case 502:
        case 503:
          return 'Server is temporarily unavailable. Please try again later.';
        case 504:
          return 'Request timed out. Please try again.';
      }
    }

    // Fall back to general error handling
    return getUserFriendlyError(errorMessage, statusCode);
  }
}


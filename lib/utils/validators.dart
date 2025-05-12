class Validators {
  // First Name Validation
  static String? validateFristname(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'First name is required';
    }

    // Check if name contains only letters and spaces
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'First name should contain only letters';
    }

    // Optional: Minimum and maximum name length
    if (value.trim().length < 2) {
      return 'First name must be at least 2 characters long';
    }

    if (value.trim().length > 50) {
      return 'First name cannot exceed 50 characters';
    }

    return null;
  }

  // Last Name Validation
  static String? validateLastname(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Last name is required';
    }

    // Check if name contains only letters and spaces
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'Last name should contain only letters';
    }

    // Optional: Minimum and maximum name length
    if (value.trim().length < 2) {
      return 'Last name must be at least 2 characters long';
    }

    if (value.trim().length > 50) {
      return 'Last name cannot exceed 50 characters';
    }

    return null;
  }

  // Email Validation for Signup
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }

    // Comprehensive email validation regex
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      caseSensitive: false,
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }

    final validDomains = [
      'gmail.com',
      'yahoo.com',
      'hotmail.com',
      'outlook.com',
      'icloud.com',
      'protonmail.com',
    ];

    final domain = value.trim().split('@').last.toLowerCase();
    if (!validDomains.contains(domain)) {
      return 'Please use a common email provider';
    }

    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  // Email Validation for Sign In
  static String? validateSignInEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }

    // Basic email format validation
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      caseSensitive: false,
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  // Phone Number Validation
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    // Remove all non-digit characters
    final cleanedNumber = value.replaceAll(RegExp(r'\D'), '');

    // Validate US phone number format (10 digits)
    if (cleanedNumber.length != 10) {
      return 'Please enter a valid 10-digit phone number';
    }

    // Optional: Additional checks for area codes, etc.
    final areaCode = cleanedNumber.substring(0, 3);
    final invalidAreaCodes = ['000', '911'];

    if (invalidAreaCodes.contains(areaCode)) {
      return 'Invalid area code';
    }

    return null;
  }

  // Strong Password Validation for Signup
  static String? validateStrongPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Password is required';
    }

    // Minimum password length
    if (value.length < 8) {
      return 'Password must be at least 8 characters long';
    }

    // Check for at least one uppercase letter
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    // Check for at least one lowercase letter
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }

    // Check for at least one number
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }

    // Check for at least one special character
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least one special character';
    }

    // Optional: Check for common passwords
    final commonPasswords = [
      'password',
      '123456',
      'qwerty',
      'admin',
      'letmein',
    ];

    if (commonPasswords.contains(value.toLowerCase())) {
      return 'This password is too common. Please choose a different one.';
    }

    return null;
  }

  // Password Validation for Sign In
  static String? validateSignInPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your password';
    }

    // Minimum length check
    if (value.length < 6) {
      return 'Password must be at least 6 characters long';
    }

    return null;
  }

  // Password Match Validation
  static String? validatePasswordMatch(
    String? password,
    String? confirmPassword,
  ) {
    if (password == null || confirmPassword == null) {
      return 'Please confirm your password';
    }

    if (password.trim() != confirmPassword.trim()) {
      return 'Passwords do not match';
    }

    return null;
  }

  // Validate Remembered Email Format
  static bool isValidRememberedEmail(String? email) {
    if (email == null || email.trim().isEmpty) {
      return false;
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      caseSensitive: false,
    );

    return emailRegex.hasMatch(email.trim());
  }

  // Validate Password Reset Email
  static String? validatePasswordResetEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      caseSensitive: false,
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  // Sanitize Input
  static String sanitizeInput(String input) {
    // Remove leading and trailing whitespace
    return input.trim();
  }

  // Check if Sign In Credentials Seem Valid
  static bool areSignInCredentialsBasicallyValid(
    String email,
    String password,
  ) {
    return validateSignInEmail(email) == null &&
        validateSignInPassword(password) == null;
  }
}

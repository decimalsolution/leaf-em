class Validators {
  //Email Validations
  static final RegExp _emailRegExp = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  // Password Validations
  static final RegExp _hasUppercase = RegExp(r'[A-Z]');
  static final RegExp _hasLowercase = RegExp(r'[a-z]');
  static final RegExp _hasNumber = RegExp(r'[0-9]');
  static final RegExp _hasSpecialChar = RegExp(r'[!@#$%^&*(),.?":{}|<>]');
  // Name Validations
  static final RegExp _nameRegExp = RegExp(r'^[a-zA-Z\s]+$');
  // Phone number Validations
  static final RegExp _phoneRegExp = RegExp(r'^[0-9]{10,}$');

  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegExp.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  // Basic password validation for login
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  // Strong password validation for registration
  static String? validateStrongPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    // Create a list of password problems
    List<String> problems = [];

    if (!_hasUppercase.hasMatch(value)) {
      problems.add('uppercase letter');
    }
    if (!_hasLowercase.hasMatch(value)) {
      problems.add('lowercase letter');
    }
    if (!_hasNumber.hasMatch(value)) {
      problems.add('number');
    }
    if (!_hasSpecialChar.hasMatch(value)) {
      problems.add('special character');
    }

    // If there are problems, return them
    if (problems.isNotEmpty) {
      return 'Password must include at least one ${problems.join(', ')}';
    }

    return null;
  }

  // Password matching validation
  static String? validatePasswordMatch(
    String? password,
    String? confirmPassword,
  ) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }
    if (password != confirmPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  // Name validation
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (!_nameRegExp.hasMatch(value)) {
      return 'Name should only contain letters';
    }
    return null;
  }

  // Phone number validation
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    if (!_phoneRegExp.hasMatch(value)) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }

  // Username validation
  static String? validateFristname(String? value) {
    if (value == null || value.isEmpty) {
      return 'First Name is required';
    }
    if (value.length < 4) {
      return 'First Name must be at least 4 characters';
    }
    return null;
  }

  // Lastname validation
  static String? validateLastname(String? value) {
    if (value == null || value.isEmpty) {
      return 'Last Name is required';
    }
    if (value.length < 4) {
      return 'Last Name must be at least 4 characters';
    }
    return null;
  }

  // Address validation
  static String? validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'Address is required';
    }
    if (value.length < 10) {
      return 'Address must be at least 10 characters';
    }
    return null;
  }

  //Zip code validation
  static String? validateZipCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Zip code is required';
    }
    if (value.length < 5) {
      return 'Zip code must be at least 5 characters';
    }
    return null;
  }

  // Date validation
  static String? validateDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Date is required';
    }

    // Add more complex date validation logic if needed

    return null;
  }

  // Required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
}

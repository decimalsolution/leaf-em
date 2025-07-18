import 'package:flutter/material.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/rate-skills.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';

class Validators {
  // First Name Validation
  static String? validateFristname(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'First name is required';
    }

    // Check if name contains only spaces
    if (value.trim().isEmpty) {
      return 'First name cannot be empty';
    }

    // Check if name contains only letters and spaces
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'First name should contain only letters';
    }

    // Optional: Minimum and maximum name length
    if (value.trim().length < 3) {
      return 'First name must be at least 3 characters long';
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

    // Check if name contains only spaces
    if (value.trim().isEmpty) {
      return 'Last name cannot be empty';
    }

    // Check if name contains only letters and spaces
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'Last name should contain only letters';
    }

    // Optional: Minimum and maximum name length
    if (value.trim().length < 3) {
      return 'Last name must be at least 3 characters long';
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

    // final validDomains = [
    //   'gmail.com',
    //   'yahoo.com',
    //   'hotmail.com',
    //   'outlook.com',
    //   'icloud.com',
    //   'protonmail.com',
    // ];

    // final domain = value.trim().split('@').last.toLowerCase();
    // if (!validDomains.contains(domain)) {
    //   return 'Please use a common email provider';
    // }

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
    if (value.length < 8) {
      return 'Password must be at least 8 characters long';
    }

    return null;
  }

  // Password Match Validation
  static String? validatePasswordMatch(
    String? password,
    String? confirmPassword,
  ) {
    if (confirmPassword == null || confirmPassword.trim().isEmpty) {
      return 'Confirm password is required';
    }

    if (password == null || password.trim().isEmpty) {
      return 'Password is required';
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

  // ADDED ADDRESS FORM VALIDATION METHODS BELOW

  // Address validation
  static String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Address is required';
    }

    if (value.trim().length < 5) {
      return 'Address must be at least 5 characters';
    }

    return null;
  }

  // Location validation (Home/Office)
  static String? validateLocation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Location is required';
    }

    // Optional: Check against allowed location types
    List<String> allowedLocations = ['Home', 'Office', 'Other'];
    if (!allowedLocations.any(
      (loc) => value.toLowerCase().contains(loc.toLowerCase()),
    )) {
      return 'Please enter a valid location type (Home, Office, or Other)';
    }

    return null;
  }

  // State validation
  static String? validateState(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'State selection is required';
    }

    return null;
  }

  // City validation
  static String? validateCity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'City is required';
    }

    // Allow letters, spaces, hyphens, periods, and apostrophes for cities like "St. Mary's"
    if (!RegExp(r"^[a-zA-Z\s\-\.\'+]+$").hasMatch(value.trim())) {
      return 'City contains invalid characters';
    }

    if (value.trim().length < 2) {
      return 'City must be at least 2 characters';
    }

    return null;
  }

  // Zip code validation
  static String? validateZipCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Zip code is required';
    }

    // US zip code pattern: either 5 digits or 5+4 format
    if (!RegExp(r'^\d{5}(-\d{4})?$').hasMatch(value.trim())) {
      return 'Enter a valid zip code (e.g., 12345 or 12345-6789)';
    }

    return null;
  }

  // Apartment number validation
  static String? validateApartmentNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Apartment number is required';
    }

    // Allow letters, numbers, hyphens, slashes, periods, and hashtags (common apartment formats)
    // Examples: 123, 12A, 12-B, #5, Apt 5, 5/B, 12.5, etc.
    if (!RegExp(r'^[a-zA-Z0-9\s\-\/\.\#]+$').hasMatch(value.trim())) {
      return 'Apartment number contains invalid characters';
    }

    // Maximum length check
    if (value.trim().length > 20) {
      return 'Apartment number should not exceed 20 characters';
    }

    return null;
  }

  // Street address validation
  static String? validateStreetAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Street address is required';
    }

    if (value.trim().length < 3) {
      return 'Street address must be at least 3 characters';
    }

    if (value.trim().length > 100) {
      return 'Street address cannot exceed 100 characters';
    }

    // Allow letters, numbers, spaces, and common address characters
    // Including: hyphens, periods, commas, hashtags, slashes, apostrophes, parentheses
    if (!RegExp(r"^[a-zA-Z0-9\s\-\.,#\/\'\(\)]+$").hasMatch(value.trim())) {
      return 'Street address contains invalid characters';
    }

    return null;
  }

  // Bio validation
  static String? validateBio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bio is required';
    }
    if (value.startsWith(' ') || value.endsWith(' ')) {
      return 'Bio should not start or end with a space';
    }
    // Check if bio contains only letters, numbers and spaces
    if (!RegExp(r'^[a-zA-Z0-9\s]+$').hasMatch(value.trim())) {
      return 'Bio should not contain any special characters';
    }
    if (value.contains(RegExp(r'[0-9]'))) {
      return 'Bio should not contain any numbers';
    }

    if (value.trim().length < 10) {
      return 'Bio must be at least 10 characters';
    }

    if (value.trim().length > 500) {
      return 'Bio cannot exceed 500 characters';
    }

    // Check for potentially harmful content
    if (value.contains(RegExp(r'<[^>]*>|javascript:|data:'))) {
      return 'Bio contains invalid content';
    }

    return null;
  }

  // Experience validation
  static String? validateExperience(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Experience is required';
    }

    // Try to parse the experience as a number
    final experience = double.tryParse(value);
    if (experience == null) {
      return 'Experience must be a valid number';
    }

    if (experience < 0) {
      return 'Experience cannot be negative';
    }

    if (experience > 100) {
      return 'Experience seems unusually high';
    }

    return null;
  }

  // User type validation
  static String? validateUserType(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please select a user type';
    }

    final validTypes = ['Plant Parent', 'Plant Sitter'];
    if (!validTypes.contains(value)) {
      return 'Please select a valid user type';
    }

    return null;
  }

  // Terms and conditions validation
  static String? validateTermsAndConditions(bool? value) {
    if (value == null || !value) {
      return 'You must accept the terms and conditions';
    }
    return null;
  }

  // Enhanced location validation
  static String? validateLocationEnhanced(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Location is required';
    }
    if (value.trim().length < 2) {
      return 'Location must be at least 2 characters';
    }
    if (value.trim().length > 50) {
      return 'Location cannot exceed 50 characters';
    }
    // Allow letters, numbers, spaces, hyphens, slashes, periods, apostrophes, and hashtags
    if (!RegExp(r"^[a-zA-Z0-9\s\-\/\.\'\#]+$").hasMatch(value.trim())) {
      return 'Location contains invalid characters';
    }
    return null;
  }

  // Enhanced street2 validation (optional field)
  static String? validateStreet2(String? value) {
    // If empty, it's valid since it's optional
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    if (value.trim().length < 3) {
      return 'Street address 2 must be at least 3 characters';
    }

    if (value.trim().length > 50) {
      return 'Street address 2 cannot exceed 50 characters';
    }

    // Allow letters, numbers, spaces, and common address characters
    if (!RegExp(r'^[a-zA-Z0-9\s\-\.,#]+$').hasMatch(value.trim())) {
      return 'Street address 2 contains invalid characters';
    }

    return null;
  }

  // Enhanced phone number validation
  static String? validatePhoneEnhanced(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    // Remove all non-digit characters
    final cleanedNumber = value.replaceAll(RegExp(r'\D'), '');

    // Validate US phone number format (10 digits)
    if (cleanedNumber.length != 10) {
      return 'Please enter a valid 10-digit phone number';
    }

    // Additional checks for area codes
    final areaCode = cleanedNumber.substring(0, 3);
    final invalidAreaCodes = ['000', '911', '555'];
    final validAreaCodes = RegExp(r'^[2-9][0-9]{2}$');

    if (invalidAreaCodes.contains(areaCode)) {
      return 'Invalid area code';
    }

    if (!validAreaCodes.hasMatch(areaCode)) {
      return 'Invalid area code format';
    }

    return null;
  }

  // Enhanced zip code validation
  static String? validateZipCodeEnhanced(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Zip code is required';
    }

    // US zip code pattern: either 5 digits or 5+4 format
    // Note: ZIP codes starting with 0 are valid (e.g., Massachusetts: 01xxx, Connecticut: 06xxx)
    if (!RegExp(r'^\d{5}(-\d{4})?$').hasMatch(value.trim())) {
      return 'Enter a valid zip code (e.g., 12345 or 12345-6789)';
    }

    return null;
  }

  // Entry instructions validation
  static String? validateEntryInstructions(String? value) {
    // If empty, it's valid since it's optional
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    if (value.trim().length < 5) {
      return 'Entry instructions must be at least 5 characters long';
    }
    if (value.trim().length > 250) {
      return 'Entry instructions cannot exceed 250 characters';
    }

    // Allow common characters used in instructions: letters, numbers, spaces, and common punctuation
    // Including: periods, commas, hyphens, slashes, apostrophes, parentheses, hashtags, etc.
    if (!RegExp(
      r"^[a-zA-Z0-9\s\-\/\.\,\'\(\)\#\:\;\!\?\&]+$",
    ).hasMatch(value.trim())) {
      return 'Entry instructions contain invalid characters';
    }

    return null;
  }

  // Validate Feedback Subject
  static String? validateFeedbackSubject(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Subject is required';
    }

    // // Check if subject contains only letters, numbers and spaces
    // if (!RegExp(r'^[a-zA-Z0-9\s]+$').hasMatch(value.trim())) {
    //   return 'Subject should not contain special characters';
    // }
    return null;
  }

  // Validate Feedback Message
  static String? validateFeedbackMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Message is required';
    }

    // Optional: Minimum and maximum message length
    if (value.trim().length < 10) {
      return 'Message must be at least 10 characters long';
    }

    if (value.trim().length > 1000) {
      return 'Message cannot exceed 1000 characters';
    }

    return null;
  }

  // Validate Dispute Title
  static String? validateDisputeTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Title is required';
    }

    if (value.trim().length < 3) {
      return 'Title must be at least 3 characters long';
    }

    if (value.trim().length > 100) {
      return 'Title cannot exceed 100 characters';
    }

    return null;
  }

  // Validate Dispute Reason
  static String? validateDisputeReason(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Reason is required';
    }

    if (value.trim().length < 10) {
      return 'Reason must be at least 10 characters long';
    }

    if (value.trim().length > 1000) {
      return 'Reason cannot exceed 1000 characters';
    }

    return null;
  }

  // Validate skill rates
  static String? validateSkillRates(
    Map<String, Map<String, ServiceOption>> selectedOptions,
  ) {
    bool hasSelectedSkills = false;

    selectedOptions.forEach((category, options) {
      options.forEach((option, data) {
        if (data?.checked == true) {
          hasSelectedSkills = true;
        }
      });
    });

    if (!hasSelectedSkills) {
      return 'Please select at least one skill';
    }

    return null;
  }

  // Validate Dispute Images
  static String? validateDisputeImages(List<dynamic>? images) {
    if (images == null || images.isEmpty) {
      return 'At least one image is required';
    }
    return null;
  }

  // International Phone Number Validation (US only for now)
  static String? validateInternationalPhone(PhoneNumber? phoneNumber) {
    if (phoneNumber == null ||
        phoneNumber.phoneNumber == null ||
        phoneNumber.phoneNumber!.isEmpty) {
      return 'Phone number is required';
    }

    // Check if the phone number is valid using library validation
    try {
      // Extract just the phone number without country code for US validation
      String phoneNumberString = phoneNumber.phoneNumber!;

      // Remove all non-digit characters
      String digitsOnly = phoneNumberString.replaceAll(RegExp(r'[^\d]'), '');

      // Handle US country code
      if (digitsOnly.startsWith('1') && digitsOnly.length == 11) {
        digitsOnly = digitsOnly.substring(1);
      }

      // US phone numbers should have exactly 10 digits
      if (digitsOnly.length != 10) {
        return 'Please enter a valid US phone number';
      }

      // Check if area code is valid (first digit can't be 0 or 1)
      String areaCode = digitsOnly.substring(0, 3);
      if (areaCode.startsWith('0') || areaCode.startsWith('1')) {
        return 'Area code cannot start with 0 or 1';
      }

      // Check if exchange code is valid (first digit can't be 0 or 1)
      String exchangeCode = digitsOnly.substring(3, 6);
      if (exchangeCode.startsWith('0') || exchangeCode.startsWith('1')) {
        return 'Invalid phone number format';
      }

      return null;
    } catch (e) {
      return 'Please enter a valid phone number';
    }
  }

  // Enhanced phone number validation for string input (international)
  static String? validatePhoneString(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    // Remove all non-digit characters except +
    final cleanedNumber = value.replaceAll(RegExp(r'[^\d+]'), '');

    // Check if it starts with + for international format
    if (cleanedNumber.startsWith('+')) {
      // International format validation
      if (cleanedNumber.length < 8 || cleanedNumber.length > 15) {
        return 'Please enter a valid international phone number';
      }
    } else {
      // Fallback to US validation for backward compatibility
      final digitsOnly = cleanedNumber.replaceAll(RegExp(r'\D'), '');
      if (digitsOnly.length != 10) {
        return 'Please enter a valid 10-digit phone number';
      }
    }

    return null;
  }
}

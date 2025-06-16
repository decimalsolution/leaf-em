class CardValidator {
  static String? validateCardHolder(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter card holder name';
    }

    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'Card holder name must contain only letters and spaces';
    }

    if (value.trim().length < 3) {
      return 'Card holder name must be at least 3 characters';
    }

    if (value.trim().length > 50) {
      return 'Card holder name cannot exceed 50 characters';
    }

    return null;
  }

  static String? validateCardNumber(String? value, String? cvv) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter card number';
    }

    final cleaned = value.replaceAll(' ', '');

    // Check card type and length
    if (cleaned.startsWith('4')) {
      // Visa
      if (cleaned.length != 16) {
        return 'Visa card number must be 16 digits';
      }
    } else if (cleaned.startsWith('5')) {
      // Mastercard
      if (cleaned.length != 16) {
        return 'Mastercard number must be 16 digits';
      }
      if (!RegExp(r'^5[1-5]').hasMatch(cleaned)) {
        return 'Invalid Mastercard number';
      }
    } else if (cleaned.startsWith('34') || cleaned.startsWith('37')) {
      // American Express
      if (cleaned.length != 15) {
        return 'American Express card number must be 15 digits';
      }
    } else if (cleaned.startsWith('6')) {
      // Discover
      if (cleaned.length != 16) {
        return 'Discover card number must be 16 digits';
      }
    } else {
      return 'Unsupported card type';
    }

    // Basic Luhn algorithm check
    if (!_isValidLuhn(cleaned)) {
      return 'Invalid card number';
    }

    return null;
  }

  static String? validateExpiryDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter expiry date';
    }

    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(value)) {
      return 'Use MM/YY format';
    }

    final parts = value.split('/');
    final month = int.tryParse(parts[0]);
    final year = int.tryParse(parts[1]);

    if (month == null || year == null || month < 1 || month > 12) {
      return 'Invalid month';
    }

    final now = DateTime.now();
    final currentYear = now.year % 100; // Last two digits
    final currentMonth = now.month;

    // Check if card is expired
    if (year < currentYear || (year == currentYear && month < currentMonth)) {
      return 'Card has expired';
    }

    // Check if expiry date is too far in the future (e.g., 10 years)
    if (year > (currentYear + 10)) {
      return 'Expiry date seems too far in the future';
    }

    return null;
  }

  static String? validateCVV(String? value, String? cardNumber) {
    if (value == null || value.isEmpty) {
      return 'Please enter CVV';
    }

    final cleanedCard = cardNumber?.replaceAll(' ', '') ?? '';
    final isAmex = cleanedCard.startsWith('34') || cleanedCard.startsWith('37');

    if (isAmex) {
      if (!RegExp(r'^\d{4}$').hasMatch(value)) {
        return 'Amex CVV must be 4 digits';
      }
    } else {
      if (!RegExp(r'^\d{3}$').hasMatch(value)) {
        return 'CVV must be 3 digits';
      }
    }

    // Check for invalid CVV patterns
    if (value == '000') {
      return 'Invalid CVV';
    }

    return null;
  }

  static String formatCardNumber(String cardNumber) {
    final cleaned = cardNumber.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < cleaned.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(cleaned[i]);
    }
    return buffer.toString();
  }

  static bool _isValidLuhn(String cardNumber) {
    int sum = 0;
    bool isEven = false;
    for (int i = cardNumber.length - 1; i >= 0; i--) {
      int digit = int.parse(cardNumber[i]);
      if (isEven) {
        digit *= 2;
        if (digit > 9) {
          digit -= 9;
        }
      }
      sum += digit;
      isEven = !isEven;
    }
    return sum % 10 == 0;
  }

  // Get card type from number
  static String getCardType(String cardNumber) {
    final cleaned = cardNumber.replaceAll(' ', '');
    if (cleaned.startsWith('4')) {
      return 'Visa';
    } else if (cleaned.startsWith('5')) {
      return 'Mastercard';
    } else if (cleaned.startsWith('34') || cleaned.startsWith('37')) {
      return 'American Express';
    } else if (cleaned.startsWith('6')) {
      return 'Discover';
    }
    return 'Unknown';
  }
}

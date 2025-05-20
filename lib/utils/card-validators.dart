class CardValidator {
  static String? validateCardHolder(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter card holder name';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'Card holder name must contain only letters and spaces';
    }
    return null;
  }

  static String? validateCardNumber(String? value, String? cvv) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter card number';
    }
    final cleaned = value.replaceAll(' ', '');
    if (!RegExp(r'^\d{16}$').hasMatch(cleaned)) {
      return 'Card number must be 16 digits';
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
    if (year < currentYear || (year == currentYear && month < currentMonth)) {
      return 'Card has expired';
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
}

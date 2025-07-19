/// Utility functions for phone number processing
class PhoneUtils {
  /// Removes the "+1" prefix from a phone number if present
  /// This is used before sending phone numbers to the backend
  static String removeUSCountryCode(String phoneNumber) {
    if (phoneNumber.isEmpty) {
      return phoneNumber;
    }

    // Remove any whitespace
    String cleaned = phoneNumber.replaceAll(RegExp(r'\s+'), '');

    // Remove "+1" prefix if present
    if (cleaned.startsWith('+1')) {
      cleaned = cleaned.substring(2);
    }

    return cleaned;
  }
}

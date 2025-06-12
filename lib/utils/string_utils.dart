class StringUtils {
  /// Capitalizes the first letter of the string.
  static String capitalizeFirst(String input) {
    if (input.isEmpty) return input;
    return input[0].toUpperCase() + input.substring(1);
  }

  /// Capitalizes the first letter of each word in the string.
  static String capitalizeWords(String input) {
    return input
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  /// Truncates the string and adds an ellipsis if it exceeds [maxLength].
  static String truncateWithEllipsis(String input, int maxLength) {
    if (input.length <= maxLength) return input;
    return input.substring(0, maxLength) + '...';
  }

  /// Removes all whitespace from the string.
  static String removeWhitespace(String input) {
    return input.replaceAll(RegExp(r'\s+'), '');
  }

  /// Converts a string to snake_case.
  static String toSnakeCase(String input) {
    return input
        .replaceAllMapped(
          RegExp(r'([a-z0-9])([A-Z])'),
          (match) => '${match.group(1)}_${match.group(2)}',
        )
        .replaceAll(RegExp(r'\s+'), '_')
        .toLowerCase();
  }

  /// Converts a string to camelCase.
  static String toCamelCase(String input) {
    final words = input.split(RegExp(r'[_\s-]+'));
    if (words.isEmpty) return input;
    return words.first.toLowerCase() +
        words.skip(1).map((w) => capitalizeFirst(w.toLowerCase())).join();
  }
}

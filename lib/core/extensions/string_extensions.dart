/// Extension methods for String
extension StringExtensions on String {
  /// Checks if string is empty or null
  bool get isEmpty_ => isEmpty;

  /// Checks if string is not empty
  bool get isNotEmpty_ => isNotEmpty;

  /// Capitalize first letter
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Check if string is a valid email
  bool get isValidEmail {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(this);
  }

  /// Check if string is numeric
  bool get isNumeric {
    if (isEmpty) return false;
    return double.tryParse(this) != null;
  }
}

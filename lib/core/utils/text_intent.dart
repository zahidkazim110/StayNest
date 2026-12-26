/// Tiny helpers for the search assistant's keyword matching.
class TextIntent {
  TextIntent._();

  static final RegExp _greeting = RegExp(
    r'\b(hi|hello|hey|salam|assalam)\b',
    caseSensitive: false,
  );

  /// True only when a greeting appears as a whole word, so words such as
  /// "which" or "this" are not mistaken for "hi".
  static bool isGreeting(String text) => _greeting.hasMatch(text);
}

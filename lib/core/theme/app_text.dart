/// The one type scale of StayNest.
///
/// Every screen uses the same font (Plus Jakarta Sans, see [AppTheme]) and only
/// these sizes, so the same kind of text looks the same everywhere. Use the
/// weights in [AppWeight] for the same reason. A test (`test/design_scale_test.dart`)
/// fails when a size or weight outside the scale is written in `lib/`.
class AppText {
  AppText._();

  /// Tiny labels, badges and time stamps.
  static const double caption = 11;

  /// Secondary text, chips, hints and table cells.
  static const double small = 12;

  /// Normal reading text and buttons.
  static const double body = 14;

  /// Emphasised body text, card titles and form values.
  static const double subtitle = 16;

  /// Section headings and the app bar title.
  static const double title = 18;

  /// Screen headlines.
  static const double headline = 22;

  /// Hero headings and big numbers.
  static const double display = 26;

  static const List<double> scale = [
    caption,
    small,
    body,
    subtitle,
    title,
    headline,
    display,
  ];
}

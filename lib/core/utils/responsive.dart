import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Width classes (in logical pixels) used to adapt layouts.
class Breakpoints {
  Breakpoints._();

  /// From this width a hostel list switches from one to two columns
  /// (large phones in landscape, foldables, tablets in portrait).
  static const double twoColumns = 600;

  /// The app never stretches wider than this; extra space is left empty on
  /// both sides so text lines and forms stay comfortable to read.
  static const double maxContentWidth = 840;
}

extension ResponsiveContext on BuildContext {
  /// Width the app can actually use (already limited by [ResponsiveFrame]).
  double get contentWidth => MediaQuery.sizeOf(this).width;

  /// How many hostel cards fit side by side.
  int get cardColumns =>
      contentWidth >= Breakpoints.twoColumns ? 2 : 1;
}

/// Keeps the app readable on any screen: on wide windows (tablets, landscape
/// phones, desktop) the content is centred in a column of at most [maxWidth]
/// and descendants see that narrower width through [MediaQuery].
class ResponsiveFrame extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveFrame({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.maxContentWidth,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= maxWidth) return child;

    final narrowed = media.copyWith(
      size: Size(maxWidth, media.size.height),
      padding: media.padding.copyWith(left: 0, right: 0),
      viewPadding: media.viewPadding.copyWith(left: 0, right: 0),
    );

    return ColoredBox(
      color: AppColors.surfaceSecondary,
      child: Center(
        child: SizedBox(
          width: maxWidth,
          height: media.size.height,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border.symmetric(
                vertical: BorderSide(color: AppColors.border),
              ),
            ),
            child: MediaQuery(data: narrowed, child: child),
          ),
        ),
      ),
    );
  }
}

/// Builds the children of a sliver list in [columns] columns. Items in the same
/// row get the same height. With one column it behaves like a normal list.
SliverChildBuilderDelegate adaptiveRows({
  required int columns,
  required int itemCount,
  required IndexedWidgetBuilder itemBuilder,
  double gap = 16,
}) {
  if (columns <= 1) {
    return SliverChildBuilderDelegate(itemBuilder, childCount: itemCount);
  }
  final rows = (itemCount / columns).ceil();
  return SliverChildBuilderDelegate((context, row) {
    final start = row * columns;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var column = 0; column < columns; column++) ...[
            if (column > 0) SizedBox(width: gap),
            Expanded(
              child: start + column < itemCount
                  ? itemBuilder(context, start + column)
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }, childCount: rows);
}

/// `MaterialApp.builder` for the whole app: limits extreme font scaling and
/// keeps the content in a readable column on wide screens. Shared with the
/// layout tests so they exercise exactly what the app does.
Widget stayNestAppBuilder(BuildContext context, Widget? child) {
  return MediaQuery.withClampedTextScaling(
    minScaleFactor: 0.9,
    maxScaleFactor: 1.2,
    child: ResponsiveFrame(child: child ?? const SizedBox.shrink()),
  );
}

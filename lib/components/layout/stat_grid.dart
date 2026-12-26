import 'package:flutter/material.dart';

/// Lays small tiles out in equal columns. Each row is as tall as its tallest
/// tile, so the grid grows with the system text size instead of cutting the
/// tiles off at a fixed height.
class StatGrid extends StatelessWidget {
  final List<Widget> children;
  final int columns;
  final double gap;

  const StatGrid({
    super.key,
    required this.children,
    this.columns = 2,
    this.gap = 11,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += columns) {
      final slice = children.skip(start).take(columns).toList();
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < columns; i++) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(child: i < slice.length ? slice[i] : const SizedBox()),
              ],
            ],
          ),
        ),
      );
      if (start + columns < children.length) rows.add(SizedBox(height: gap));
    }
    return Column(children: rows);
  }
}

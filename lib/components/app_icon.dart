import 'package:flutter/material.dart';

import '../core/theme/app_icons.dart';

/// The icon widget of StayNest: one vector icon set (Phosphor), one size scale.
///
/// Every icon is drawn as a plain, single-colour vector icon, the way the bell,
/// the heart and the chat bubble look in other apps. The size comes from
/// [AppIconSize] and defaults to [AppIconSize.md].
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.shadows,
  });

  final IconData? icon;
  final double? size;
  final Color? color;
  final List<Shadow>? shadows;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size ?? IconTheme.of(context).size ?? AppIconSize.md,
      color: color,
      shadows: shadows,
    );
  }
}

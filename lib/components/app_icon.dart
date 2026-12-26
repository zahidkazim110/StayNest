import 'package:flutter/material.dart';

import '../core/theme/app_icons_3d.dart';

/// Drop-in replacement for [Icon].
///
/// Object icons (building, bed, bell, star, lock...) are shown as realistic 3D
/// images. The 3D art is full colour, so a plain vector icon is used instead
/// when the icon is meant to look inactive or sit on a dark colour (grey or
/// white colour), and for controls that have no 3D version (arrows, close,
/// search, show/hide password and so on).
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

  static const double _defaultSize = 24;

  /// Whether the tint asked for suits full-colour 3D art.
  static bool _suits3d(Color? tint, Color? inherited) {
    if (tint != null) {
      if (tint.a < 0.6) return false;
      if (tint.computeLuminance() > 0.85) return false;
      return HSLColor.fromColor(tint).saturation > 0.25;
    }

    // No explicit colour: only skip 3D when the surroundings tint icons white.
    return inherited == null || inherited.computeLuminance() <= 0.85;
  }

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final data = icon;
    final asset = data == null ? null : AppIcons3D.assetFor(data);

    if (asset != null && _suits3d(color, iconTheme.color)) {
      final dimension = size ?? iconTheme.size ?? _defaultSize;

      return Image.asset(
        asset,
        width: dimension,
        height: dimension,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      );
    }

    return Icon(data, size: size, color: color, shadows: shadows);
  }
}

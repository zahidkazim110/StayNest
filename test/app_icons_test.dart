import 'package:flutter_test/flutter_test.dart';
import 'package:staynest/core/theme/app_icons.dart';

void main() {
  test('icons come from the bundled Phosphor fonts', () {
    for (final icon in [
      AppIcons.apartmentRounded,
      AppIcons.bedOutlined,
      AppIcons.starRounded,
      AppIcons.arrowBackRounded,
      AppIcons.dropdown,
    ]) {
      expect(icon.fontPackage, isNull);
      expect(icon.fontFamily, startsWith('Phosphor'));
    }
  });

  test('solid and outlined variants use different weights', () {
    expect(AppIcons.starRounded.fontFamily, 'PhosphorFill');
    expect(AppIcons.starOutlineRounded.fontFamily, 'PhosphorRegular');
  });
}

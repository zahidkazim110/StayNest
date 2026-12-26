import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:staynest/components/app_icon.dart';
import 'package:staynest/core/theme/app_icons.dart';
import 'package:staynest/core/theme/app_icons_3d.dart';

Widget _host(Widget child) {
  return MaterialApp(home: Scaffold(body: Center(child: child)));
}

void main() {
  testWidgets('object icons render as 3D images', (tester) async {
    await tester.pumpWidget(
      _host(const AppIcon(AppIcons.apartmentRounded, size: 32)),
    );

    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('controls without a 3D version stay vector icons',
      (tester) async {
    await tester.pumpWidget(_host(const AppIcon(AppIcons.arrowBackRounded)));

    expect(find.byType(Icon), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('grey or white tints keep the vector icon', (tester) async {
    await tester.pumpWidget(
      _host(
        const Column(
          children: [
            AppIcon(AppIcons.starRounded, color: Colors.grey),
            AppIcon(AppIcons.starRounded, color: Colors.white),
          ],
        ),
      ),
    );

    expect(find.byType(Icon), findsNWidgets(2));
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('outline star and heart stay vector icons', (tester) async {
    await tester.pumpWidget(
      _host(
        const Column(
          children: [
            AppIcon(AppIcons.starOutlineRounded),
            AppIcon(AppIcons.favoriteBorder),
          ],
        ),
      ),
    );

    expect(find.byType(Icon), findsNWidgets(2));
    expect(find.byType(Image), findsNothing);
  });

  test('3D asset lookup', () {
    expect(AppIcons3D.assetFor(AppIcons.starRounded), 'assets/icons3d/star.png');
    expect(AppIcons3D.assetFor(AppIcons.starOutlineRounded), isNull);
    expect(AppIcons3D.assetFor(AppIcons.arrowBackRounded), isNull);
  });
}

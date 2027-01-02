import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:staynest/components/app_icon.dart';
import 'package:staynest/core/theme/app_icons.dart';

Widget _host(Widget child) {
  return MaterialApp(home: Scaffold(body: Center(child: child)));
}

void main() {
  testWidgets('every icon is a plain vector icon, never a picture',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const Column(
          children: [
            AppIcon(AppIcons.notificationsNoneRounded),
            AppIcon(AppIcons.favorite, color: Color(0xFFE5484D)),
            AppIcon(AppIcons.apartmentRounded, color: Color(0xFF087F75)),
            AppIcon(AppIcons.starRounded, color: Colors.grey),
            AppIcon(AppIcons.arrowBackRounded),
          ],
        ),
      ),
    );

    expect(find.byType(Icon), findsNWidgets(5));
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('the size defaults to the medium step of the scale',
      (tester) async {
    await tester.pumpWidget(_host(const AppIcon(AppIcons.homeRounded)));

    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.size, AppIconSize.md);
  });

  testWidgets('an explicit size is kept', (tester) async {
    await tester.pumpWidget(
      _host(const AppIcon(AppIcons.homeRounded, size: AppIconSize.lg)),
    );

    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.size, AppIconSize.lg);
  });

  test('notifications, messages and favourites have their own icons', () {
    final bell = AppIcons.notificationsNoneRounded;
    final chat = AppIcons.chatBubbleOutlineRounded;
    final heart = AppIcons.favorite;

    expect(bell.codePoint, isNot(chat.codePoint));
    expect(bell.codePoint, isNot(heart.codePoint));
    expect(chat.codePoint, isNot(heart.codePoint));
  });

  test('the icon size scale grows step by step', () {
    final scale = AppIconSize.scale;
    for (var i = 1; i < scale.length; i++) {
      expect(scale[i], greaterThan(scale[i - 1]));
    }
    expect(scale, contains(AppIconSize.md));
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:staynest/screens/authentication/role_selection_screen.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    // Page transitions on current Flutter take up to about a second.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('Sign In back button returns to role selection', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RoleSelectionScreen()));
    await settle(tester);

    expect(find.text('Choose your role'), findsOneWidget);

    await tester.ensureVisible(find.text('Student'));
    await tester.tap(find.text('Student'));
    await settle(tester);

    expect(find.text('Student Sign In'), findsOneWidget);

    await tester.tap(find.byTooltip('Go back'));
    await settle(tester);

    expect(find.text('Student Sign In'), findsNothing);
    expect(find.text('Choose your role'), findsOneWidget);
  });

  testWidgets('Hostel Owner card opens the owner Sign In', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RoleSelectionScreen()));
    await settle(tester);

    await tester.ensureVisible(find.text('Hostel Owner'));
    await tester.tap(find.text('Hostel Owner'));
    await settle(tester);

    expect(find.text('Hostel Owner Sign In'), findsOneWidget);
  });
}

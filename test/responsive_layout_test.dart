import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staynest/components/cards/hostel_card.dart';
import 'package:staynest/core/utils/responsive.dart';
import 'package:staynest/models/hostel_catalog.dart';
import 'package:staynest/screens/authentication/role_selection_screen.dart';
import 'package:staynest/screens/discovery/discovery_screen.dart';

import 'support/harness.dart';

/// Collects every framework error raised while [body] runs and fails with
/// their full text (including the "relevant error-causing widget" line), so
/// a CI log names the exact file and line that overflowed.
Future<void> _expectNoLayoutErrors(
  WidgetTester tester,
  Future<void> Function() body,
) async {
  final original = FlutterError.onError;
  final errors = <String>[];
  FlutterError.onError = (details) {
    final text = details.toString();
    errors.add(text.length > 1400 ? text.substring(0, 1400) : text);
  };
  try {
    await body();
  } finally {
    FlutterError.onError = original;
  }
  tester.takeException(); // already captured above
  expect(errors, isEmpty, reason: errors.take(3).join('\n-----\n'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadAppFonts();
    mockSecureStorage();
    SharedPreferences.setMockInitialValues(seedPrefs());
    await HostelCatalog.load(); // fills the asset cache once
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(seedPrefs());
  });

  group('no overflow on any screen size', () {
    for (final screen in allScreens.entries) {
      for (final size in testSizes.entries) {
        testWidgets('${screen.key} @ ${size.key}', (tester) async {
          setScreen(tester, size.value);
          await _expectNoLayoutErrors(tester, () async {
            await tester.pumpWidget(testApp(screen.value()));
            await settle(tester);
          });
          await tester.pumpWidget(const SizedBox.shrink());
        });
      }
    }
  });

  group('no overflow with very large system font', () {
    for (final screen in allScreens.entries) {
      for (final size in [
        testSizes['small phone 320x568']!,
        testSizes['phone 360x800']!,
      ]) {
        testWidgets('${screen.key} @ ${size.width.toInt()}x${size.height.toInt()} text x2',
            (tester) async {
          setScreen(tester, size, textScale: 2);
          await _expectNoLayoutErrors(tester, () async {
            await tester.pumpWidget(testApp(screen.value()));
            await settle(tester);
          });
          await tester.pumpWidget(const SizedBox.shrink());
        });
      }
    }
  });

  group('sheets and popups do not overflow', () {
    final sizes = {
      'small phone': testSizes['small phone 320x568']!,
      'phone': testSizes['phone 360x800']!,
      'large phone': testSizes['large phone 412x915']!,
      'tablet portrait': testSizes['tablet portrait 800x1280']!,
    };
    for (final scene in sheetScenes.entries) {
      for (final size in sizes.entries) {
        for (final textScale in [1.0, 2.0]) {
          if (textScale > 1 && size.key != 'small phone' && size.key != 'phone') {
            continue;
          }
          testWidgets('${scene.key} @ ${size.key} text x$textScale',
              (tester) async {
            setScreen(tester, size.value, textScale: textScale);
            await _expectNoLayoutErrors(tester, () async {
              await tester.pumpWidget(testApp(scene.value.screen()));
              await settle(tester);
              await scene.value.open(tester);
              await settle(tester);
              await settle(tester);
            });
            await tester.pumpWidget(const SizedBox.shrink());
          });
        }
      }
    }
  });

  group('adaptive layout', () {
    testWidgets('Discovery shows one column on a phone', (tester) async {
      setScreen(tester, const Size(360, 800));
      await tester.pumpWidget(testApp(const DiscoveryScreen()));
      await settle(tester);
      final cards = find.byType(HostelCard);
      expect(cards, findsWidgets);
      final first = tester.getTopLeft(cards.at(0));
      final second = tester.getTopLeft(cards.at(1));
      expect(second.dx, first.dx);
      expect(second.dy, greaterThan(first.dy));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('Discovery shows two columns on a tablet', (tester) async {
      setScreen(tester, const Size(800, 1280));
      await tester.pumpWidget(testApp(const DiscoveryScreen()));
      await settle(tester);
      final cards = find.byType(HostelCard);
      expect(cards, findsWidgets);
      final first = tester.getTopLeft(cards.at(0));
      final second = tester.getTopLeft(cards.at(1));
      expect(second.dy, first.dy);
      expect(second.dx, greaterThan(first.dx));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('content is centred in a column no wider than the limit',
        (tester) async {
      setScreen(tester, const Size(1280, 800));
      await tester.pumpWidget(testApp(const RoleSelectionScreen()));
      await settle(tester);
      final scaffold = tester.getRect(find.byType(Scaffold).first);
      expect(scaffold.width, Breakpoints.maxContentWidth);
      expect(scaffold.center.dx, 640);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('phones are not narrowed', (tester) async {
      setScreen(tester, const Size(412, 915));
      await tester.pumpWidget(testApp(const RoleSelectionScreen()));
      await settle(tester);
      expect(tester.getSize(find.byType(Scaffold).first).width, 412);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}

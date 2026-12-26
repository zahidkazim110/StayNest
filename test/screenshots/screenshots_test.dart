import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staynest/models/hostel_catalog.dart';

import '../support/harness.dart';

/// Renders every screen to a PNG so the layout can be looked at, not just
/// checked for overflow errors. Runs only in CI (SCREENSHOTS=1); the files
/// land in build/screenshots and the workflow publishes them to the
/// ci-screenshots branch.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final enabled = Platform.environment['SCREENSHOTS'] == '1';

  const shots = <String, Size>{
    'p360': Size(360, 800),
    'tall360': Size(360, 1800),
    's320': Size(320, 568),
  };

  setUpAll(() async {
    await loadAppFonts();
    mockSecureStorage();
    SharedPreferences.setMockInitialValues(seedPrefs());
    await HostelCatalog.load();
    Directory('build/screenshots').createSync(recursive: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(seedPrefs());
  });

  group('screenshots', () {
    var index = 0;
    for (final screen in allScreens.entries) {
      final number = (++index).toString().padLeft(2, '0');
      for (final shot in shots.entries) {
        testWidgets('$number ${screen.key} ${shot.key}', (tester) async {
          setScreen(tester, shot.value);
          final key = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(key: key, child: testApp(screen.value())),
          );
          // Let asset images decode (real async work), then settle animations.
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 400)),
          );
          await settle(tester);
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 200)),
          );
          // Intro animations (welcome, tutorial) run for up to ~3 seconds.
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 800));
          }

          final boundary =
              tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
          final bytes = await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 2);
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            return data!.buffer.asUint8List();
          });
          final safe = screen.key.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
          File('build/screenshots/${number}_${safe}_${shot.key}.png')
              .writeAsBytesSync(bytes!);
          // Layout errors are reported by the layout tests; here we only look.
          tester.takeException();
          await tester.pumpWidget(const SizedBox.shrink());
        });
      }
    }
  }, skip: enabled ? false : 'Set SCREENSHOTS=1 to render screenshots');
}

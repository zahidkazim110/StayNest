import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staynest/models/dummy_hostels.dart';
import 'package:staynest/models/hostel_catalog.dart';
import 'package:staynest/agent/hostel_agent.dart';
import 'package:staynest/screens/agent/hostel_agent_screen.dart';
import 'package:staynest/screens/ai_recommendation/ai_recommendation_screen.dart';
import 'package:staynest/screens/booking/booking_screen.dart';
import 'package:staynest/screens/hostel_comparison/hostel_comparison_screen.dart';
import 'package:staynest/screens/hostel_details/hostel_details_screen.dart';
import 'package:staynest/screens/hostel_reviews/hostel_reviews_screen.dart';
import 'package:staynest/screens/payment/payment_screen.dart';
import 'package:staynest/screens/room_selection/room_selection_screen.dart';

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

  // The layout tests use one hostel with very long text. For the pictures we
  // show the real demo hostels instead, so the screens look as they do on a phone.
  final demo = DummyHostels.all.first;
  final screens = <String, Widget Function()>{
    ...allScreens,
    'HostelDetails': () => HostelDetailsScreen(hostel: demo),
    'RoomSelection': () => RoomSelectionScreen(hostel: demo),
    'Booking': () => BookingScreen(hostel: demo, roomType: 'Double'),
    'Payment': () => PaymentScreen(
          hostel: demo,
          roomType: 'Double',
          studentName: 'Ayesha Khan',
          phoneNumber: '03001234567',
          checkInDate: '1 Jan 2027',
        ),
    'Reviews': () => HostelReviewsScreen(hostel: demo),
    'HostelAgent': () => HostelAgentScreen(hostels: DummyHostels.all),
    'HostelAgentResults': () => HostelAgentScreen(
          hostels: DummyHostels.all,
          initialPrompt: kAgentPrompt,
          agent: const LocalHostelAgent(stepDelay: Duration.zero),
        ),
    'HostelAgentAdjusted': () => HostelAgentScreen(
          hostels: DummyHostels.all,
          initialPrompt: 'Single room under 15000 in Islamabad',
          agent: const LocalHostelAgent(stepDelay: Duration.zero),
        ),
    'HostelAgentCompare': () => HostelAgentScreen(
          hostels: DummyHostels.all,
          initialPrompt: 'Compare the closest hostels with AC',
          agent: const LocalHostelAgent(stepDelay: Duration.zero),
        ),
    'AIRecommendation': () =>
        AIRecommendationScreen(hostels: DummyHostels.all),
    'Comparison': () => HostelComparisonScreen(hostels: DummyHostels.all),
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
    for (final screen in screens.entries) {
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

    // Sheets and popups, opened the way a student opens them.
    for (final scene in sheetScenes.entries) {
      final number = (++index).toString().padLeft(2, '0');
      for (final shot in shots.entries) {
        if (shot.key == 'tall360') continue;
        testWidgets('$number ${scene.key} ${shot.key}', (tester) async {
          setScreen(tester, shot.value);
          final key = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(key: key, child: testApp(scene.value.screen())),
          );
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 400)),
          );
          await settle(tester);
          await scene.value.open(tester);
          await settle(tester);
          await settle(tester);

          final boundary =
              tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
          final bytes = await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 2);
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            return data!.buffer.asUint8List();
          });
          final safe = scene.key.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
          File('build/screenshots/${number}_${safe}_${shot.key}.png')
              .writeAsBytesSync(bytes!);
          tester.takeException();
          await tester.pumpWidget(const SizedBox.shrink());
        });
      }
    }
  }, skip: enabled ? false : 'Set SCREENSHOTS=1 to render screenshots');
}

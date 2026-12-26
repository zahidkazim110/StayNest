import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staynest/components/cards/hostel_card.dart';
import 'package:staynest/core/theme/app_theme.dart';
import 'package:staynest/core/utils/responsive.dart';
import 'package:staynest/models/booking_record.dart';
import 'package:staynest/models/hostel.dart';
import 'package:staynest/models/hostel_catalog.dart';
import 'package:staynest/models/user_role.dart';
import 'package:staynest/screens/ai_assistant/ai_assistant_screen.dart';
import 'package:staynest/screens/ai_recommendation/ai_recommendation_screen.dart';
import 'package:staynest/screens/authentication/forgot_password_screen.dart';
import 'package:staynest/screens/authentication/login_screen.dart';
import 'package:staynest/screens/authentication/role_selection_screen.dart';
import 'package:staynest/screens/authentication/signup_screen.dart';
import 'package:staynest/screens/booking/booking_screen.dart';
import 'package:staynest/screens/booking/booking_timeline_screen.dart';
import 'package:staynest/screens/booking/my_bookings_screen.dart';
import 'package:staynest/screens/discovery/discovery_screen.dart';
import 'package:staynest/screens/home/home_screen.dart';
import 'package:staynest/screens/hostel_comparison/hostel_comparison_screen.dart';
import 'package:staynest/screens/hostel_details/hostel_details_screen.dart';
import 'package:staynest/screens/hostel_reviews/hostel_reviews_screen.dart';
import 'package:staynest/screens/notifications/notification_center_screen.dart';
import 'package:staynest/screens/owner/owner_analytics_screen.dart';
import 'package:staynest/screens/owner/owner_bookings_screen.dart';
import 'package:staynest/screens/owner/owner_dashboard_screen.dart';
import 'package:staynest/screens/owner/owner_hostel_screens.dart';
import 'package:staynest/screens/payment/payment_screen.dart';
import 'package:staynest/screens/profile/profile_settings_screen.dart';
import 'package:staynest/screens/profile/student_profile_screen.dart';
import 'package:staynest/screens/room_selection/room_selection_screen.dart';
import 'package:staynest/screens/saved_hostels/saved_hostels_screen.dart';
import 'package:staynest/screens/tutorial/tutorial_screen.dart';
import 'package:staynest/screens/welcome/welcome_screen.dart';

/// A hostel with long text on purpose: long names and many facilities are what
/// break layouts on narrow screens.
const _hostel = Hostel(
  id: 'T1',
  name: 'Al-Khidmat Girls Student Residence and Study Hostel',
  area: 'Street 14, Sector H-13 Near Iqra University, Islamabad',
  monthlyRent: 18500,
  distanceKm: 1.4,
  rating: 4.6,
  roomTypes: {'Single', 'Double', 'Triple', 'Shared', 'Family'},
  facilities: {
    'Wi-Fi',
    'Air Conditioning',
    'Laundry',
    'Mess',
    'Generator backup',
    'CCTV security',
    'Study room',
    'Attached bathroom',
  },
  googleMapsUrl: 'https://www.google.com/maps/search/?api=1&query=test',
  contactPhone: '03990343396',
  description:
      'A quiet student residence close to the university with a study room, '
      'backup power, security cameras and a mess serving three meals a day.',
  availableBeds: 7,
  roomPrices: {'Single': 24000, 'Double': 18500, 'Triple': 15000},
  roomAvailability: {'Single': 1, 'Double': 3, 'Triple': 3},
);

const _hostels = [
  _hostel,
  Hostel(
    name: 'University Living Hostel',
    area: 'H-13, Islamabad',
    monthlyRent: 18000,
    distanceKm: 0.8,
    rating: 4.8,
    roomTypes: {'Single', 'Double'},
    facilities: {'Wi-Fi', 'Air Conditioning'},
  ),
  Hostel(
    name: 'Campus View Hostel',
    area: 'Satellite Town, Rawalpindi',
    monthlyRent: 12000,
    distanceKm: 3.2,
    rating: 4.7,
    roomTypes: {'Shared'},
    facilities: {'Wi-Fi', 'Mess'},
  ),
];

Map<String, Object> _seedPrefs() {
  final base = DateTime(2026, 12, 20, 10);
  const statuses = [
    BookingStatus.pending,
    BookingStatus.confirmed,
    BookingStatus.declined,
    BookingStatus.cancelled,
  ];
  final bookings = [
    for (var i = 0; i < statuses.length; i++)
      BookingRecord(
        id: '17667800001$i',
        hostelName: _hostel.name,
        area: _hostel.area,
        roomType: 'Double',
        monthlyRent: 18500,
        studentName: 'Muhammad Abdul Rehman Siddiqui',
        phoneNumber: '03001234567',
        checkInDate: '1 Jan 2027',
        paymentMethod: 'Pay at hostel',
        status: statuses[i],
        createdAt: base.add(Duration(days: i)),
        ownerListingId: 'L1',
        hostelPhone: '03990343396',
        statusUpdatedAt: base.add(Duration(days: i, hours: 3)),
      ).toJson(),
  ];
  final listing = {
    'id': 'L1',
    'name': _hostel.name,
    'address': 'Street 14, Sector H-13',
    'city': 'Islamabad',
    'description': 'Test listing',
    'contactPhone': '03990343396',
    'googleMapsUrl': 'https://www.google.com/maps/search/?api=1&query=test',
    'facilities': ['Wi-Fi', 'Air conditioning', 'Mess', 'CCTV security'],
    'rooms': [
      {
        'id': 'R1',
        'roomName': 'Room 101',
        'roomType': 'Double',
        'monthlyRent': 18500,
        'capacity': 2,
        'availableBeds': 1,
        'facilities': ['Fan', 'Wi-Fi'],
      },
    ],
    'imagePaths': <String>[],
    'createdAt': '2026-12-01T10:00:00.000',
  };
  return {
    'staynest_bookings': jsonEncode(bookings),
    'staynest_owner_hostel_listings_v1': jsonEncode([listing]),
  };
}

final Map<String, Widget Function()> _screens = {
  'Welcome': () => const WelcomeScreen(),
  'Tutorial': () => const TutorialScreen(),
  'RoleSelection': () => const RoleSelectionScreen(),
  'Login (student)': () => const LoginScreen(selectedRole: UserRole.student),
  'Login (owner)': () => const LoginScreen(selectedRole: UserRole.hostelOwner),
  'Signup (student)': () => const SignupScreen(),
  'Signup (owner)': () =>
      const SignupScreen(selectedRole: UserRole.hostelOwner),
  'ForgotPassword': () => const ForgotPasswordScreen(),
  'Home': () => const HomeScreen(),
  'Discovery': () => const DiscoveryScreen(),
  'HostelDetails': () => const HostelDetailsScreen(hostel: _hostel),
  'RoomSelection': () => const RoomSelectionScreen(hostel: _hostel),
  'Booking': () =>
      const BookingScreen(hostel: _hostel, roomType: 'Double'),
  'Payment': () => const PaymentScreen(
        hostel: _hostel,
        roomType: 'Double',
        studentName: 'Ayesha Khan',
        phoneNumber: '03001234567',
        checkInDate: '1 Jan 2027',
      ),
  'MyBookings': () => const MyBookingsScreen(),
  'BookingTimeline': () => const BookingTimelineScreen(),
  'Reviews': () => const HostelReviewsScreen(hostel: _hostel),
  'Notifications': () => const NotificationCenterScreen(),
  'StudentProfile': () => const StudentProfileScreen(),
  'ProfileSettings': () => const ProfileSettingsScreen(),
  'SavedHostels': () => const SavedHostelsScreen(),
  'AIAssistant': () => const AIAssistantScreen(hostels: _hostels),
  'AIRecommendation': () => const AIRecommendationScreen(hostels: _hostels),
  'Comparison': () => const HostelComparisonScreen(hostels: _hostels),
  'OwnerDashboard': () => const OwnerDashboardScreen(),
  'OwnerHostels': () => const OwnerHostelsScreen(),
  'AddHostel': () => const AddHostelScreen(),
  'OwnerBookings': () => const OwnerBookingsScreen(),
  'OwnerAnalytics': () => const OwnerAnalyticsScreen(),
};

const _sizes = <String, Size>{
  'small phone 320x568': Size(320, 568),
  'phone 360x800': Size(360, 800),
  'large phone 412x915': Size(412, 915),
  'phone landscape 800x360': Size(800, 360),
  'tablet portrait 800x1280': Size(800, 1280),
  'tablet landscape 1280x800': Size(1280, 800),
};

/// The app theme with the family spelled out on every text style, because in
/// tests a style without a family would not use the Roboto loaded above.
ThemeData _testTheme() {
  final base = AppTheme.lightTheme;
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Roboto'),
  );
}

Widget _app(Widget home) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _testTheme(),
      builder: stayNestAppBuilder,
      home: home,
    );

void _setScreen(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

/// Tests draw text with a square placeholder font that is about twice as wide
/// as real text, which would report overflows that never happen on a phone.
/// Loading the real Roboto (what the app uses on Android) gives true widths.
Future<void> _loadRoboto() async {
  final loader = FontLoader('Roboto');
  for (final name in const [
    'Regular',
    'Medium',
    'SemiBold',
    'Bold',
    'ExtraBold',
  ]) {
    final bytes = File('test/fonts/Roboto-$name.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}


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
    await _loadRoboto();
    // Secure storage has no platform side in tests.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
    SharedPreferences.setMockInitialValues(_seedPrefs());
    await HostelCatalog.load(); // fills the asset cache once
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(_seedPrefs());
  });

  group('no overflow on any screen size', () {
    for (final screen in _screens.entries) {
      for (final size in _sizes.entries) {
        testWidgets('${screen.key} @ ${size.key}', (tester) async {
          _setScreen(tester, size.value);
          await _expectNoLayoutErrors(tester, () async {
            await tester.pumpWidget(_app(screen.value()));
            await _settle(tester);
          });
          await tester.pumpWidget(const SizedBox.shrink());
        });
      }
    }
  });

  group('no overflow with very large system font', () {
    for (final screen in _screens.entries) {
      for (final size in [
        _sizes['small phone 320x568']!,
        _sizes['phone 360x800']!,
      ]) {
        testWidgets('${screen.key} @ ${size.width.toInt()}x${size.height.toInt()} text x2',
            (tester) async {
          _setScreen(tester, size, textScale: 2);
          await _expectNoLayoutErrors(tester, () async {
            await tester.pumpWidget(_app(screen.value()));
            await _settle(tester);
          });
          await tester.pumpWidget(const SizedBox.shrink());
        });
      }
    }
  });

  group('adaptive layout', () {
    testWidgets('Discovery shows one column on a phone', (tester) async {
      _setScreen(tester, const Size(360, 800));
      await tester.pumpWidget(_app(const DiscoveryScreen()));
      await _settle(tester);
      final cards = find.byType(HostelCard);
      expect(cards, findsWidgets);
      final first = tester.getTopLeft(cards.at(0));
      final second = tester.getTopLeft(cards.at(1));
      expect(second.dx, first.dx);
      expect(second.dy, greaterThan(first.dy));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('Discovery shows two columns on a tablet', (tester) async {
      _setScreen(tester, const Size(800, 1280));
      await tester.pumpWidget(_app(const DiscoveryScreen()));
      await _settle(tester);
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
      _setScreen(tester, const Size(1280, 800));
      await tester.pumpWidget(_app(const RoleSelectionScreen()));
      await _settle(tester);
      final scaffold = tester.getRect(find.byType(Scaffold).first);
      expect(scaffold.width, Breakpoints.maxContentWidth);
      expect(scaffold.center.dx, 640);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('phones are not narrowed', (tester) async {
      _setScreen(tester, const Size(412, 915));
      await tester.pumpWidget(_app(const RoleSelectionScreen()));
      await _settle(tester);
      expect(tester.getSize(find.byType(Scaffold).first).width, 412);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}

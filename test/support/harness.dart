import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:staynest/core/theme/app_theme.dart';
import 'package:staynest/core/utils/responsive.dart';
import 'package:staynest/models/booking_record.dart';
import 'package:staynest/models/hostel.dart';
import 'package:staynest/models/user_role.dart';
import 'package:staynest/agent/hostel_agent.dart';
import 'package:staynest/screens/agent/hostel_agent_screen.dart';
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
const kTestHostel = Hostel(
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

/// A request that matches two of the test hostels, so the whole result layout
/// (timeline, cards, follow-up chips) is drawn.
const kAgentPrompt = 'Hostel with Wi-Fi and AC under 20000 in Islamabad';

const kTestHostels = [
  kTestHostel,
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

Map<String, Object> seedPrefs() {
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
        hostelName: kTestHostel.name,
        area: kTestHostel.area,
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
    'name': kTestHostel.name,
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

final Map<String, Widget Function()> allScreens = {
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
  'HostelDetails': () => const HostelDetailsScreen(hostel: kTestHostel),
  'RoomSelection': () => const RoomSelectionScreen(hostel: kTestHostel),
  'Booking': () =>
      const BookingScreen(hostel: kTestHostel, roomType: 'Double'),
  'Payment': () => const PaymentScreen(
        hostel: kTestHostel,
        roomType: 'Double',
        studentName: 'Ayesha Khan',
        phoneNumber: '03001234567',
        checkInDate: '1 Jan 2027',
      ),
  'MyBookings': () => const MyBookingsScreen(),
  'BookingTimeline': () => const BookingTimelineScreen(),
  'Reviews': () => const HostelReviewsScreen(hostel: kTestHostel),
  'Notifications': () => const NotificationCenterScreen(),
  'StudentProfile': () => const StudentProfileScreen(),
  'ProfileSettings': () => const ProfileSettingsScreen(),
  'SavedHostels': () => const SavedHostelsScreen(),
  'HostelAgent': () => const HostelAgentScreen(hostels: kTestHostels),
  'HostelAgentResults': () => const HostelAgentScreen(
        hostels: kTestHostels,
        initialPrompt: kAgentPrompt,
        agent: LocalHostelAgent(stepDelay: Duration.zero),
      ),
  'AIRecommendation': () => const AIRecommendationScreen(hostels: kTestHostels),
  'Comparison': () => const HostelComparisonScreen(hostels: kTestHostels),
  'OwnerDashboard': () => const OwnerDashboardScreen(),
  'OwnerHostels': () => const OwnerHostelsScreen(),
  'AddHostel': () => const AddHostelScreen(),
  'OwnerBookings': () => const OwnerBookingsScreen(),
  'OwnerAnalytics': () => const OwnerAnalyticsScreen(),
};

/// A screen plus the taps that open one of its sheets or popups, so the
/// layout tests and the screenshots can look at them too.
class SheetScene {
  const SheetScene(this.screen, this.open);

  final Widget Function() screen;
  final Future<void> Function(WidgetTester tester) open;
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) {
    // Long lists build their rows lazily, so scroll until the row exists.
    await tester.scrollUntilVisible(
      finder.first,
      200,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 40,
    );
  }
  expect(finder, findsWidgets, reason: 'Could not find "$text" to tap');
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder.first);
}

final Map<String, SheetScene> sheetScenes = {
  'Sort sheet': SheetScene(
    () => const DiscoveryScreen(),
    (tester) => _tapText(tester, 'Recommended'),
  ),
  'Filter sheet': SheetScene(
    () => const DiscoveryScreen(),
    (tester) => _tapText(tester, 'Filters'),
  ),
  'Hostel actions sheet': SheetScene(
    () => const HostelDetailsScreen(hostel: kTestHostel),
    (tester) async {
      final button = find.byTooltip('More options');
      expect(button, findsOneWidget);
      await tester.tap(button);
    },
  ),
  'Notification sheet': SheetScene(
    () => const NotificationCenterScreen(),
    (tester) => _tapText(tester, 'Booking confirmed'),
  ),
  'Help sheet': SheetScene(
    () => const StudentProfileScreen(),
    (tester) => _tapText(tester, 'Help'),
  ),
  'Logout popup': SheetScene(
    () => const StudentProfileScreen(),
    (tester) => _tapText(tester, 'Logout'),
  ),
};

const testSizes = <String, Size>{
  'small phone 320x568': Size(320, 568),
  'phone 360x800': Size(360, 800),
  'large phone 412x915': Size(412, 915),
  'phone landscape 800x360': Size(800, 360),
  'tablet portrait 800x1280': Size(800, 1280),
  'tablet landscape 1280x800': Size(1280, 800),
};

/// The real app theme: it bundles its own font, so tests and screenshots
/// show the same typography as the phone.
ThemeData testTheme() => AppTheme.lightTheme;

Widget testApp(Widget home) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: testTheme(),
      builder: stayNestAppBuilder,
      home: home,
    );

void setScreen(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

/// Tests draw text with a square placeholder font that is about twice as wide
/// as real text, which would report overflows that never happen on a phone.
/// Loading the bundled fonts (text and icons) gives true widths and glyphs.
Future<void> loadAppFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final path in files) {
      final bytes = File(path).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  const jakarta = 'assets/fonts/jakarta/PlusJakartaSans_';
  await load('PlusJakartaSans', [
    '${jakarta}400Regular.ttf',
    '${jakarta}500Medium.ttf',
    '${jakarta}600SemiBold.ttf',
    '${jakarta}700Bold.ttf',
    '${jakarta}800ExtraBold.ttf',
  ]);
  await load('PhosphorRegular', ['assets/fonts/Phosphor.ttf']);
  await load('PhosphorFill', ['assets/fonts/Phosphor-Fill.ttf']);
  await load('PhosphorBold', ['assets/fonts/Phosphor-Bold.ttf']);
}

/// Mocks the platform side of flutter_secure_storage (absent in tests).
void mockSecureStorage() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async => null,
  );
}

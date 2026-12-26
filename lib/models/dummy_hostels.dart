import 'hostel.dart';

/// The four demo hostels that ship with the app. They are plain Dart objects:
/// no dataset, no backend and no phone numbers. Owner listings saved on the
/// device appear next to them.
class DummyHostels {
  DummyHostels._();

  static const String _img = 'assets/images/hostels';

  static const List<Hostel> all = [
    Hostel(
      id: 'demo-university-living',
      name: 'University Living Hostel',
      area: 'H-13, Islamabad',
      monthlyRent: 18000,
      distanceKm: 0.8,
      rating: 4.8,
      roomTypes: {'Single', 'Double'},
      facilities: {
        'Wi-Fi',
        'Air Conditioning',
        'Laundry',
        'Study room',
        'CCTV security',
        'Hot water',
      },
      description:
          'A quiet four-storey residence a short walk from the H-13 campuses. '
          'Rooms are bright, the study room stays open late and there is hot '
          'water all day.',
      availableBeds: 6,
      roomPrices: {'Single': 24000, 'Double': 18000},
      roomAvailability: {'Single': 2, 'Double': 4},
      coverAsset: '$_img/cover_university_living.jpg',
      galleryAssets: ['$_img/room_single.jpg', '$_img/room_double.jpg'],
    ),
    Hostel(
      id: 'demo-campus-view',
      name: 'Campus View Hostel',
      area: 'Satellite Town, Rawalpindi',
      monthlyRent: 12000,
      distanceKm: 3.2,
      rating: 4.7,
      roomTypes: {'Shared', 'Triple'},
      facilities: {'Wi-Fi', 'Mess', 'Laundry', 'Generator backup'},
      description:
          'Friendly shared rooms with a home-style mess serving three meals a '
          'day. Backup power keeps the lights and Wi-Fi on during load-shedding.',
      availableBeds: 9,
      roomPrices: {'Shared': 12000, 'Triple': 14000},
      roomAvailability: {'Shared': 6, 'Triple': 3},
      coverAsset: '$_img/cover_campus_view.jpg',
      galleryAssets: ['$_img/room_shared.jpg', '$_img/room_double.jpg'],
    ),
    Hostel(
      id: 'demo-green-valley',
      name: 'Green Valley Girls Hostel',
      area: 'G-10, Islamabad',
      monthlyRent: 17500,
      distanceKm: 1.5,
      rating: 4.6,
      roomTypes: {'Single', 'Double', 'Triple'},
      facilities: {
        'Wi-Fi',
        'Air Conditioning',
        'Mess',
        'Laundry',
        'CCTV security',
        'Study room',
      },
      description:
          'A secure girls residence with a warden on every floor, a calm study '
          'room and a view of the Margalla hills from the upper rooms.',
      availableBeds: 6,
      roomPrices: {'Single': 28000, 'Double': 22000, 'Triple': 17500},
      roomAvailability: {'Single': 1, 'Double': 3, 'Triple': 2},
      coverAsset: '$_img/cover_green_valley.jpg',
      galleryAssets: ['$_img/room_double.jpg', '$_img/room_single.jpg'],
    ),
    Hostel(
      id: 'demo-scholars-inn',
      name: 'Scholars Inn',
      area: 'Bahria Town Phase 4, Rawalpindi',
      monthlyRent: 9500,
      distanceKm: 5.1,
      rating: 4.4,
      roomTypes: {'Shared', 'Double'},
      facilities: {'Wi-Fi', 'Mess', 'Generator backup'},
      description:
          'An affordable hostel for students on a budget, with simple clean '
          'rooms, a mess and regular transport to the main universities.',
      availableBeds: 10,
      roomPrices: {'Shared': 9500, 'Double': 12000},
      roomAvailability: {'Shared': 8, 'Double': 2},
      coverAsset: '$_img/cover_scholars_inn.jpg',
      galleryAssets: ['$_img/room_shared.jpg', '$_img/room_double.jpg'],
    ),
  ];

  /// A few short reviews for each demo hostel, by hostel id.
  static const Map<String, List<DummyReview>> reviews = {
    'demo-university-living': [
      DummyReview(5, 'Clean rooms and the study room is open till late. Easy walk to class.', 'Hamza R.'),
      DummyReview(5, 'AC works properly and the staff is quick to fix things.', 'Sana M.'),
      DummyReview(4, 'Good value for a single room. Laundry could be faster.', 'Bilal A.'),
    ],
    'demo-campus-view': [
      DummyReview(5, 'The mess food tastes like home. Generator saved my exams.', 'Usman T.'),
      DummyReview(4, 'Friendly roommates and a calm place to study.', 'Areeb S.'),
      DummyReview(5, 'Fair rent for Rawalpindi. Wi-Fi is fine for online classes.', 'Talha K.'),
    ],
    'demo-green-valley': [
      DummyReview(5, 'I feel safe here. The warden is kind and the rooms are spotless.', 'Mahnoor F.'),
      DummyReview(5, 'Lovely view of the hills and a quiet study room.', 'Ayesha N.'),
      DummyReview(4, 'A little pricey but worth it for the security.', 'Rabia Q.'),
    ],
    'demo-scholars-inn': [
      DummyReview(4, 'Best budget option near Bahria. Rooms are simple but clean.', 'Danish H.'),
      DummyReview(4, 'Mess is decent and the owner listens to feedback.', 'Faizan L.'),
      DummyReview(5, 'Cheap, safe and the transport to campus is reliable.', 'Zeeshan P.'),
    ],
  };
}

class DummyReview {
  final int rating;
  final String comment;
  final String author;
  const DummyReview(this.rating, this.comment, this.author);
}

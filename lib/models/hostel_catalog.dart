import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'booking_record.dart';
import 'booking_storage.dart';
import 'hostel.dart';
import 'owner_hostel.dart';

/// A review that ships with a bundled sample hostel.
class SampleReview {
  final int rating;
  final String comment;
  final String author;

  const SampleReview({
    required this.rating,
    required this.comment,
    required this.author,
  });
}

/// Builds the list of hostels the student screens show: the bundled sample
/// listings (Islamabad and Rawalpindi) plus the listings owners saved on this
/// device. Every student screen reads hostels through here, so they all agree.
class HostelCatalog {
  HostelCatalog._();

  static const String _hostelsAsset = 'assets/data/sample_hostels.json';
  static const String _reviewsAsset = 'assets/data/sample_reviews.json';

  static List<Hostel>? _sampleCache;
  static Map<String, List<SampleReview>>? _reviewCache;

  /// Owner listings first (newest on top), then the sample hostels.
  static Future<List<Hostel>> load() async {
    final samples = await _loadSamples();
    final owner = await _loadOwnerListings();
    final reserved = await _reservedBeds();

    final adjusted = samples.map((hostel) {
      final held = reserved[hostel.name];
      if (held == null || hostel.roomAvailability == null) return hostel;
      return _withReservedBeds(hostel, held);
    }).toList();

    return [...owner, ...adjusted];
  }

  static Future<List<Hostel>> _loadOwnerListings() async {
    try {
      final listings = await OwnerHostelStorage.getHostels();
      return [
        for (final listing in listings)
          if (listing.rooms.isNotEmpty) fromListing(listing),
      ];
    } catch (_) {
      return const [];
    }
  }

  static Future<List<Hostel>> _loadSamples() async {
    final cached = _sampleCache;
    if (cached != null) return cached;
    try {
      final raw = await rootBundle.loadString(_hostelsAsset);
      final decoded = jsonDecode(raw) as List<dynamic>;
      final list = <Hostel>[];
      for (final item in decoded) {
        try {
          list.add(_fromSampleMap(Map<String, dynamic>.from(item as Map)));
        } catch (_) {
          // Skip one damaged entry.
        }
      }
      _sampleCache = list;
      return list;
    } catch (_) {
      return const [];
    }
  }

  /// Parses one entry of the sample asset. The entry uses the same keys as a
  /// saved owner listing, plus rating, distance and a short area label.
  static Hostel _fromSampleMap(Map<String, dynamic> map) {
    final listing = OwnerHostel.fromMap(map);
    final label = map['areaLabel']?.toString() ?? listing.address;
    return fromListing(
      listing,
      area: '$label, ${listing.city}',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0,
      isOwnerListing: false,
    );
  }

  /// Beds held by Pending and Confirmed requests for sample hostels, by hostel
  /// name and room type. Owner listings are not counted here: their beds are
  /// reduced when the owner approves a request.
  static Future<Map<String, Map<String, int>>> _reservedBeds() async {
    final result = <String, Map<String, int>>{};
    try {
      final bookings = await BookingStorage.getBookings();
      for (final booking in bookings) {
        if (booking.isOwnerBooking) continue;
        if (!BookingStatus.isActive(booking.status)) continue;
        final byType = result.putIfAbsent(booking.hostelName, () => {});
        byType[booking.roomType] = (byType[booking.roomType] ?? 0) + 1;
      }
    } catch (_) {
      // No bookings could be read: show the listed availability.
    }
    return result;
  }

  static Hostel _withReservedBeds(Hostel hostel, Map<String, int> held) {
    final availability = Map<String, int>.from(hostel.roomAvailability!);
    held.forEach((type, count) {
      final current = availability[type];
      if (current != null) {
        availability[type] = current - count < 0 ? 0 : current - count;
      }
    });
    final total = availability.values.fold<int>(0, (a, b) => a + b);
    return Hostel(
      id: hostel.id,
      name: hostel.name,
      area: hostel.area,
      monthlyRent: hostel.monthlyRent,
      distanceKm: hostel.distanceKm,
      rating: hostel.rating,
      roomTypes: hostel.roomTypes,
      facilities: hostel.facilities,
      googleMapsUrl: hostel.googleMapsUrl,
      contactPhone: hostel.contactPhone,
      description: hostel.description,
      availableBeds: total,
      isOwnerListing: hostel.isOwnerListing,
      ownerListingId: hostel.ownerListingId,
      roomPrices: hostel.roomPrices,
      roomAvailability: availability,
      imagePaths: hostel.imagePaths,
    );
  }

  /// Converts a saved listing into the [Hostel] shown to students.
  static Hostel fromListing(
    OwnerHostel listing, {
    String? area,
    double rating = 0,
    double distanceKm = 0,
    bool isOwnerListing = true,
  }) {
    final rooms = listing.rooms;
    final rent = rooms.isEmpty
        ? 0
        : rooms.map((room) => room.monthlyRent).reduce((a, b) => a < b ? a : b);
    final roomTypes = rooms.map((room) => room.roomType).toSet();

    final roomPrices = <String, int>{};
    for (final room in rooms) {
      final current = roomPrices[room.roomType];
      if (current == null || room.monthlyRent < current) {
        roomPrices[room.roomType] = room.monthlyRent;
      }
    }

    final roomAvailability = <String, int>{
      for (final type in roomTypes)
        type: rooms
            .where((room) => room.roomType == type)
            .fold<int>(0, (total, room) => total + room.availableBeds),
    };

    return Hostel(
      id: listing.id,
      name: listing.name,
      area: area ?? '${listing.address}, ${listing.city}',
      monthlyRent: rent,
      distanceKm: distanceKm,
      rating: rating,
      roomTypes: roomTypes,
      facilities: _studentFacilities(listing),
      googleMapsUrl: listing.googleMapsUrl,
      contactPhone: listing.contactPhone,
      description: listing.description,
      availableBeds: roomAvailability.values.fold<int>(0, (a, b) => a + b),
      isOwnerListing: isOwnerListing,
      ownerListingId: isOwnerListing ? listing.id : null,
      roomPrices: roomPrices,
      roomAvailability: roomAvailability,
      imagePaths: listing.imagePaths,
    );
  }

  /// The facility names a student filters by (Wi-Fi, Air Conditioning, Laundry,
  /// Mess), plus the other facilities the hostel lists.
  static Set<String> _studentFacilities(OwnerHostel listing) {
    final facilities = <String>{};
    for (final facility in listing.facilities) {
      final value = facility.toLowerCase();
      if (value.contains('wi-fi')) {
        facilities.add('Wi-Fi');
      } else if (value.contains('air')) {
        facilities.add('Air Conditioning');
      } else if (value.contains('laundry')) {
        facilities.add('Laundry');
      } else if (value.contains('mess')) {
        facilities.add('Mess');
      } else {
        facilities.add(facility);
      }
    }
    for (final room in listing.rooms) {
      for (final facility in room.facilities) {
        final value = facility.toLowerCase();
        if (value == 'wi-fi') facilities.add('Wi-Fi');
        if (value == 'ac') facilities.add('Air Conditioning');
      }
    }
    return facilities;
  }

  /// Reviews that ship with a sample hostel (empty for owner listings).
  static Future<List<SampleReview>> sampleReviewsFor(String? hostelId) async {
    if (hostelId == null) return const [];
    final cached = _reviewCache;
    if (cached != null) return cached[hostelId] ?? const [];

    final loaded = <String, List<SampleReview>>{};
    try {
      final raw = await rootBundle.loadString(_reviewsAsset);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        final list = <SampleReview>[];
        for (final item in entry.value as List<dynamic>) {
          final map = Map<String, dynamic>.from(item as Map);
          list.add(SampleReview(
            rating: (map['rating'] as num?)?.toInt() ?? 5,
            comment: map['comment']?.toString() ?? '',
            author: map['author']?.toString() ?? 'StayNest student',
          ));
        }
        loaded[entry.key] = list;
      }
    } catch (_) {
      // The reviews are optional; show none if the file cannot be read.
    }
    _reviewCache = loaded;
    return loaded[hostelId] ?? const [];
  }
}

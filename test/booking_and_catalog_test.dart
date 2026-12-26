import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:staynest/models/booking_record.dart';
import 'package:staynest/models/dummy_hostels.dart';
import 'package:staynest/models/hostel.dart';

BookingRecord _sample({String id = '1766780000123', String status = 'Pending'}) {
  return BookingRecord(
    id: id,
    hostelName: 'Campus View Hostel',
    area: 'Satellite Town',
    roomType: 'Double',
    monthlyRent: 12000,
    studentName: 'Ayesha Khan',
    phoneNumber: '03001234567',
    checkInDate: '1 Jan 2027',
    paymentMethod: 'Pay at hostel',
    status: status,
    createdAt: DateTime(2026, 12, 26, 10, 30),
  );
}

void main() {
  group('BookingStatus', () {
    test('keeps the four real states', () {
      expect(BookingStatus.normalize('Pending'), BookingStatus.pending);
      expect(BookingStatus.normalize('Confirmed'), BookingStatus.confirmed);
      expect(BookingStatus.normalize('Declined'), BookingStatus.declined);
      expect(BookingStatus.normalize('Cancelled'), BookingStatus.cancelled);
    });

    test('treats old labels as pending', () {
      expect(BookingStatus.normalize('Demo Payment'), BookingStatus.pending);
      expect(BookingStatus.normalize(''), BookingStatus.pending);
    });

    test('only pending and confirmed bookings hold a bed', () {
      expect(BookingStatus.isActive('Pending'), isTrue);
      expect(BookingStatus.isActive('Confirmed'), isTrue);
      expect(BookingStatus.isActive('Declined'), isFalse);
      expect(BookingStatus.isActive('Cancelled'), isFalse);
      expect(BookingStatus.isActive('Demo Payment'), isTrue);
    });
  });

  group('BookingRecord', () {
    test('builds a short reference from the id', () {
      expect(_sample().reference, 'SN-000123');
      expect(_sample(id: '42').reference, 'SN-000042');
    });

    test('survives a JSON round trip', () {
      final original = _sample().copyWith(
        status: BookingStatus.confirmed,
        statusUpdatedAt: DateTime(2026, 12, 27, 9),
      );
      final copy = BookingRecord.fromJson(
        jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
      );
      expect(copy.id, original.id);
      expect(copy.monthlyRent, 12000);
      expect(copy.normalizedStatus, BookingStatus.confirmed);
      expect(copy.statusUpdatedAt, DateTime(2026, 12, 27, 9));
    });

    test('reads bookings saved by older versions', () {
      final legacy = {
        'id': '99',
        'hostelName': 'Old Hostel',
        'area': 'G-10',
        'roomType': 'Single',
        'monthlyRent': 15000,
        'studentName': 'Ali',
        'phoneNumber': '03000000000',
        'checkInDate': '1 Jan 2027',
        'paymentMethod': 'Cash',
        'status': 'Demo Payment',
        'createdAt': '2026-12-01T10:00:00.000',
      };
      final record = BookingRecord.fromJson(legacy);
      expect(record.normalizedStatus, BookingStatus.pending);
      expect(record.isOwnerBooking, isFalse);
    });
  });

  group('Hostel.rentFor', () {
    const hostel = Hostel(
      name: 'Test Hostel',
      area: 'G-10',
      monthlyRent: 9000,
      distanceKm: 1,
      rating: 4,
      roomTypes: {'Single', 'Double'},
      facilities: {'Wi-Fi'},
      roomPrices: {'Single': 15000, 'Double': 9000},
    );

    test('returns the price of the selected room type', () {
      expect(hostel.rentFor('Single'), 15000);
      expect(hostel.rentFor('Double'), 9000);
    });

    test('falls back to the lowest rent for an unknown room type', () {
      expect(hostel.rentFor('Family'), 9000);
    });
  });

  group('Demo hostels', () {
    test('there are four, with unique ids and no phone numbers', () {
      expect(DummyHostels.all.length, 4);
      final ids = DummyHostels.all.map((h) => h.id).toSet();
      expect(ids.length, 4);
      for (final hostel in DummyHostels.all) {
        expect(hostel.name.trim(), isNotEmpty);
        expect((hostel.contactPhone ?? '').trim(), isEmpty);
        expect(hostel.roomPrices, isNotNull);
        expect(hostel.coverAsset, isNotNull);
      }
    });

    test('cover pictures exist and cover both cities', () {
      for (final hostel in DummyHostels.all) {
        expect(File(hostel.coverAsset!).existsSync(), isTrue);
      }
      final areas = DummyHostels.all.map((h) => h.area).join(' | ');
      expect(areas, contains('Islamabad'));
      expect(areas, contains('Rawalpindi'));
    });

    test('every review belongs to a demo hostel and has a 1-5 rating', () {
      final ids = DummyHostels.all.map((h) => h.id).toSet();
      for (final entry in DummyHostels.reviews.entries) {
        expect(ids.contains(entry.key), isTrue);
        for (final review in entry.value) {
          expect(review.rating >= 1 && review.rating <= 5, isTrue);
        }
      }
    });
  });
}

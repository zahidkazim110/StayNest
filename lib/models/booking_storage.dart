import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'booking_record.dart';
import '../core/events/app_event.dart';
import '../core/events/app_events.dart';

class BookingStorage {
  static const String _storageKey = 'staynest_bookings';

  static Future<List<BookingRecord>> getBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);

    if (savedData == null || savedData.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(savedData);
    final bookings = <BookingRecord>[];
    for (final item in decoded) {
      try {
        bookings.add(
          BookingRecord.fromJson(Map<String, dynamic>.from(item as Map)),
        );
      } catch (_) {
        // Skip one damaged entry instead of losing the whole list.
      }
    }
    return bookings;
  }

  static Future<void> _write(List<BookingRecord> bookings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(bookings.map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> saveBooking(BookingRecord booking) async {
    final bookings = await getBookings();
    bookings.insert(0, booking);
    await _write(bookings);
    AppEvents.fire(AppEventName.bookingRequested, {
      'bookingId': booking.id,
      'hostel': booking.hostelName,
      'roomType': booking.roomType,
      'monthlyRent': booking.monthlyRent,
      'paymentMethod': booking.paymentMethod,
      'source': booking.ownerListingId == null ? 'sample' : 'owner',
    });
  }

  /// Changes the status of one booking and returns the updated record, or null
  /// when the booking no longer exists.
  static Future<BookingRecord?> updateStatus(String id, String status) async {
    final bookings = await getBookings();
    final index = bookings.indexWhere((item) => item.id == id);
    if (index == -1) return null;
    final updated = bookings[index].copyWith(
      status: status,
      statusUpdatedAt: DateTime.now(),
    );
    bookings[index] = updated;
    await _write(bookings);
    final name = switch (status) {
      BookingStatus.confirmed => AppEventName.bookingConfirmed,
      BookingStatus.declined => AppEventName.bookingDeclined,
      BookingStatus.cancelled => AppEventName.bookingCancelled,
      _ => null,
    };
    if (name != null) {
      AppEvents.fire(name, {'bookingId': id, 'hostel': updated.hostelName});
    }
    return updated;
  }

  /// Requests that were sent to any of the given owner listings.
  static Future<List<BookingRecord>> getOwnerBookings(
    Set<String> listingIds,
  ) async {
    final bookings = await getBookings();
    return bookings
        .where((item) =>
            item.ownerListingId != null &&
            listingIds.contains(item.ownerListingId))
        .toList();
  }
}

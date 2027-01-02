import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staynest/core/events/app_event.dart';
import 'package:staynest/core/events/app_events.dart';
import 'package:staynest/core/events/event_outbox.dart';
import 'package:staynest/models/booking_record.dart';
import 'package:staynest/models/booking_storage.dart';
import 'package:staynest/models/hostel.dart';
import 'package:staynest/models/hostel_activity_storage.dart';

class _FakeSink implements EventSink {
  _FakeSink({this.accept = true});

  bool accept;
  final List<List<AppEvent>> batches = [];

  @override
  Future<bool> deliver(List<AppEvent> batch) async {
    batches.add(batch);
    return accept;
  }
}

/// Lets the fire-and-forget writes of the outbox finish.
Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AppEvent', () {
    test('survives a round trip through JSON', () {
      final event = AppEvent(
        id: 'a-1',
        name: AppEventName.bookingRequested,
        at: DateTime.utc(2027, 1, 2, 10, 30),
        data: const {'hostel': 'Green Valley', 'monthlyRent': 17500},
      );

      final copy = AppEvent.fromJson(
        Map<String, dynamic>.from(event.toJson()),
      );

      expect(copy.id, 'a-1');
      expect(copy.name, 'booking.requested');
      expect(copy.at.toUtc(), event.at);
      expect(copy.data['monthlyRent'], 17500);
    });

    test('every event name follows object.action', () {
      final pattern = RegExp(r'^[a-z]+\.[a-z_]+$');
      for (final name in AppEventName.all) {
        expect(pattern.hasMatch(name), isTrue, reason: name);
      }
      expect(AppEventName.all.toSet().length, AppEventName.all.length);
    });
  });

  group('AppEvents', () {
    test('sends each event to live listeners', () async {
      final bus = AppEvents();
      final seen = <AppEvent>[];
      final subscription = bus.stream.listen(seen.add);

      bus.emit(AppEventName.hostelSaved, {'hostel': 'A'});
      bus.emit(AppEventName.hostelUnsaved, {'hostel': 'A'});
      await _settle();
      await subscription.cancel();

      expect(seen.map((e) => e.name), ['hostel.saved', 'hostel.unsaved']);
      expect(seen.first.data['hostel'], 'A');
      expect(seen.first.id, isNot(seen.last.id));
    });

    test('keeps events in the outbox, oldest first', () async {
      final bus = AppEvents();

      bus.emit(AppEventName.userLoggedIn);
      bus.emit(AppEventName.searchPerformed, {'query': 'wifi'});
      await _settle();

      final waiting = await bus.outbox.pending();
      expect(waiting.map((e) => e.name), ['user.logged_in', 'search.performed']);
    });

    test('the outbox keeps only the newest events', () async {
      final outbox = EventOutbox(capacity: 3);
      final bus = AppEvents(outbox: outbox);

      for (var i = 0; i < 5; i++) {
        bus.emit(AppEventName.searchPerformed, {'n': i});
      }
      await _settle();

      final waiting = await outbox.pending();
      expect(waiting.map((e) => e.data['n']), [2, 3, 4]);
    });

    test('a damaged outbox does not break new events', () async {
      SharedPreferences.setMockInitialValues({
        EventOutbox.storageKey: 'not json at all',
      });
      final bus = AppEvents();

      bus.emit(AppEventName.userLoggedOut);
      await _settle();

      expect((await bus.outbox.pending()).length, 1);
    });

    test('syncTo removes what the server accepted', () async {
      final bus = AppEvents();
      for (var i = 0; i < 5; i++) {
        bus.emit(AppEventName.hostelViewed, {'n': i});
      }
      await _settle();

      final sink = _FakeSink();
      final delivered = await bus.syncTo(sink, batchSize: 2);

      expect(delivered, 5);
      expect(sink.batches.map((b) => b.length), [2, 2, 1]);
      expect(await bus.outbox.pending(), isEmpty);
    });

    test('syncTo keeps events the server refused', () async {
      final bus = AppEvents();
      bus.emit(AppEventName.bookingRequested);
      bus.emit(AppEventName.bookingCancelled);
      await _settle();

      final delivered = await bus.syncTo(_FakeSink(accept: false));

      expect(delivered, 0);
      expect((await bus.outbox.pending()).length, 2);
    });
  });

  group('events from the app', () {
    test('saving and unsaving a hostel emit events', () async {
      final seen = <AppEvent>[];
      final subscription = AppEvents.instance.stream.listen(seen.add);
      const hostel = Hostel(
        name: 'Green Valley Girls Hostel',
        area: 'G-10, Islamabad',
        monthlyRent: 17500,
        rating: 4.5,
        distanceKm: 1.5,
        facilities: ['Wi-Fi'],
        roomTypes: ['Single'],
      );

      await HostelActivityStorage.toggleFavorite(hostel);
      await HostelActivityStorage.toggleFavorite(hostel);
      await _settle();
      await subscription.cancel();

      expect(
        seen.map((e) => e.name),
        [AppEventName.hostelSaved, AppEventName.hostelUnsaved],
      );
      expect(seen.first.data['hostel'], 'Green Valley Girls Hostel');
    });

    test('a booking request and its cancellation emit events', () async {
      final seen = <AppEvent>[];
      final subscription = AppEvents.instance.stream.listen(seen.add);
      final booking = BookingRecord(
        id: 'b1',
        hostelName: 'Green Valley Girls Hostel',
        area: 'G-10, Islamabad',
        roomType: 'Single',
        monthlyRent: 17500,
        studentName: 'Student',
        phoneNumber: '03000000000',
        checkInDate: '1 Feb 2027',
        paymentMethod: 'Cash',
        status: BookingStatus.pending,
        createdAt: DateTime(2027, 1, 2),
      );

      await BookingStorage.saveBooking(booking);
      await BookingStorage.updateStatus('b1', BookingStatus.cancelled);
      await _settle();
      await subscription.cancel();

      expect(
        seen.map((e) => e.name),
        [AppEventName.bookingRequested, AppEventName.bookingCancelled],
      );
      // Personal data never goes into an event.
      final text = seen.map((e) => e.data.toString()).join();
      expect(text.contains('03000000000'), isFalse);
      expect(text.contains('Student'), isFalse);
    });
  });
}

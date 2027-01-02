import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'app_event.dart';

/// Events waiting to be sent to the backend, kept on the phone.
///
/// While there is no backend the events only pile up here (the newest
/// [capacity] are kept). When a backend exists, an [EventSink] takes them from
/// here in batches and the delivered ones are removed.
class EventOutbox {
  EventOutbox({this.capacity = 200});

  static const String storageKey = 'staynest_event_outbox';

  final int capacity;

  // Reads and writes run one after another so two events never overwrite each
  // other.
  Future<void> _queue = Future.value();

  Future<T> _run<T>(Future<T> Function() task) {
    final result = _queue.then((_) => task());
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<List<AppEvent>> _read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return [];
    final events = <AppEvent>[];
    try {
      for (final item in jsonDecode(raw) as List<dynamic>) {
        try {
          events.add(AppEvent.fromJson(Map<String, dynamic>.from(item as Map)));
        } catch (_) {
          // Skip one damaged entry instead of losing the queue.
        }
      }
    } catch (_) {
      return [];
    }
    return events;
  }

  Future<void> _write(List<AppEvent> events) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(events.map((event) => event.toJson()).toList()),
    );
  }

  Future<void> add(AppEvent event) => _run(() async {
        final events = await _read();
        events.add(event);
        final overflow = events.length - capacity;
        await _write(overflow > 0 ? events.sublist(overflow) : events);
      });

  /// The waiting events, oldest first.
  Future<List<AppEvent>> pending() => _run(_read);

  /// Removes the events with these ids (after they were delivered).
  Future<void> remove(Iterable<String> ids) => _run(() async {
        final gone = ids.toSet();
        final events = await _read();
        await _write(events.where((e) => !gone.contains(e.id)).toList());
      });
}

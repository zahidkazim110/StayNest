import 'dart:async';

import 'app_event.dart';
import 'event_outbox.dart';

/// Where events go when the backend exists: an HTTP call, a web socket or a
/// message queue. [deliver] returns true when the server accepted the whole
/// batch; the outbox then forgets it.
abstract class EventSink {
  Future<bool> deliver(List<AppEvent> batch);
}

/// The event bus of the app.
///
/// Screens and storage classes call [emit] when something happens. Events go
/// to two places: [stream] (live listeners, such as a future web-socket
/// uploader or a badge counter) and the [outbox] (so nothing is lost while the
/// phone is offline or no backend is connected yet). [emit] never throws and
/// never waits, so an event can not break the action that caused it.
class AppEvents {
  AppEvents({EventOutbox? outbox}) : outbox = outbox ?? EventOutbox();

  /// The bus the app uses.
  static final AppEvents instance = AppEvents();

  final EventOutbox outbox;
  final StreamController<AppEvent> _controller =
      StreamController<AppEvent>.broadcast();
  int _counter = 0;

  Stream<AppEvent> get stream => _controller.stream;

  /// Same as `AppEvents.instance.emit`, shorter at the call site.
  static void fire(String name, [Map<String, Object?> data = const {}]) {
    instance.emit(name, data);
  }

  void emit(String name, [Map<String, Object?> data = const {}]) {
    try {
      final now = DateTime.now();
      _counter++;
      final event = AppEvent(
        id: '${now.microsecondsSinceEpoch}-$_counter',
        name: name,
        at: now,
        data: Map<String, Object?>.unmodifiable(data),
      );
      if (!_controller.isClosed) _controller.add(event);
      unawaited(outbox.add(event).catchError((Object _) {}));
    } catch (_) {
      // An event must never break the action that caused it.
    }
  }

  /// Sends the waiting events to [sink] in batches. Delivered events are
  /// removed; when a batch is refused, the rest stay for the next try.
  /// Returns how many events were delivered.
  Future<int> syncTo(EventSink sink, {int batchSize = 50}) async {
    var delivered = 0;
    final waiting = await outbox.pending();
    for (var start = 0; start < waiting.length; start += batchSize) {
      final end = start + batchSize < waiting.length
          ? start + batchSize
          : waiting.length;
      final batch = waiting.sublist(start, end);
      bool accepted;
      try {
        accepted = await sink.deliver(batch);
      } catch (_) {
        accepted = false;
      }
      if (!accepted) break;
      await outbox.remove(batch.map((event) => event.id));
      delivered += batch.length;
    }
    return delivered;
  }
}

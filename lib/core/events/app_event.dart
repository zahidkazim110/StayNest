/// One thing that happened in the app, in a form a backend can receive.
///
/// The name follows `object.action` (for example `booking.requested`), the
/// same way event and topic names are written for message brokers and web
/// hooks, so the future server can route on it without reading the data.
/// [data] holds small, plain values only (text, numbers, true or false) and
/// never a password, CNIC number or phone number.
class AppEvent {
  const AppEvent({
    required this.id,
    required this.name,
    required this.at,
    this.data = const {},
  });

  /// Unique on this phone; the server can use it to ignore a repeated delivery.
  final String id;
  final String name;
  final DateTime at;
  final Map<String, Object?> data;

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'at': at.toUtc().toIso8601String(),
        'data': data,
      };

  factory AppEvent.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return AppEvent(
      id: json['id'] as String,
      name: json['name'] as String,
      at: DateTime.parse(json['at'] as String),
      data: raw is Map ? Map<String, Object?>.from(raw) : const {},
    );
  }

  @override
  String toString() => 'AppEvent($name, $data)';
}

/// Every event name the app emits. Keep this list in step with the event
/// table of the project report; the backend will subscribe to these names.
class AppEventName {
  AppEventName._();

  static const String userSignedUp = 'user.signed_up';
  static const String userLoggedIn = 'user.logged_in';
  static const String userLoggedOut = 'user.logged_out';
  static const String profileSaved = 'profile.saved';

  static const String hostelViewed = 'hostel.viewed';
  static const String hostelSaved = 'hostel.saved';
  static const String hostelUnsaved = 'hostel.unsaved';
  static const String hostelMapOpened = 'hostel.map_opened';
  static const String reviewSubmitted = 'review.submitted';

  static const String searchPerformed = 'search.performed';
  static const String searchSorted = 'search.sorted';
  static const String filtersApplied = 'search.filters_applied';
  static const String agentAsked = 'agent.asked';
  static const String agentAnswered = 'agent.answered';

  static const String bookingRequested = 'booking.requested';
  static const String bookingConfirmed = 'booking.confirmed';
  static const String bookingDeclined = 'booking.declined';
  static const String bookingCancelled = 'booking.cancelled';

  static const String notificationOpened = 'notification.opened';

  static const List<String> all = [
    userSignedUp,
    userLoggedIn,
    userLoggedOut,
    profileSaved,
    hostelViewed,
    hostelSaved,
    hostelUnsaved,
    hostelMapOpened,
    reviewSubmitted,
    searchPerformed,
    searchSorted,
    filtersApplied,
    agentAsked,
    agentAnswered,
    bookingRequested,
    bookingConfirmed,
    bookingDeclined,
    bookingCancelled,
    notificationOpened,
  ];
}

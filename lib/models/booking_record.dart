/// The states a booking request moves through.
class BookingStatus {
  BookingStatus._();

  static const String pending = 'Pending';
  static const String confirmed = 'Confirmed';
  static const String declined = 'Declined';
  static const String cancelled = 'Cancelled';

  /// Bookings saved by older versions used labels such as "Demo Payment";
  /// they are treated as waiting for the owner.
  static String normalize(String raw) {
    switch (raw) {
      case confirmed:
      case declined:
      case cancelled:
        return raw;
      default:
        return pending;
    }
  }

  /// A booking that still holds (or asks for) a bed.
  static bool isActive(String raw) {
    final status = normalize(raw);
    return status == pending || status == confirmed;
  }
}

class BookingRecord {
  final String id;
  final String hostelName;
  final String area;
  final String roomType;
  final int monthlyRent;
  final String studentName;
  final String phoneNumber;
  final String checkInDate;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;

  /// Id of the owner listing that received the request. Null for the bundled
  /// sample hostels, which have no owner account on the device.
  final String? ownerListingId;

  /// Phone number of the hostel, kept so the student can call from My Bookings.
  final String? hostelPhone;

  /// Google Maps link of the hostel, kept for the Directions button.
  final String? mapsUrl;

  /// When the status last changed (confirmed, declined, cancelled).
  final DateTime? statusUpdatedAt;

  const BookingRecord({
    required this.id,
    required this.hostelName,
    required this.area,
    required this.roomType,
    required this.monthlyRent,
    required this.studentName,
    required this.phoneNumber,
    required this.checkInDate,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.ownerListingId,
    this.hostelPhone,
    this.mapsUrl,
    this.statusUpdatedAt,
  });

  /// Short reference the student can quote to the hostel.
  String get reference {
    final digits = id.replaceAll(RegExp(r'\D'), '');
    final tail = digits.length > 6 ? digits.substring(digits.length - 6) : digits;
    return 'SN-${tail.padLeft(6, '0')}';
  }

  String get normalizedStatus => BookingStatus.normalize(status);

  bool get isOwnerBooking => ownerListingId != null;

  BookingRecord copyWith({String? status, DateTime? statusUpdatedAt}) {
    return BookingRecord(
      id: id,
      hostelName: hostelName,
      area: area,
      roomType: roomType,
      monthlyRent: monthlyRent,
      studentName: studentName,
      phoneNumber: phoneNumber,
      checkInDate: checkInDate,
      paymentMethod: paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt,
      ownerListingId: ownerListingId,
      hostelPhone: hostelPhone,
      mapsUrl: mapsUrl,
      statusUpdatedAt: statusUpdatedAt ?? this.statusUpdatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'hostelName': hostelName,
    'area': area,
    'roomType': roomType,
    'monthlyRent': monthlyRent,
    'studentName': studentName,
    'phoneNumber': phoneNumber,
    'checkInDate': checkInDate,
    'paymentMethod': paymentMethod,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
    'ownerListingId': ownerListingId,
    'hostelPhone': hostelPhone,
    'mapsUrl': mapsUrl,
    'statusUpdatedAt': statusUpdatedAt?.toIso8601String(),
  };

  factory BookingRecord.fromJson(Map<String, dynamic> json) {
    return BookingRecord(
      id: json['id'] as String,
      hostelName: json['hostelName'] as String,
      area: json['area'] as String,
      roomType: json['roomType'] as String,
      monthlyRent: (json['monthlyRent'] as num).toInt(),
      studentName: json['studentName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      checkInDate: json['checkInDate'] as String,
      paymentMethod: json['paymentMethod'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      ownerListingId: json['ownerListingId'] as String?,
      hostelPhone: json['hostelPhone'] as String?,
      mapsUrl: json['mapsUrl'] as String?,
      statusUpdatedAt: json['statusUpdatedAt'] == null
          ? null
          : DateTime.tryParse(json['statusUpdatedAt'] as String),
    );
  }
}

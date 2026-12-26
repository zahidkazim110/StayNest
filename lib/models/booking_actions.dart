import 'booking_record.dart';
import 'booking_storage.dart';
import 'owner_hostel.dart';

/// Changes that a booking decision makes to the owner's listing.
class BookingActions {
  BookingActions._();

  /// Confirms a request and takes one bed of the requested room type out of the
  /// listing. Returns null on success, or a message that says why it failed.
  static Future<String?> approve(BookingRecord booking) async {
    final listingId = booking.ownerListingId;
    if (listingId == null) return 'This request is not linked to a listing.';

    final listings = await OwnerHostelStorage.getHostels();
    final index = listings.indexWhere((item) => item.id == listingId);
    if (index == -1) return 'The listing for this request no longer exists.';

    final listing = listings[index];
    final roomIndex = listing.rooms.indexWhere(
      (room) => room.roomType == booking.roomType && room.availableBeds > 0,
    );
    if (roomIndex == -1) {
      return 'No free ${booking.roomType} bed is left in this hostel.';
    }

    final rooms = [...listing.rooms];
    final room = rooms[roomIndex];
    rooms[roomIndex] = room.copyWith(availableBeds: room.availableBeds - 1);
    await OwnerHostelStorage.saveHostel(listing.copyWith(rooms: rooms));
    await BookingStorage.updateStatus(booking.id, BookingStatus.confirmed);
    return null;
  }

  /// Puts the bed of a confirmed booking back into the listing, for example
  /// when the student cancels.
  static Future<void> release(BookingRecord booking) async {
    final listingId = booking.ownerListingId;
    if (listingId == null) return;

    final listings = await OwnerHostelStorage.getHostels();
    final index = listings.indexWhere((item) => item.id == listingId);
    if (index == -1) return;

    final listing = listings[index];
    final roomIndex = listing.rooms.indexWhere(
      (room) =>
          room.roomType == booking.roomType &&
          room.availableBeds < room.capacity,
    );
    if (roomIndex == -1) return;

    final rooms = [...listing.rooms];
    final room = rooms[roomIndex];
    rooms[roomIndex] = room.copyWith(availableBeds: room.availableBeds + 1);
    await OwnerHostelStorage.saveHostel(listing.copyWith(rooms: rooms));
  }
}

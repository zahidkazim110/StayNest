class Hostel {
  /// Stable id of the listing (sample id or owner listing id), when known.
  final String? id;
  final String name;
  final String area;
  final int monthlyRent;
  final double distanceKm;
  final double rating;
  final Set<String> roomTypes;
  final Set<String> facilities;
  final String? googleMapsUrl;
  final String? contactPhone;
  final String? description;
  final int? availableBeds;
  final bool isOwnerListing;

  /// Id of the owner listing this hostel was built from (owner listings only).
  final String? ownerListingId;
  final Map<String, int>? roomPrices;
  final Map<String, int>? roomAvailability;

  /// Photo files an owner added on this device (owner listings only).
  final List<String> imagePaths;

  /// Bundled picture shown for the built-in demo hostels.
  final String? coverAsset;

  /// Extra bundled pictures (rooms) for the demo hostels.
  final List<String> galleryAssets;

  const Hostel({
    required this.name,
    required this.area,
    required this.monthlyRent,
    required this.distanceKm,
    required this.rating,
    required this.roomTypes,
    required this.facilities,
    this.id,
    this.googleMapsUrl,
    this.contactPhone,
    this.description,
    this.availableBeds,
    this.isOwnerListing = false,
    this.ownerListingId,
    this.roomPrices,
    this.roomAvailability,
    this.imagePaths = const [],
    this.coverAsset,
    this.galleryAssets = const [],
  });

  /// Monthly rent per bed for [roomType], falling back to the lowest rent.
  int rentFor(String roomType) => roomPrices?[roomType] ?? monthlyRent;

  String? operator [](String key) {
    switch (key) {
      case 'name':
        return name;
      case 'area':
        return area;
      case 'price':
        return 'PKR ${monthlyRent.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} / month';
      case 'distance':
        return distanceKm > 0 ? '${distanceKm.toStringAsFixed(1)} km away' : 'Location listed';
      case 'rating':
        return rating > 0 ? rating.toStringAsFixed(1) : 'New';
      default:
        return null;
    }
  }
}

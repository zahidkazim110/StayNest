import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/launcher.dart';
import '../../models/hostel.dart';
import '../../components/buttons/favorite_button.dart';
import '../room_selection/room_selection_screen.dart';
import '../hostel_reviews/hostel_reviews_screen.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';
import '../../core/theme/app_text.dart';
import '../../components/sheets/app_sheets.dart';
import '../../core/events/app_event.dart';
import '../../core/events/app_events.dart';

class HostelDetailsScreen extends StatelessWidget {
  final Hostel hostel;

  /// Tag of the card picture this screen grows out of (shared-element motion).
  final Object? heroTag;

  const HostelDetailsScreen({super.key, required this.hostel, this.heroTag});

  String get formattedRent {
    final value = hostel.monthlyRent.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
    return 'PKR $value';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight:
                (MediaQuery.sizeOf(context).height * 0.38).clamp(230.0, 320.0),
            pinned: true,
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: Material(
                color: Colors.white.withValues(alpha: 0.94),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.maybePop(context),
                  icon: const AppIcon(
                    AppIcons.arrowBackRounded,
                    color: AppColors.textPrimary,
                    size: AppIconSize.md,
                  ),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Material(
                  color: Colors.white.withValues(alpha: 0.94),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'More options',
                    onPressed: () => _showActions(context),
                    icon: const AppIcon(
                      AppIcons.moreVertical,
                      color: AppColors.textPrimary,
                      size: AppIconSize.md,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 12),
                child: FavoriteButton(hostel: hostel),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _Gallery(hostel: hostel, heroTag: heroTag),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(24),
              child: Container(
                height: 24,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _titleSection(),
                const SizedBox(height: 24),
                _priceSection(),
                const SizedBox(height: 25),
                _sectionHeading('About this hostel'),
                const SizedBox(height: 10),
                Text(
                  hostel.description?.trim().isNotEmpty == true
                      ? hostel.description!
                      : '${hostel.name} is a student accommodation option located in ${hostel.area}. Explore the available room types and facilities before making your booking.',
                  style: const TextStyle(
                    fontSize: AppText.body,
                    height: 1.7,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 25),
                _sectionHeading('Room Types'),
                const SizedBox(height: 13),
                _roomTypes(),
                const SizedBox(height: 25),
                _sectionHeading('Facilities & Amenities'),
                const SizedBox(height: 13),
                _facilities(),
                const SizedBox(height: 25),
                _sectionHeading('Reviews & Ratings'),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HostelReviewsScreen(hostel: hostel),
                    ),
                  ),
                  icon: const AppIcon(AppIcons.starOutlineRounded),
                  label: const Text('Read or Write Reviews'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                _sectionHeading('Location'),
                const SizedBox(height: 12),
                _locationCard(context),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _bookingBar(context),
    );
  }

  Widget _titleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hostel.name,
          style: const TextStyle(
            fontSize: AppText.headline,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const AppIcon(
              AppIcons.locationOnOutlined,
              color: AppColors.primary,
              size: AppIconSize.sm,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                hostel.area,
                style: const TextStyle(
                  fontSize: AppText.small,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            if (hostel.rating > 0)
              _infoChip(
                AppIcons.starRounded,
                hostel.rating.toStringAsFixed(1),
                AppColors.gold,
              )
            else
              _infoChip(
                AppIcons.fiberNewRounded,
                'New listing',
                AppColors.primary,
              ),
            if (!hostel.isOwnerListing) ...[
              const SizedBox(width: 10),
              _infoChip(
                AppIcons.nearMeOutlined,
                '${hostel.distanceKm.toStringAsFixed(1)} km away',
                AppColors.primary,
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _priceSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monthly Rent',
                  style: TextStyle(
                    fontSize: AppText.small,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Accommodation price',
                  style: TextStyle(
                    fontSize: AppText.small,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formattedRent,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: AppText.title,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: AppText.title,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _roomTypes() {
    if (hostel.roomTypes.isEmpty) {
      return const Text('Room information is not available.');
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: hostel.roomTypes.map((room) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIcon(
                AppIcons.bedOutlined,
                color: AppColors.primary,
                size: AppIconSize.sm,
              ),
              const SizedBox(width: 7),
              Text(
                room,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: AppText.small,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _facilities() {
    if (hostel.facilities.isEmpty) {
      return const Text('Facility information is not available.');
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: hostel.facilities.map((facility) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIcon(
                AppIcons.checkCircleOutline,
                color: AppColors.success,
                size: AppIconSize.xs,
              ),
              const SizedBox(width: 7),
              Text(
                facility,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppText.small,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _locationCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const AppIcon(
              AppIcons.locationOnRounded,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hostel Address',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppText.small,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  hostel.area,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: AppText.small,
                  ),
                ),
                if (hostel.contactPhone?.isNotEmpty == true) ...[
                  const SizedBox(height: 7),
                  Text(
                    'Hostel contact: ${hostel.contactPhone}',
                    style: const TextStyle(fontSize: AppText.small, color: AppColors.textSecondary),
                  ),
                ],
                if (hostel.availableBeds != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    '${hostel.availableBeds} beds currently available',
                    style: const TextStyle(fontSize: AppText.small, color: AppColors.success, fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        AppEvents.fire(AppEventName.hostelMapOpened, {
                          'hostel': hostel.name,
                        });
                        Launcher.openMap(
                          context,
                          url: hostel.googleMapsUrl,
                          query: '${hostel.name}, ${hostel.area}',
                        );
                      },
                      icon: const AppIcon(AppIcons.mapOutlined, size: AppIconSize.xs),
                      label: const Text('Open in Google Maps'),
                    ),
                    if (hostel.contactPhone?.isNotEmpty == true)
                      OutlinedButton.icon(
                        onPressed: () =>
                            Launcher.call(context, hostel.contactPhone),
                        icon: const AppIcon(AppIcons.phoneOutlined, size: AppIconSize.xs),
                        label: const Text('Call hostel'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, color: iconColor, size: AppIconSize.xs),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: AppText.small,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  /// The "more" sheet: the things to do with this hostel besides booking.
  void _showActions(BuildContext context) {
    showAppSheet<void>(
      context,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(
            title: hostel.name,
            subtitle: hostel.area,
            icon: AppIcons.homeWorkRounded,
          ),
          AppSheetOption(
            icon: AppIcons.mapOutlined,
            label: 'Open in Google Maps',
            description: 'See the location and get directions.',
            onTap: () {
              Navigator.pop(sheetContext);
              AppEvents.fire(AppEventName.hostelMapOpened, {
                'hostel': hostel.name,
              });
              Launcher.openMap(
                context,
                url: hostel.googleMapsUrl,
                query: '${hostel.name}, ${hostel.area}',
              );
            },
          ),
          AppSheetOption(
            icon: AppIcons.rateReviewOutlined,
            label: 'Reviews and ratings',
            description: 'Read what students say or write your own.',
            onTap: () {
              Navigator.pop(sheetContext);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HostelReviewsScreen(hostel: hostel),
                ),
              );
            },
          ),
          if (hostel.contactPhone?.isNotEmpty == true)
            AppSheetOption(
              icon: AppIcons.phoneOutlined,
              label: 'Call hostel',
              onTap: () {
                Navigator.pop(sheetContext);
                Launcher.call(context, hostel.contactPhone);
              },
            ),
          AppSheetOption(
            icon: AppIcons.bedOutlined,
            label: 'Choose a room and book',
            description: 'Pick a room type and send a request.',
            onTap: () {
              Navigator.pop(sheetContext);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RoomSelectionScreen(hostel: hostel),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _bookingBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 53,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RoomSelectionScreen(hostel: hostel),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Book Now',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppText.body),
                ),
                SizedBox(width: 9),
                AppIcon(AppIcons.arrowForwardRounded, size: AppIconSize.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


/// Swipeable pictures at the top of the details screen with dots below.
class _Gallery extends StatefulWidget {
  final Hostel hostel;
  final Object? heroTag;

  const _Gallery({required this.hostel, this.heroTag});

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final PageController _controller = PageController();
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final value = _controller.page ?? 0;
      if (value != _page) setState(() => _page = value);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Widget> _slides() {
    final hostel = widget.hostel;
    final slides = <Widget>[];
    for (final path in hostel.imagePaths) {
      slides.add(Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      ));
    }
    final assets = [
      if (hostel.coverAsset != null) hostel.coverAsset!,
      ...hostel.galleryAssets,
    ];
    for (final path in assets) {
      slides.add(Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      ));
    }
    if (slides.isEmpty) slides.add(_placeholder());
    return slides;
  }

  Widget _placeholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD7EEE8), Color(0xFF7FBFB0)],
        ),
      ),
      alignment: Alignment.center,
      child: const AppIcon(
        AppIcons.apartmentRounded,
        size: AppIconSize.xl,
        color: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final slides = _slides();
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: slides.length,
          itemBuilder: (context, index) {
            // The picture slides a little slower than the page: parallax.
            final delta = (index - _page).clamp(-1.0, 1.0);
            Widget slide = Transform.translate(
              offset: Offset(delta * -28, 0),
              child: Transform.scale(scale: 1.12, child: slides[index]),
            );
            if (index == 0 && widget.heroTag != null) {
              slide = Hero(tag: widget.heroTag!, child: slide);
            }
            return ClipRect(child: slide);
          },
        ),
        const Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x40000000), Color(0x00000000), Color(0x33000000)],
                  stops: [0, 0.35, 1],
                ),
              ),
            ),
          ),
        ),
        if (slides.length > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 38,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 6,
                    width: (_page.round() == i) ? 20 : 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: _page.round() == i ? 1 : 0.55,
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../components/app_icon.dart';
import '../../components/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../models/hostel.dart';
import '../booking/booking_screen.dart';
import '../../core/theme/app_text.dart';

/// Picture that shows what a room type looks like. These are bundled
/// illustrations, not photographs of a particular room.
String roomPictureFor(String roomType) {
  switch (roomType.toLowerCase()) {
    case 'single':
      return 'assets/images/hostels/room_single.jpg';
    case 'shared':
      return 'assets/images/hostels/room_shared.jpg';
    default:
      return 'assets/images/hostels/room_double.jpg';
  }
}

class RoomSelectionScreen extends StatefulWidget {
  final Hostel hostel;

  const RoomSelectionScreen({
    super.key,
    required this.hostel,
  });

  @override
  State<RoomSelectionScreen> createState() => _RoomSelectionScreenState();
}

class _RoomSelectionScreenState extends State<RoomSelectionScreen> {
  String? selectedRoom;

  String _money(int value) => value.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );

  @override
  Widget build(BuildContext context) {
    final rooms = widget.hostel.roomTypes.toList()..sort();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Select Your Room')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                Reveal(
                  index: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.hostel.name,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: AppText.headline,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: AppIcon(
                              AppIcons.locationOnRounded,
                              color: AppColors.primary,
                              size: AppIconSize.xs,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              widget.hostel.area,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: AppText.small,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Available Room Types',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppText.subtitle,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < rooms.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Reveal(index: i + 1, child: _roomCard(rooms[i])),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: selectedRoom == null
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookingScreen(
                                hostel: widget.hostel,
                                roomType: selectedRoom!,
                              ),
                            ),
                          );
                        },
                  child: const Text('Continue'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roomCard(String room) {
    final rent = widget.hostel.roomPrices?[room] ?? widget.hostel.monthlyRent;
    final availability = widget.hostel.roomAvailability?[room];
    final full = availability != null && availability <= 0;
    final selected = selectedRoom == room;

    final String status;
    final Color statusColor;
    final Color statusTint;
    if (availability == null) {
      status = 'Beds available';
      statusColor = AppColors.success;
      statusTint = AppColors.primaryLight;
    } else if (full) {
      status = 'Currently full';
      statusColor = AppColors.error;
      statusTint = const Color(0xFFFCECEC);
    } else if (availability <= 2) {
      status = availability == 1 ? 'Only 1 bed left' : 'Only $availability beds left';
      statusColor = const Color(0xFF9A6A12);
      statusTint = const Color(0xFFFBF1DC);
    } else {
      status = '$availability beds free';
      statusColor = AppColors.success;
      statusTint = AppColors.primaryLight;
    }

    return Semantics(
      button: true,
      selected: selected,
      enabled: !full,
      label: '$room room, PKR $rent per month, $status',
      child: Opacity(
        opacity: full ? 0.55 : 1,
        child: Pressable(
          onTap: full ? null : () => setState(() => selectedRoom = room),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryLight : AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 2 : 1,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x12172B2A),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    roomPictureFor(room),
                    width: 92,
                    height: 92,
                    fit: BoxFit.cover,
                    cacheWidth: 320,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$room Room',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: AppText.subtitle,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: 'PKR ${_money(rent)}'),
                            const TextSpan(
                              text: ' / month',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: AppText.small,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: AppText.body,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusTint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: AppText.caption,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutBack,
                  height: 28,
                  width: 28,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                      width: 2,
                    ),
                  ),
                  child: AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    child: const AppIcon(
                      AppIcons.checkRounded,
                      color: Colors.white,
                      size: AppIconSize.xs,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

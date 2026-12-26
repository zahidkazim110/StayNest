import 'package:flutter/material.dart';

import '../../components/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/launcher.dart';
import '../../models/booking_actions.dart';
import '../../models/booking_record.dart';
import '../../models/booking_storage.dart';
import '../discovery/discovery_screen.dart';
import 'booking_timeline_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  late Future<List<BookingRecord>> bookingsFuture;
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    bookingsFuture = BookingStorage.getBookings();
  }

  Future<void> refreshBookings() async {
    final next = BookingStorage.getBookings();
    setState(() {
      bookingsFuture = next;
    });
    await next;
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case BookingStatus.confirmed:
        return AppColors.success;
      case BookingStatus.declined:
        return AppColors.error;
      case BookingStatus.cancelled:
        return AppColors.textSecondary;
      default:
        return AppColors.warning;
    }
  }

  String _statusMessage(BookingRecord booking) {
    final updated = booking.statusUpdatedAt;
    switch (booking.normalizedStatus) {
      case BookingStatus.confirmed:
        return updated == null
            ? 'The hostel confirmed your bed.'
            : 'Confirmed on ${_formatDate(updated)}. Carry your CNIC on the check-in day.';
      case BookingStatus.declined:
        return 'The owner could not accept this request. You can book another room.';
      case BookingStatus.cancelled:
        return 'You cancelled this booking.';
      default:
        return booking.isOwnerBooking
            ? 'Waiting for the owner to confirm your request.'
            : 'Request saved. Call the hostel to confirm your bed.';
    }
  }

  List<BookingRecord> _applyFilter(List<BookingRecord> all) {
    switch (_filter) {
      case 'Active':
        return all.where((b) => BookingStatus.isActive(b.status)).toList();
      case 'Past':
        return all.where((b) => !BookingStatus.isActive(b.status)).toList();
      default:
        return all;
    }
  }

  Future<void> _cancel(BookingRecord booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this booking?'),
        content: Text(
          'Your ${booking.roomType} room request at ${booking.hostelName} '
          '(${booking.reference}) will be cancelled and the bed becomes '
          'available to other students.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep booking'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final wasConfirmed = booking.normalizedStatus == BookingStatus.confirmed;
    await BookingStorage.updateStatus(booking.id, BookingStatus.cancelled);
    if (wasConfirmed && booking.isOwnerBooking) {
      await BookingActions.release(booking);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking cancelled.')),
    );
    await refreshBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Bookings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Booking timeline',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const BookingTimelineScreen(),
              ),
            ),
            icon: const AppIcon(AppIcons.timelineRounded),
          ),
        ],
      ),
      body: FutureBuilder<List<BookingRecord>>(
        future: bookingsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load your bookings. Pull down to retry.'),
            );
          }

          final all = snapshot.data ?? [];
          if (all.isEmpty) return _emptyState();

          final bookings = _applyFilter(all);

          return RefreshIndicator(
            onRefresh: refreshBookings,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  runSpacing: 4,
                  children: [
                    for (final label in const ['All', 'Active', 'Past'])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: _filter == label,
                          onSelected: (_) => setState(() => _filter = label),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (bookings.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        'No bookings in this list.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                for (final booking in bookings) _bookingCard(booking),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(
              AppIcons.calendarMonthOutlined,
              size: 75,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'No bookings yet',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'When you book a room, the request and its status show up here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DiscoveryScreen()),
              ),
              child: const Text('Find a hostel'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookingCard(BookingRecord booking) {
    final status = booking.normalizedStatus;
    final color = _statusColor(status);
    final active = BookingStatus.isActive(status);
    final hasPhone = (booking.hostelPhone ?? '').trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.hostelName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Ref ${booking.reference} • requested ${_formatDate(booking.createdAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _detailRow(AppIcons.locationOnOutlined, booking.area),
          _detailRow(
            AppIcons.bedOutlined,
            '${booking.roomType} room • PKR ${_formatPrice(booking.monthlyRent)} / month',
          ),
          _detailRow(
            AppIcons.calendarTodayOutlined,
            'Check-in: ${booking.checkInDate}',
          ),
          _detailRow(AppIcons.paymentOutlined, booking.paymentMethod),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              _statusMessage(booking),
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (hasPhone)
                OutlinedButton.icon(
                  onPressed: () => Launcher.call(context, booking.hostelPhone),
                  icon: const AppIcon(AppIcons.phoneOutlined, size: 17),
                  label: const Text('Call hostel'),
                ),
              OutlinedButton.icon(
                onPressed: () => Launcher.openMap(
                  context,
                  url: booking.mapsUrl,
                  query: '${booking.hostelName}, ${booking.area}',
                ),
                icon: const AppIcon(AppIcons.mapOutlined, size: 17),
                label: const Text('Directions'),
              ),
              if (active)
                TextButton(
                  onPressed: () => _cancel(booking),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: const Text('Cancel booking'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          AppIcon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../components/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/launcher.dart';
import '../../models/booking_actions.dart';
import '../../models/booking_record.dart';
import '../../models/booking_storage.dart';
import '../../models/owner_hostel.dart';

/// Booking requests that students sent to the owner's hostels.
class OwnerBookingsScreen extends StatefulWidget {
  const OwnerBookingsScreen({super.key});

  @override
  State<OwnerBookingsScreen> createState() => _OwnerBookingsScreenState();
}

class _OwnerBookingsScreenState extends State<OwnerBookingsScreen> {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const List<String> _filters = [
    BookingStatus.pending,
    BookingStatus.confirmed,
    BookingStatus.declined,
    BookingStatus.cancelled,
  ];

  late Future<List<BookingRecord>> _future;
  String _filter = BookingStatus.pending;
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _future = _loadRequests();
  }

  Future<List<BookingRecord>> _loadRequests() async {
    final hostels = await OwnerHostelStorage.getHostels();
    final ids = hostels.map((hostel) => hostel.id).toSet();
    return BookingStorage.getOwnerBookings(ids);
  }

  Future<void> _refresh() async {
    final next = _loadRequests();
    setState(() => _future = next);
    await next;
  }

  String _formatDate(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _approve(BookingRecord booking) async {
    setState(() => _busy.add(booking.id));
    final problem = await BookingActions.approve(booking);
    if (!mounted) return;
    setState(() => _busy.remove(booking.id));
    _message(
      problem ??
          'Request approved. One ${booking.roomType} bed was taken out of your availability.',
    );
    await _refresh();
  }

  Future<void> _decline(BookingRecord booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Decline this request?'),
        content: Text(
          '${booking.studentName} will see that the ${booking.roomType} '
          'room request was declined.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Decline'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await BookingStorage.updateStatus(booking.id, BookingStatus.declined);
    if (!mounted) return;
    _message('Request declined.');
    await _refresh();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Booking Requests')),
      body: FutureBuilder<List<BookingRecord>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load requests.'));
          }

          final all = snapshot.data ?? const <BookingRecord>[];
          final shown = all
              .where((booking) => booking.normalizedStatus == _filter)
              .toList();

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final filter in _filters)
                      ChoiceChip(
                        label: Text(
                          '$filter (${all.where((b) => b.normalizedStatus == filter).length})',
                        ),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (shown.isEmpty) _emptyState(all.isEmpty),
                for (final booking in shown) _requestCard(booking),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _emptyState(bool noRequestsAtAll) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 12),
      child: Column(
        children: [
          const AppIcon(AppIcons.eventNoteRounded, size: 56),
          const SizedBox(height: 14),
          Text(
            noRequestsAtAll
                ? 'No booking requests yet'
                : 'No ${_filter.toLowerCase()} requests',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            noRequestsAtAll
                ? 'When a student books a room in one of your hostels, the request shows up here so you can approve or decline it.'
                : 'Requests with this status will appear here.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _requestCard(BookingRecord booking) {
    final status = booking.normalizedStatus;
    final color = _statusColor(status);
    final working = _busy.contains(booking.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.studentName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
          const SizedBox(height: 3),
          Text(
            'Ref ${booking.reference} • requested ${_formatDate(booking.createdAt)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          _row(AppIcons.apartmentRounded, booking.hostelName),
          _row(
            AppIcons.bedOutlined,
            '${booking.roomType} room • PKR ${_formatPrice(booking.monthlyRent)} / month',
          ),
          _row(
            AppIcons.calendarTodayOutlined,
            'Check-in: ${booking.checkInDate}',
          ),
          _row(AppIcons.paymentOutlined, '${booking.paymentMethod} (demo)'),
          _row(AppIcons.phoneOutlined, booking.phoneNumber),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                onPressed: () => Launcher.call(context, booking.phoneNumber),
                icon: const AppIcon(AppIcons.phoneOutlined, size: 17),
                label: const Text('Call student'),
              ),
              if (status == BookingStatus.pending) ...[
                ElevatedButton(
                  onPressed: working ? null : () => _approve(booking),
                  child: working
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Approve'),
                ),
                OutlinedButton(
                  onPressed: working ? null : () => _decline(booking),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                  ),
                  child: const Text('Decline'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Row(
        children: [
          AppIcon(icon, size: 17, color: AppColors.primary),
          const SizedBox(width: 9),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

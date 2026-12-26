import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../models/booking_record.dart';
import '../../models/booking_storage.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  static const String _readKey = 'staynest_demo_notification_read';
  static const String _dismissedKey = 'staynest_demo_notification_dismissed';

  static const List<_StayNestNotification> _notifications = [
    _StayNestNotification(
      id: 'welcome',
      title: 'Welcome to StayNest',
      message:
          'Your student accommodation journey starts here. Explore hostels and save the places you like.',
      time: 'Getting started',
      icon: AppIcons.wavingHandRounded,
      color: AppColors.primary,
    ),
    _StayNestNotification(
      id: 'recommendations',
      title: 'Explore hostel recommendations',
      message:
          'Set your preferred city, room type and budget to see hostel suggestions that match your needs.',
      time: 'Explore StayNest',
      icon: AppIcons.autoAwesomeRounded,
      color: AppColors.success,
    ),
    _StayNestNotification(
      id: 'profile',
      title: 'Complete your student profile',
      message:
          'Add your contact and university details so booking forms are filled in for you.',
      time: 'Profile tip',
      icon: AppIcons.personRounded,
      color: AppColors.warning,
    ),
  ];

  List<_StayNestNotification> _bookingItems = [];
  bool _enabled = true;
  Set<String> _readIds = {};
  Set<String> _dismissedIds = {};
  bool _loading = true;

  List<_StayNestNotification> get _visibleNotifications =>
      [..._bookingItems, ..._notifications]
          .where((item) => !_dismissedIds.contains(item.id))
          .toList();

  int get _unreadCount => _visibleNotifications
      .where((item) => !_readIds.contains(item.id))
      .length;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final preferences = await SharedPreferences.getInstance();
    var bookingItems = <_StayNestNotification>[];
    try {
      bookingItems = _fromBookings(await BookingStorage.getBookings());
    } catch (_) {
      // Booking updates are skipped if the bookings cannot be read.
    }
    final enabled = preferences.getBool('staynest_setting_notifications') ?? true;
    if (!mounted) return;
    setState(() {
      _enabled = enabled;
      _bookingItems = bookingItems;
      _readIds = preferences.getStringList(_readKey)?.toSet() ?? {};
      _dismissedIds =
          preferences.getStringList(_dismissedKey)?.toSet() ?? {};
      _loading = false;
    });
  }

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _dateLabel(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  /// Turns the student's real bookings into notifications, newest first.
  List<_StayNestNotification> _fromBookings(List<BookingRecord> bookings) {
    final items = <_StayNestNotification>[];
    for (final booking in bookings) {
      final status = booking.normalizedStatus;
      final changed = booking.statusUpdatedAt;
      final where = '${booking.hostelName} (${booking.roomType} room)';
      switch (status) {
        case BookingStatus.confirmed:
          items.add(_StayNestNotification(
            id: 'booking_${booking.id}_confirmed',
            title: 'Booking confirmed',
            message:
                '$where is confirmed for check-in on ${booking.checkInDate}. Reference ${booking.reference}.',
            time: _dateLabel(changed ?? booking.createdAt),
            icon: AppIcons.checkCircle,
            color: AppColors.success,
          ));
          break;
        case BookingStatus.declined:
          items.add(_StayNestNotification(
            id: 'booking_${booking.id}_declined',
            title: 'Request declined',
            message:
                'The owner could not accept your request for $where. You can look for another room.',
            time: _dateLabel(changed ?? booking.createdAt),
            icon: AppIcons.eventAvailableRounded,
            color: AppColors.error,
          ));
          break;
        case BookingStatus.cancelled:
          items.add(_StayNestNotification(
            id: 'booking_${booking.id}_cancelled',
            title: 'Booking cancelled',
            message: 'You cancelled your request for $where.',
            time: _dateLabel(changed ?? booking.createdAt),
            icon: AppIcons.eventAvailableRounded,
            color: AppColors.textSecondary,
          ));
          break;
        default:
          items.add(_StayNestNotification(
            id: 'booking_${booking.id}_pending',
            title: 'Request sent',
            message:
                'Your request for $where was sent. You will see the answer here and in My Bookings.',
            time: _dateLabel(booking.createdAt),
            icon: AppIcons.eventAvailableRounded,
            color: AppColors.warning,
          ));
      }
    }
    return items;
  }

  Future<void> _markRead(String id) async {
    final updated = {..._readIds, id};
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_readKey, updated.toList());
    if (!mounted) return;
    setState(() => _readIds = updated);
  }

  Future<void> _markAllRead() async {
    final updated = {
      ..._readIds,
      ..._visibleNotifications.map((item) => item.id),
    };
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_readKey, updated.toList());
    if (!mounted) return;
    setState(() => _readIds = updated);
  }

  Future<void> _dismiss(String id) async {
    final updated = {..._dismissedIds, id};
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_dismissedKey, updated.toList());
    if (!mounted) return;
    setState(() => _dismissedIds = updated);
  }

  Future<void> _restoreAll() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_readKey);
    await preferences.remove(_dismissedKey);
    if (!mounted) return;
    setState(() {
      _readIds = {};
      _dismissedIds = {};
    });
  }

  void _openNotification(_StayNestNotification notification) {
    _markRead(notification.id);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: AppIcon(notification.icon, color: notification.color, size: 30),
        title: Text(notification.title),
        content: Text(notification.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _visibleNotifications;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_enabled && _unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : !_enabled
              ? _turnedOffState()
              : items.isEmpty
              ? _emptyState()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const AppIcon(
                            AppIcons.notificationsActiveRounded,
                            color: AppColors.primary,
                            size: 25,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _unreadCount == 0
                                      ? 'You are all caught up'
                                      : '$_unreadCount unread notification(s)',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                const Text(
                                  'Your StayNest updates appear here.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'YOUR UPDATES',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...items.map(_notificationCard),
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton.icon(
                        onPressed: _restoreAll,
                        icon: const AppIcon(AppIcons.refreshRounded, size: 17),
                        label: const Text('Restore notifications'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Booking updates come from your bookings on this phone. Alerts from other phones need the StayNest backend.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _notificationCard(_StayNestNotification notification) {
    final isRead = _readIds.contains(notification.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isRead ? AppColors.surface : AppColors.primaryLight,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _openNotification(notification),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: notification.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: AppIcon(notification.icon, color: notification.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight:
                                  isRead ? FontWeight.w600 : FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            height: 8,
                            width: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      notification.message,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      notification.time,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Dismiss notification',
                onPressed: () => _dismiss(notification.id),
                icon: const AppIcon(
                  AppIcons.closeRounded,
                  color: AppColors.textMuted,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _turnOn() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('staynest_setting_notifications', true);
    if (!mounted) return;
    setState(() => _enabled = true);
  }

  Widget _turnedOffState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 76,
              width: 76,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const AppIcon(
                AppIcons.notificationsOffOutlined,
                color: AppColors.primary,
                size: 34,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Notifications are turned off',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'You will not see booking updates here until you turn them on.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _turnOn,
              child: const Text('Turn on notifications'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 76,
              width: 76,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const AppIcon(
                AppIcons.notificationsOffOutlined,
                color: AppColors.primary,
                size: 34,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No notifications',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'You have dismissed all notifications.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _restoreAll,
              icon: const AppIcon(AppIcons.refreshRounded),
              label: const Text('Restore notifications'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StayNestNotification {
  final String id;
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final Color color;

  const _StayNestNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.color,
  });
}

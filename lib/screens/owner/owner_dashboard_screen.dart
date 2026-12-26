import '../../components/motion/motion.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/booking_record.dart';
import '../../models/booking_storage.dart';
import '../../models/owner_hostel.dart';
import '../authentication/logout_dialog.dart';
import 'owner_analytics_screen.dart';
import 'owner_hostel_screens.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});
  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  late Future<List<OwnerHostel>> _hostelsFuture;
  late Future<int> _pendingFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _hostelsFuture = OwnerHostelStorage.getHostels();
    _pendingFuture = _pendingRequests();
  }

  Future<int> _pendingRequests() async {
    final hostels = await OwnerHostelStorage.getHostels();
    final ids = hostels.map((hostel) => hostel.id).toSet();
    final requests = await BookingStorage.getOwnerBookings(ids);
    return requests
        .where((item) => item.normalizedStatus == BookingStatus.pending)
        .length;
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Owner Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Owner profile',
            onPressed: () => _open(const OwnerProfileScreen()),
            icon: const AppIcon(AppIcons.accountCircleOutlined, color: AppColors.primary),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: () => confirmAndLogout(context),
            icon: const AppIcon(AppIcons.logoutRounded, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<List<OwnerHostel>>(
        future: _hostelsFuture,
        builder: (context, snapshot) {
          final hostels = snapshot.data ?? const <OwnerHostel>[];
          final rooms = hostels.fold<int>(0, (sum, h) => sum + h.rooms.length);
          final beds = hostels.fold<int>(0, (sum, h) =>
            sum + h.rooms.fold<int>(0, (roomSum, r) => roomSum + r.capacity));
          final available = hostels.fold<int>(0, (sum, h) =>
            sum + h.rooms.fold<int>(0, (roomSum, r) => roomSum + r.availableBeds));
          final occupied = beds - available;

          return RefreshIndicator(
            onRefresh: () async => setState(_load),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                const Text('Welcome back!', style: TextStyle(
                  fontSize: 25, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                const Text('Your property management workspace',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryDark, AppColors.primary],
                      begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(20)),
                  child: Row(children: [
                    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Your properties', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      SizedBox(height: 6),
                      Text('Manage your hostels\nfrom one place',
                        style: TextStyle(color: Colors.white, fontSize: 19, height: 1.25, fontWeight: FontWeight.bold)),
                    ])),
                    Container(padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .15), shape: BoxShape.circle),
                      child: const AppIcon(AppIcons.apartmentRounded, size: 31, color: Colors.white)),
                  ]),
                ),
                const SizedBox(height: 23),
                const _SectionTitle('Property overview'),
                const SizedBox(height: 12),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(padding: EdgeInsets.all(25), child: Center(child: CircularProgressIndicator()))
                else
                  GridView(
                    shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: context.cardColumns * 2,
                      crossAxisSpacing: 11, mainAxisSpacing: 11, mainAxisExtent: 80 + 62 * MediaQuery.textScalerOf(context).scale(1),
                    ),
                    children: [
                      _StatCard(title: 'My hostels', value: hostels.length.toString(), icon: AppIcons.apartmentRounded),
                      _StatCard(title: 'Rooms listed', value: rooms.toString(), icon: AppIcons.meetingRoomRounded),
                      _StatCard(title: 'Occupied beds', value: occupied.toString(), icon: AppIcons.peopleAltRounded),
                      _StatCard(title: 'Available beds', value: available.toString(), icon: AppIcons.bedOutlined),
                    ],
                  ),
                const SizedBox(height: 24),
                const _SectionTitle('Quick actions'),
                const SizedBox(height: 11),
                _ActionTile(
                  icon: AppIcons.addHomeWorkRounded, title: 'Add New Hostel',
                  subtitle: 'Create a listing with Google Maps location',
                  onTap: () => _open(const AddHostelScreen()), prominent: true),
                _ActionTile(
                  icon: AppIcons.apartmentRounded, title: 'My Hostels',
                  subtitle: 'View, update and manage your listings',
                  onTap: () => _open(const OwnerHostelsScreen())),
                _ActionTile(
                  icon: AppIcons.meetingRoomRounded, title: 'Manage Rooms',
                  subtitle: 'Set room types, rent and bed availability',
                  onTap: () => _open(const OwnerHostelsScreen())),
                FutureBuilder<int>(
                  future: _pendingFuture,
                  builder: (context, pending) {
                    final count = pending.data ?? 0;
                    return _ActionTile(
                      icon: AppIcons.eventAvailableRounded, title: 'Booking Requests',
                      subtitle: count == 0
                          ? 'Review incoming student requests'
                          : '$count request${count == 1 ? '' : 's'} waiting for your decision',
                      onTap: () => _open(const OwnerBookingsScreen()));
                  }),
                _ActionTile(
                  icon: AppIcons.analyticsOutlined, title: 'Hostel Analytics',
                  subtitle: 'View occupancy and performance insights',
                  onTap: () => _open(const OwnerAnalyticsScreen())),
                _ActionTile(
                  icon: AppIcons.personOutlineRounded, title: 'Owner Profile',
                  subtitle: 'Update your contact information',
                  onTap: () => _open(const OwnerProfileScreen())),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(15)),
                  child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    AppIcon(AppIcons.infoOutlineRounded, color: AppColors.primary, size: 19),
                    SizedBox(width: 9),
                    Expanded(child: Text(
                      'Your listings, room availability and booking requests are saved on this device. Students using this phone can see your hostels and send requests; sharing them with other phones needs the StayNest backend.',
                      style: TextStyle(fontSize: 12, height: 1.45, color: AppColors.textSecondary))),
                  ]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary));
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  const _StatCard({required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    const valueStyle = TextStyle(
      fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.6,
      color: AppColors.textPrimary);
    final number = int.tryParse(value);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x12087F75), blurRadius: 18, offset: Offset(0, 8)),
        ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          height: 36, width: 36,
          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
          child: AppIcon(icon, color: AppColors.primary, size: 20)),
        const SizedBox(height: 10),
        if (number == null)
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: valueStyle)
        else
          CountUp(value: number, style: valueStyle),
        Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ]),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool prominent;
  const _ActionTile({required this.icon, required this.title, required this.subtitle,
    required this.onTap, this.prominent = false});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
    color: prominent ? AppColors.primaryLight : Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(color: AppColors.border)),
    child: ListTile(
      onTap: onTap,
      leading: AppIcon(icon, color: AppColors.primary, size: 25),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const AppIcon(AppIcons.arrowForwardIosRounded, size: 14, color: AppColors.textSecondary),
    ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../components/cards/hostel_card.dart';
import '../../components/cards/hostel_card_skeleton.dart';
import '../../components/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/hostel.dart';
import '../../models/hostel_catalog.dart';
import '../agent/hostel_agent_screen.dart';
import '../ai_recommendation/ai_recommendation_screen.dart';
import '../discovery/discovery_screen.dart';
import '../hostel_comparison/hostel_comparison_screen.dart';
import '../hostel_details/hostel_details_screen.dart';
import '../notifications/notification_center_screen.dart';
import '../profile/student_profile_screen.dart';
import '../saved_hostels/saved_hostels_screen.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';
import '../../core/theme/app_text.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCity = 'Islamabad';
  String selectedRoom = 'All';
  final searchController = TextEditingController();

  /// How many hostels the home page lists before "Explore all".
  static const int _featuredCount = 6;

  List<Hostel> hostels = [];
  bool _loadingHostels = true;

  @override
  void initState() {
    super.initState();
    _loadHostels();
    _loadSettings();
  }

  /// Home shortcuts can be switched off from Profile > Settings.
  bool showTools = true;

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('staynest_setting_tips') ?? true;
    if (!mounted) return;
    setState(() => showTools = enabled);
  }

  Future<void> _loadHostels() async {
    final loaded = await HostelCatalog.load();
    if (!mounted) return;
    setState(() {
      hostels = loaded;
      _loadingHostels = false;
    });
  }

  double _score(Hostel hostel) {
    final base = hostel.rating > 0 ? hostel.rating : 4.0;
    return base - 0.08 * hostel.distanceKm;
  }

  List<Hostel> get filteredHostels {
    return hostels.where((hostel) {
      final cityMatch = hostel.area.toLowerCase().contains(
        selectedCity.toLowerCase(),
      );
      final roomMatch =
          selectedRoom == 'All' || hostel.roomTypes.contains(selectedRoom);
      final query = searchController.text.trim().toLowerCase();
      final searchMatch =
          query.isEmpty ||
          hostel.name.toLowerCase().contains(query) ||
          hostel.area.toLowerCase().contains(query);
      return cityMatch && roomMatch && searchMatch;
    }).toList()
      ..sort((a, b) => _score(b).compareTo(_score(a)));
  }

  List<Hostel> get featuredHostels =>
      filteredHostels.take(_featuredCount).toList();

  void openDiscovery() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DiscoveryScreen()),
    );
  }

  void openSavedHostels() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SavedHostelsScreen()),
    );
  }

  void openAiRecommendations() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AIRecommendationScreen(hostels: hostels),
      ),
    );
  }

  void openAiAssistant() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HostelAgentScreen(hostels: hostels)),
    );
  }

  void openComparison() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HostelComparisonScreen(hostels: hostels),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = featuredHostels;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Reveal(index: 0, child: _header()),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: Reveal(index: 1, child: _hero()),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Reveal(index: 2, child: _searchBar()),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 27, 20, 0),
                child: Reveal(index: 3, child: _citySection()),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 25, 20, 0),
                child: Reveal(index: 4, child: _roomSection()),
              ),
            ),
            if (showTools)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 27, 20, 0),
                  child: Reveal(index: 5, child: _toolsSection()),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 15),
                child: _sectionHeading(
                  'Recommended for you',
                  subtitle: 'Explore places that could feel like home.',
                  trailing: 'Explore all',
                  onTrailingTap: openDiscovery,
                ),
              ),
            ),
            if (_loadingHostels)
              const SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      HostelCardSkeleton(),
                      SizedBox(height: 16),
                      HostelCardSkeleton(),
                    ],
                  ),
                ),
              )
            else if (results.isEmpty)
              SliverToBoxAdapter(child: _emptyState())
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: adaptiveRows(
                    columns: context.cardColumns,
                    itemCount: results.length,
                    gap: 16,
                    itemBuilder: (context, index) {
                    final hostel = results[index];
                    return Reveal(
                      index: index,
                      child: HostelCard(
                      name: hostel.name,
                      location: hostel.area,
                      price: 'PKR ${_formatPrice(hostel.monthlyRent)} / mo',
                      rating: hostel.rating,
                      imageUrl: '',
                      imagePath: hostel.imagePaths.isEmpty
                          ? null
                          : hostel.imagePaths.first,
                      assetPath: hostel.coverAsset,
                      heroTag: 'home-${hostel.id ?? hostel.name}',
                      distanceKm: hostel.distanceKm,
                      availableBeds: hostel.availableBeds,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HostelDetailsScreen(
                              hostel: hostel,
                              heroTag: 'home-${hostel.id ?? hostel.name}',
                            ),
                          ),
                        );
                        if (mounted) _loadHostels();
                      },
                    ),
                    );
                  }),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                child: _bottomDiscoveryCard(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.20),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const AppIcon(
            AppIcons.homeWorkRounded,
            color: Colors.white,
            size: AppIconSize.md,
          ),
        ),
        const SizedBox(width: 11),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'StayNest',
                style: TextStyle(
                  fontSize: AppText.title,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Your student living partner',
                style: TextStyle(
                  fontSize: AppText.small,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        _headerAction(
          icon: AppIcons.notificationsNoneRounded,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const NotificationCenterScreen(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _headerAction(
          icon: AppIcons.personOutlineRounded,
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StudentProfileScreen()),
            );
            if (mounted) _loadSettings();
          },
        ),
      ],
    );
  }

  Widget _headerAction({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 43,
          width: 43,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: AppIcon(icon, color: AppColors.textPrimary, size: AppIconSize.sm),
        ),
      ),
    );
  }

  Widget _hero() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B6F66), Color(0xFF0B3B36)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33087F75),
            blurRadius: 26,
            offset: Offset(0, 14),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      // The picture sits beside the words, never behind them.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 11,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 0, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Find a place to call home.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: AppText.display,
                        height: 1.14,
                        letterSpacing: -0.7,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Discover student hostels around your campus.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.86),
                        fontSize: AppText.small,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Pressable(
                      onTap: openDiscovery,
                      child: Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Explore hostels',
                                maxLines: 1,
                                style: TextStyle(
                                  color: AppColors.primaryDark,
                                  fontSize: AppText.small,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 6),
                              AppIcon(
                                AppIcons.arrowForwardRounded,
                                size: AppIconSize.xs,
                                color: AppColors.primaryDark,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 8,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/hostels/cover_university_living.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  cacheWidth: 500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 4, 7, 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14172B2A),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const AppIcon(AppIcons.searchRounded, color: AppColors.primary, size: AppIconSize.md),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search by hostel or location',
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
          Material(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: openDiscovery,
              borderRadius: BorderRadius.circular(12),
              child: const SizedBox(
                height: 42,
                width: 42,
                child: AppIcon(AppIcons.tuneRounded, color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _citySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Choose your city'),
        const SizedBox(height: 13),
        Row(
          children: [
            _cityChip('Islamabad'),
            const SizedBox(width: 10),
            _cityChip('Rawalpindi'),
          ],
        ),
      ],
    );
  }

  Widget _cityChip(String city) {
    final selected = selectedCity == city;
    return Expanded(
      child: Pressable(
        onTap: () => setState(() => selectedCity = city),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x40087F75),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ]
                : const [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(
                AppIcons.locationOnOutlined,
                size: AppIconSize.xs,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  city,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontSize: AppText.small,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roomSection() {
    const categories = [
      ('All', AppIcons.gridViewRounded),
      ('Single', AppIcons.personOutlineRounded),
      ('Double', AppIcons.peopleOutlineRounded),
      ('Shared', AppIcons.groups2Outlined),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('What room suits you?'),
        const SizedBox(height: 13),
        Row(
          children: categories.map((category) {
            final selected = selectedRoom == category.$1;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 7),
                child: Pressable(
                  onTap: () => setState(() => selectedRoom = category.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      vertical: 13,
                      horizontal: 3,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primaryLight
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                        width: selected ? 1.4 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        AppIcon(category.$2, color: AppColors.primary, size: AppIconSize.sm),
                        const SizedBox(height: 7),
                        Text(
                          category.$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: AppText.small,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _toolsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          'Make your search easier',
          subtitle: 'Helpful tools for finding the right stay.',
        ),
        const SizedBox(height: 13),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _toolCard(
                icon: AppIcons.autoAwesomeRounded,
                title: 'Hostel agent',
                subtitle: 'Ask in your own words',
                onTap: openAiAssistant,
                accent: const Color(0xFF4D9C8D),
                tint: const Color(0xFFE1F3EF),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: _toolCard(
                icon: AppIcons.favoriteRounded,
                title: 'Saved',
                subtitle: 'Your shortlist',
                onTap: openSavedHostels,
                accent: const Color(0xFFE05C78),
                tint: const Color(0xFFFFEEF2),
              ),
            ),
          ],
        ),
        ),
        const SizedBox(height: 11),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _toolCard(
                icon: AppIcons.tuneRounded,
                title: 'Guided search',
                subtitle: 'Pick filters, agent finds',
                onTap: openAiRecommendations,
                accent: const Color(0xFF087F75),
                tint: const Color(0xFFE1F3EF),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: _toolCard(
                icon: AppIcons.compareArrowsRounded,
                title: 'Compare',
                subtitle: 'Check your options',
                onTap: openComparison,
                accent: AppColors.primary,
                tint: AppColors.primaryLight,
              ),
            ),
          ],
        ),
        ),
      ],
    );
  }

  Widget _toolCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color accent,
    required Color tint,
  }) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F172B2A),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: AppIcon(icon, color: accent, size: AppIconSize.sm),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppText.body,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppText.small,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeading(
    String title, {
    String? subtitle,
    String? trailing,
    VoidCallback? onTrailingTap,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppText.subtitle,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppText.small,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null)
          TextButton(
            onPressed: onTrailingTap,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              trailing,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: AppText.small,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          children: [
            AppIcon(
              AppIcons.searchOffRounded,
              color: AppColors.textMuted,
              size: AppIconSize.lg,
            ),
            SizedBox(height: 10),
            Text(
              'No hostels found',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: AppText.body,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Try another city, room type or search term.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppText.small,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomDiscoveryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const AppIcon(
              AppIcons.travelExploreRounded,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Still exploring?',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppText.small,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'See more available hostel options.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppText.small,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filled(
            onPressed: openDiscovery,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            icon: const AppIcon(AppIcons.arrowForwardRounded, size: AppIconSize.sm),
          ),
        ],
      ),
    );
  }

  String _formatPrice(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1] ?? ''},',
    );
  }
}

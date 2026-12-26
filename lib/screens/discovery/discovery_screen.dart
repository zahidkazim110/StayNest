import 'package:flutter/material.dart';

import '../../components/app_icon.dart';
import '../../components/buttons/favorite_button.dart';
import '../../components/cards/hostel_card.dart';
import '../../core/theme/app_colors.dart';
import '../../components/cards/hostel_card_skeleton.dart';
import '../../components/motion/motion.dart';
import '../../core/utils/responsive.dart';
import '../../core/theme/app_icons.dart';
import '../../models/hostel.dart';
import '../../models/hostel_activity_storage.dart';
import '../../models/hostel_catalog.dart';
import '../hostel_details/hostel_details_screen.dart';

/// Browse every hostel: pick a city, search, filter and sort.
class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  static const double _minBudget = 5000;
  static const double _maxBudget = 50000;
  static const List<String> _cities = ['Islamabad', 'Rawalpindi'];
  static const List<String> _sortOptions = [
    'Recommended',
    'Lowest price',
    'Highest rating',
    'Nearest',
  ];
  static const List<String> _roomTypeOptions = [
    'Any',
    'Single',
    'Double',
    'Triple',
    'Shared',
    'Family',
  ];
  static const List<String> _facilityOptions = [
    'Wi-Fi',
    'Air Conditioning',
    'Mess',
    'Laundry',
    'Generator backup',
    'CCTV security',
    'Study room',
    'Heating',
    'Attached bathroom',
    'Parking',
  ];

  final TextEditingController _searchController = TextEditingController();

  List<Hostel> _hostels = [];
  bool _loading = true;

  String _city = 'Islamabad';
  String _sortBy = 'Recommended';
  String _roomType = 'Any';
  RangeValues _budget = const RangeValues(_minBudget, _maxBudget);
  final Set<String> _facilities = {};
  bool _onlyAvailable = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final loaded = await HostelCatalog.load();
    if (!mounted) return;
    setState(() {
      _hostels = loaded;
      _loading = false;
    });
  }

  int get _activeFilterCount {
    var count = 0;
    if (_budget.start > _minBudget || _budget.end < _maxBudget) count++;
    if (_roomType != 'Any') count++;
    if (_facilities.isNotEmpty) count++;
    if (_onlyAvailable) count++;
    return count;
  }

  bool get _hasAnyRefinement =>
      _activeFilterCount > 0 || _searchController.text.trim().isNotEmpty;

  double _score(Hostel hostel) {
    final base = hostel.rating > 0 ? hostel.rating : 4.0;
    return base - 0.08 * hostel.distanceKm;
  }

  List<Hostel> get _results {
    final query = _searchController.text.trim().toLowerCase();
    final list = _hostels.where((hostel) {
      if (!hostel.area.toLowerCase().contains(_city.toLowerCase())) {
        return false;
      }
      if (hostel.monthlyRent < _budget.start ||
          hostel.monthlyRent > _budget.end) {
        return false;
      }
      if (_roomType != 'Any' && !hostel.roomTypes.contains(_roomType)) {
        return false;
      }
      if (_facilities.isNotEmpty &&
          !_facilities.every(hostel.facilities.contains)) {
        return false;
      }
      if (_onlyAvailable && (hostel.availableBeds ?? 1) <= 0) return false;
      if (query.isNotEmpty) {
        final inName = hostel.name.toLowerCase().contains(query);
        final inArea = hostel.area.toLowerCase().contains(query);
        final inFacility = hostel.facilities
            .any((facility) => facility.toLowerCase().contains(query));
        if (!inName && !inArea && !inFacility) return false;
      }
      return true;
    }).toList();

    switch (_sortBy) {
      case 'Lowest price':
        list.sort((a, b) => a.monthlyRent.compareTo(b.monthlyRent));
        break;
      case 'Highest rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'Nearest':
        // Hostels without a known distance (new owner listings) go last.
        list.sort((a, b) {
          final da = a.distanceKm > 0 ? a.distanceKm : 999.0;
          final db = b.distanceKm > 0 ? b.distanceKm : 999.0;
          return da.compareTo(db);
        });
        break;
      default:
        list.sort((a, b) => _score(b).compareTo(_score(a)));
    }
    return list;
  }

  void _clearRefinements() {
    setState(() {
      _searchController.clear();
      _budget = const RangeValues(_minBudget, _maxBudget);
      _roomType = 'Any';
      _facilities.clear();
      _onlyAvailable = false;
    });
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
  }

  List<String> _cardFacilities(Hostel hostel) {
    const priority = ['Wi-Fi', 'Air Conditioning', 'Mess', 'Laundry'];
    final first = priority.where(hostel.facilities.contains).toList();
    final rest = hostel.facilities.where((f) => !priority.contains(f)).toList()
      ..sort();
    return [...first, ...rest];
  }

  Future<void> _openHostel(Hostel hostel) async {
    await HostelActivityStorage.addRecentlyViewed(hostel);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HostelDetailsScreen(
          hostel: hostel,
          heroTag: 'disc-${hostel.id ?? hostel.name}',
        ),
      ),
    );
    // A booking made from the details screen changes the free beds.
    if (mounted) _load();
  }

  void _showFilters() {
    var budget = _budget;
    var roomType = _roomType;
    var onlyAvailable = _onlyAvailable;
    final facilities = {..._facilities};

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          height: 4,
                          width: 40,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Filters',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setSheet(() {
                                budget =
                                    const RangeValues(_minBudget, _maxBudget);
                                roomType = 'Any';
                                onlyAvailable = false;
                                facilities.clear();
                              });
                            },
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _sheetHeading('Monthly rent per bed'),
                      Text(
                        'PKR ${_formatPrice(budget.start.round())} to '
                        'PKR ${_formatPrice(budget.end.round())}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      RangeSlider(
                        values: budget,
                        min: _minBudget,
                        max: _maxBudget,
                        divisions: 45,
                        onChanged: (value) => setSheet(() => budget = value),
                      ),
                      const SizedBox(height: 8),
                      _sheetHeading('Room type'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: _roomTypeOptions
                            .map(
                              (type) => ChoiceChip(
                                label: Text(type),
                                selected: roomType == type,
                                onSelected: (_) =>
                                    setSheet(() => roomType = type),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      _sheetHeading('Facilities'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: _facilityOptions
                            .map(
                              (facility) => FilterChip(
                                label: Text(facility),
                                selected: facilities.contains(facility),
                                onSelected: (selected) => setSheet(() {
                                  if (selected) {
                                    facilities.add(facility);
                                  } else {
                                    facilities.remove(facility);
                                  }
                                }),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Only hostels with free beds'),
                        value: onlyAvailable,
                        onChanged: (value) =>
                            setSheet(() => onlyAvailable = value),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _budget = budget;
                              _roomType = roomType;
                              _onlyAvailable = onlyAvailable;
                              _facilities
                                ..clear()
                                ..addAll(facilities);
                            });
                            Navigator.pop(sheetContext);
                          },
                          child: const Text('Show results'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetHeading(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _loading ? const <Hostel>[] : _results;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Find a hostel')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by hostel, area or facility',
                prefixIcon: const AppIcon(
                  AppIcons.searchRounded,
                  color: AppColors.textSecondary,
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const AppIcon(AppIcons.closeRounded, size: 18),
                      ),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Wrap(
              runSpacing: 4,
              children: [
                for (final city in _cities)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(city),
                      showCheckmark: false,
                      selected: _city == city,
                      onSelected: (_) => setState(() => _city = city),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 12, 0),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    _loading
                        ? 'Loading hostels...'
                        : '${results.length} hostel${results.length == 1 ? '' : 's'} in $_city',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                PopupMenuButton<String>(
                  tooltip: 'Sort hostels',
                  initialValue: _sortBy,
                  onSelected: (value) => setState(() => _sortBy = value),
                  itemBuilder: (context) => _sortOptions
                      .map(
                        (option) => PopupMenuItem<String>(
                          value: option,
                          child: Text(option),
                        ),
                      )
                      .toList(),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _sortBy,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const AppIcon(
                          AppIcons.dropdown,
                          size: 14,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _showFilters,
                  icon: const AppIcon(AppIcons.tuneRounded, size: 18),
                  label: Text(
                    _activeFilterCount == 0
                        ? 'Filters'
                        : 'Filters ($_activeFilterCount)',
                  ),
                ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? ListView(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: const [
                      HostelCardSkeleton(),
                      SizedBox(height: 16),
                      HostelCardSkeleton(),
                    ],
                  )
                : results.isEmpty
                    ? _emptyState()
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.custom(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                          childrenDelegate: adaptiveRows(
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
                                price:
                                    'PKR ${_formatPrice(hostel.monthlyRent)} / mo',
                                rating: hostel.rating,
                                imageUrl: '',
                                imagePath: hostel.imagePaths.isEmpty
                                    ? null
                                    : hostel.imagePaths.first,
                                assetPath: hostel.coverAsset,
                                heroTag: 'disc-${hostel.id ?? hostel.name}',
                                distanceKm: hostel.distanceKm,
                                availableBeds: hostel.availableBeds,
                                facilities: _cardFacilities(hostel),
                                topRight: FavoriteButton(hostel: hostel),
                                onTap: () => _openHostel(hostel),
                              ),
                            );
                          },
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppIcon(AppIcons.searchRounded, size: 54),
            const SizedBox(height: 14),
            const Text(
              'No hostels match',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _hasAnyRefinement
                  ? 'Try a wider budget, another room type or fewer facilities.'
                  : 'There are no hostels listed in $_city yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (_hasAnyRefinement) ...[
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: _clearRefinements,
                child: const Text('Clear search and filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

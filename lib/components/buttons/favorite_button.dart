import 'package:flutter/material.dart';

import '../../models/hostel.dart';
import '../../models/hostel_activity_storage.dart';
import '../../core/theme/app_icons.dart';
import '../app_icon.dart';
import '../motion/motion.dart';

class FavoriteButton extends StatefulWidget {
  final Hostel hostel;
  final double size;

  const FavoriteButton({
    super.key,
    required this.hostel,
    this.size = AppIconSize.md,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool _isFavorite = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final status = await HostelActivityStorage.isFavorite(widget.hostel);

    if (!mounted) return;

    setState(() {
      _isFavorite = status;
      _loading = false;
    });
  }

  Future<void> _toggle() async {
    if (_loading) return;

    setState(() => _loading = true);

    try {
      await HostelActivityStorage.toggleFavorite(widget.hostel);

      if (!mounted) return;

      setState(() {
        _isFavorite = !_isFavorite;
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite
                ? 'Added to Favorites'
                : 'Removed from Favorites',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      child: InkResponse(
        onTap: _toggle,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: _isFavorite ? 'Remove Favorite' : 'Add Favorite',
          child: SizedBox(
            height: 40,
            width: 40,
            child: Center(
              child: HeartPop(
                active: _isFavorite,
                builder: (active) => AppIcon(
                  active ? AppIcons.favorite : AppIcons.favoriteBorder,
                  color: active ? const Color(0xFFE5484D) : Colors.black54,
                  size: widget.size,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

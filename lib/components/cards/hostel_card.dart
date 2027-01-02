import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../app_icon.dart';
import '../motion/motion.dart';
import '../../core/theme/app_text.dart';

/// A hostel in a list: a big picture, the essentials and one clear tap target.
class HostelCard extends StatelessWidget {
  final String name;
  final String location;
  final String price;
  final double rating;
  final String imageUrl;
  final VoidCallback onTap;

  /// Photo file an owner added on this device. Shown instead of [imageUrl].
  final String? imagePath;

  /// Picture bundled with the app (the demo hostels).
  final String? assetPath;
  final double distanceKm;
  final int? availableBeds;
  final List<String> facilities;

  /// Shared-element tag so the picture flies into the details screen.
  final Object? heroTag;

  /// Control drawn over the top-right corner of the picture (favourite heart).
  final Widget? topRight;

  const HostelCard({
    super.key,
    required this.name,
    required this.location,
    required this.price,
    required this.rating,
    required this.imageUrl,
    required this.onTap,
    this.imagePath,
    this.assetPath,
    this.distanceKm = 0,
    this.availableBeds,
    this.facilities = const [],
    this.heroTag,
    this.topRight,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return Pressable(
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: radius,
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A0B3B36),
              blurRadius: 28,
              spreadRadius: -6,
              offset: Offset(0, 14),
            ),
            BoxShadow(
              color: Color(0x0D0B3B36),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            button: true,
            excludeSemantics: true,
            onTap: onTap,
            label:
                '$name, $location, $price, rated ${rating.toStringAsFixed(1)} out of 5',
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _picture(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    child: _body(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _picture() {
    final Widget image = _image();
    return SizedBox(
      height: 192,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          heroTag == null ? image : Hero(tag: heroTag!, child: image),
          // Soft scrim so the chips read on any picture.
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x33000000),
                      Color(0x00000000),
                      Color(0x00000000),
                      Color(0x59000000),
                    ],
                    stops: [0, 0.3, 0.6, 1],
                  ),
                ),
              ),
            ),
          ),
          Positioned(left: 12, top: 12, child: _availabilityChip()),
          if (topRight != null) Positioned(right: 10, top: 10, child: topRight!),
          Positioned(left: 12, bottom: 12, child: _ratingBadge()),
          if (distanceKm > 0)
            Positioned(right: 12, bottom: 12, child: _distanceChip()),
        ],
      ),
    );
  }

  Widget _image() {
    if (imagePath != null && imagePath!.isNotEmpty) {
      return Image.file(
        File(imagePath!),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _imagePlaceholder(),
      );
    }
    if (assetPath != null && assetPath!.isNotEmpty) {
      return Image.asset(
        assetPath!,
        fit: BoxFit.cover,
        cacheWidth: 900,
        errorBuilder: (context, error, stackTrace) => _imagePlaceholder(),
      );
    }
    if (imageUrl.trim().isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _imagePlaceholder(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Shimmer(height: 192, radius: 0);
        },
      );
    }
    return _imagePlaceholder();
  }

  Widget _body() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: AppText.subtitle,
            height: 1.25,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const AppIcon(
              AppIcons.locationOnOutlined,
              size: AppIconSize.xs,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                location,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppText.small,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        if (facilities.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in facilities.take(2)) _facilityChip(item),
              if (facilities.length > 2)
                _facilityChip('+${facilities.length - 2}'),
            ],
          ),
        ],
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  price,
                  maxLines: 1,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: AppText.title,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              height: 40,
              width: 40,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const AppIcon(
                AppIcons.arrowForwardRounded,
                color: Colors.white,
                size: AppIconSize.sm,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _availabilityChip() {
    final beds = availableBeds;
    if (beds == null) return const SizedBox.shrink();
    final full = beds == 0;
    final low = !full && beds <= 3;
    final color = full
        ? AppColors.error
        : low
            ? const Color(0xFFB7791F)
            : AppColors.success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 8,
            width: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            full
                ? 'Full'
                : low
                    ? 'Only $beds left'
                    : '$beds beds free',
            style: TextStyle(
              color: color,
              fontSize: AppText.small,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _distanceChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${distanceKm.toStringAsFixed(1)} km from campus',
        style: const TextStyle(
          color: Colors.white,
          fontSize: AppText.small,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _facilityChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: AppText.small,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _ratingBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(AppIcons.starRounded, color: AppColors.gold, size: AppIconSize.xs),
          const SizedBox(width: 4),
          Text(
            rating > 0 ? rating.toStringAsFixed(1) : 'New',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppText.small,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD7EEE8), Color(0xFFA9D6CB), Color(0xFF7FBFB0)],
        ),
      ),
      child: Center(
        child: Container(
          height: 64,
          width: 64,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.6),
            shape: BoxShape.circle,
          ),
          child: const AppIcon(
            AppIcons.apartmentRounded,
            color: AppColors.primary,
            size: AppIconSize.lg,
          ),
        ),
      ),
    );
  }
}

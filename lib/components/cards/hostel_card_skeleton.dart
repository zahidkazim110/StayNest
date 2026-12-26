import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../motion/motion.dart';

/// Grey placeholder in the shape of a [HostelCard], shown while the list loads.
class HostelCardSkeleton extends StatelessWidget {
  const HostelCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Shimmer(height: 192, radius: 0),
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Shimmer(width: 190, height: 18),
                SizedBox(height: 10),
                Shimmer(width: 120, height: 13),
                SizedBox(height: 16),
                Row(
                  children: [
                    Shimmer(width: 62, height: 28, radius: 10),
                    SizedBox(width: 8),
                    Shimmer(width: 96, height: 28, radius: 10),
                  ],
                ),
                SizedBox(height: 16),
                Shimmer(width: 110, height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

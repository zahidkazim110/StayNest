import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../app_icon.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_icons.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isBusy;
  final IconData? icon;
  final double height;

  /// Stable id for UI automation (maps to resource-id on Android).
  final String? semanticsId;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isBusy = false,
    this.icon,
    this.height = 54,
    this.semanticsId,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = isLoading || isBusy;

    return Semantics(identifier: semanticsId, child: SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: disabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          // Keep the busy state looking like an active button, not greyed out.
          disabledBackgroundColor: AppColors.primary,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 23,
                width: 23,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: AppText.body,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 10),
                    AppIcon(icon, size: AppIconSize.sm),
                  ],
                ],
              ),
      ),
    ));
  }
}

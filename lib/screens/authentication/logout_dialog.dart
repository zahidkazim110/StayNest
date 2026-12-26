import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/session_storage.dart';
import 'role_selection_screen.dart';

/// Asks for confirmation, then returns to the role selection screen and
/// clears the navigation history. Locally saved profile, favorites and
/// bookings are kept on the device.
Future<void> confirmAndLogout(BuildContext context) async {
  final shouldLogout = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Log out'),
      content: const Text('Are you sure you want to log out of StayNest?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text(
            'Log out',
            style: TextStyle(color: AppColors.error),
          ),
        ),
      ],
    ),
  );

  if (shouldLogout != true || !context.mounted) return;

  await SessionStorage.clearSession();

  if (!context.mounted) return;

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
    (route) => false,
  );
}

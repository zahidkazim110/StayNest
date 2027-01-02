import 'package:flutter/material.dart';

import '../../components/sheets/app_sheets.dart';
import '../../core/theme/app_icons.dart';
import '../../models/session_storage.dart';
import 'role_selection_screen.dart';

/// Asks for confirmation, then returns to the role selection screen and
/// clears the navigation history. Locally saved profile, favorites and
/// bookings are kept on the device.
Future<void> confirmAndLogout(BuildContext context) async {
  final shouldLogout = await showAppConfirm(
    context,
    title: 'Log out',
    message: 'Are you sure you want to log out of StayNest?',
    confirmLabel: 'Log out',
    icon: AppIcons.logoutRounded,
    destructive: true,
  );

  if (shouldLogout != true || !context.mounted) return;

  await SessionStorage.clearSession();

  if (!context.mounted) return;

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
    (route) => false,
  );
}

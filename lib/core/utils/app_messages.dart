import 'package:flutter/material.dart';

/// Shows a snackbar with a stable id so UI tests and screen readers can find it.
class AppMessages {
  AppMessages._();

  static void show(
    BuildContext context,
    String message, {
    bool isError = true,
  }) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Semantics(
          identifier: isError ? 'error_text' : 'success_text',
          liveRegion: true,
          child: Text(message),
        ),
      ),
    );
  }
}

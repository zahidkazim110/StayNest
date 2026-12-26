import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone dialer and Google Maps from anywhere in the app.
class Launcher {
  Launcher._();

  static void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Opens the dialer with [phone] filled in. If no dialer can be opened the
  /// number is copied so the student can still use it.
  static Future<void> call(BuildContext context, String? phone) async {
    final number = (phone ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
    if (number.isEmpty) {
      _toast(context, 'No phone number is listed for this hostel.');
      return;
    }
    final opened = await _open(Uri(scheme: 'tel', path: number));
    if (opened || !context.mounted) return;
    await Clipboard.setData(ClipboardData(text: number));
    if (!context.mounted) return;
    _toast(context, 'Could not open the dialer. The number $number was copied.');
  }

  /// Opens the hostel in Google Maps. Uses [url] when it is a web link and
  /// otherwise searches Maps for [query].
  static Future<void> openMap(
    BuildContext context, {
    String? url,
    required String query,
  }) async {
    Uri? target;
    final text = (url ?? '').trim();
    if (text.isNotEmpty) {
      final parsed = Uri.tryParse(text);
      if (parsed != null && (parsed.scheme == 'https' || parsed.scheme == 'http')) {
        target = parsed;
      }
    }
    target ??= Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    });

    final opened = await _open(target);
    if (opened || !context.mounted) return;
    await Clipboard.setData(ClipboardData(text: target.toString()));
    if (!context.mounted) return;
    _toast(context, 'Could not open Maps. The link was copied instead.');
  }
}

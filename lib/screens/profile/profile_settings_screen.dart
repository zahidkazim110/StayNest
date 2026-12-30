import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  static const _notificationsKey = 'staynest_setting_notifications';
  static const _tipsKey = 'staynest_setting_tips';

  bool notifications = true;
  bool recommendationTips = true;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      notifications = prefs.getBool(_notificationsKey) ?? true;
      recommendationTips = prefs.getBool(_tipsKey) ?? true;
      loading = false;
    });
  }

  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Profile Settings', style: TextStyle(fontWeight: FontWeight.bold))),
      body: loading ? const Center(child: CircularProgressIndicator(color: AppColors.primary)) : ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Preferences', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          _card([
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primary,
              title: const Text('Notifications'),
              subtitle: const Text('Show booking updates in the notification centre'),
              value: notifications,
              onChanged: (value) {
                setState(() => notifications = value);
                _saveBool(_notificationsKey, value);
              },
            ),
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primary,
              title: const Text('Search shortcuts on Home'),
              subtitle: const Text('Show the hostel agent, guided search, Saved and Compare on the home screen'),
              value: recommendationTips,
              onChanged: (value) {
                setState(() => recommendationTips = value);
                _saveBool(_tipsKey, value);
              },
            ),
          ]),
          const SizedBox(height: 22),
          const Text('Language', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 10),
          _card(const [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: AppIcon(AppIcons.infoOutline, color: AppColors.primary),
              title: Text('English'),
              subtitle: Text('StayNest is available in English. Urdu is planned for a later update.'),
            ),
          ]),
          const SizedBox(height: 22),
          const Text('Privacy & security', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 10),
          _card(const [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: AppIcon(AppIcons.lockOutlineRounded, color: AppColors.primary),
              title: Text('Your profile data'),
              subtitle: Text('Your profile, bookings and saved hostels are stored on this phone only.'),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _card(List<Widget> children) => Material(
    color: AppColors.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppColors.border),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Column(children: children),
    ),
  );
}

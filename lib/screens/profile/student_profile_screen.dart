import 'package:flutter/material.dart';
import '../authentication/logout_dialog.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../models/profile_storage.dart';
import '../../models/student_profile.dart';
import '../booking/my_bookings_screen.dart';
import 'profile_settings_screen.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';
import '../../core/theme/app_text.dart';
import '../../components/sheets/app_sheets.dart';
import '../../core/app_info.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() =>
      _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _universityController = TextEditingController();
  final _cnicController = TextEditingController();

  String _occupation = 'Student';
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _universityController.dispose();
    _cnicController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await ProfileStorage.getProfile();

      if (!mounted) return;

      if (profile != null) {
        _nameController.text = profile.fullName;
        _emailController.text = profile.email;
        _phoneController.text = profile.phoneNumber;
        _occupation = profile.occupation;
        _universityController.text = profile.universityName;
        _cnicController.text = profile.cnic;
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to load profile information.'),
          ),
        );
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final profile = StudentProfile(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        occupation: _occupation,
        universityName:
            _occupation == 'Student'
                ? _universityController.text.trim()
                : '',
        cnic: _cnicController.text.trim(),
      );

      await ProfileStorage.saveProfile(profile);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save profile. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 43,
                      backgroundColor: AppColors.primaryLight,
                      child: const AppIcon(
                        AppIcons.personRounded,
                        size: AppIconSize.xl,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: AppText.headline,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  _label('Full Name'),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _decoration(
                      'Enter your full name',
                      AppIcons.personOutline,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 3) {
                        return 'Enter a valid full name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  _label('Email Address'),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _decoration(
                      'Enter your email',
                      AppIcons.emailOutlined,
                    ),
                    validator: (value) {
                      if (value == null ||
                          !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(value.trim())) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  _label('Phone Number'),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _decoration(
                      'Enter your phone number',
                      AppIcons.phoneOutlined,
                    ),
                    validator: (value) {
                      final digits =
                          (value ?? '').replaceAll(RegExp(r'\D'), '');
                      if (digits.length < 10 || digits.length > 15) {
                        return 'Enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  _label('Occupation'),
                  DropdownButtonFormField<String>(icon: const AppIcon(AppIcons.dropdown),
                    initialValue: _occupation,
                    decoration: _decoration(
                      'Select occupation',
                      AppIcons.workOutline,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Student',
                        child: Text('Student'),
                      ),
                      DropdownMenuItem(
                        value: 'Employee',
                        child: Text('Employee'),
                      ),
                      DropdownMenuItem(
                        value: 'Other',
                        child: Text('Other'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _occupation = value);
                    },
                  ),

                  if (_occupation == 'Student') ...[
                    const SizedBox(height: 18),
                    _label('University Name'),
                    TextFormField(
                      controller: _universityController,
                      textCapitalization: TextCapitalization.words,
                      decoration: _decoration(
                        'Enter your university name',
                        AppIcons.schoolOutlined,
                      ),
                      validator: (value) {
                        if (_occupation == 'Student' &&
                            (value == null || value.trim().isEmpty)) {
                          return 'Please enter your university name';
                        }
                        return null;
                      },
                    ),
                  ],

                  const SizedBox(height: 18),
                  _label('CNIC Number'),
                  TextFormField(
                    controller: _cnicController,
                    keyboardType: TextInputType.number,
                    maxLength: 13,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(13),
                    ],
                    decoration: _decoration(
                      'Enter 13-digit CNIC without dashes',
                      AppIcons.creditCardOutlined,
                    ).copyWith(counterText: ''),
                    validator: (value) {
                      if (value == null ||
                          !RegExp(r'^\d{13}$').hasMatch(value.trim())) {
                        return 'CNIC must contain exactly 13 digits';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 28),

                  SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveProfile,
                      icon: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const AppIcon(AppIcons.saveOutlined),
                      label: Text(
                        _isSaving ? 'Saving...' : 'Save Profile',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyBookingsScreen(),
                        ),
                      );
                    },
                    icon: const AppIcon(AppIcons.calendarMonthOutlined),
                    label: const Text('My Bookings'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(double.infinity, 50),
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProfileSettingsScreen(),
                      ),
                    ),
                    icon: const AppIcon(AppIcons.settingsOutlined),
                    label: const Text('Profile Settings'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(double.infinity, 50),
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: _showHelpSupport,
                    icon: const AppIcon(AppIcons.supportAgentRounded),
                    label: const Text('Help'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(double.infinity, 50),
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: _showAbout,
                    icon: const AppIcon(AppIcons.infoOutlineRounded),
                    label: const Text('About StayNest'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(double.infinity, 50),
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: _confirmLogout,
                    icon: const AppIcon(AppIcons.logoutRounded),
                    label: const Text('Logout'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      minimumSize: const Size(double.infinity, 50),
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void _showHelpSupport() {
    showAppSheet<void>(
      context,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSheetHeader(
            title: 'How StayNest works',
            subtitle: 'Four steps from search to a confirmed bed.',
            icon: AppIcons.infoOutline,
          ),
          const _HelpStep(
            icon: AppIcons.searchRounded,
            title: 'Find a hostel',
            text: 'Browse from Home or Explore, or ask the Hostel agent in '
                'your own words.',
          ),
          const _HelpStep(
            icon: AppIcons.bedOutlined,
            title: 'Choose a room',
            text: 'Pick a room type, check the free beds and send a request.',
          ),
          const _HelpStep(
            icon: AppIcons.eventAvailableRounded,
            title: 'Wait for the answer',
            text: 'The hostel confirms or declines. You see it in '
                'Notifications and My Bookings.',
          ),
          const _HelpStep(
            icon: AppIcons.lockOutlineRounded,
            title: 'Your data stays with you',
            text: 'Your profile, bookings and saved hostels are stored on '
                'this phone only.',
          ),
          AppSheetActions(
            primaryLabel: 'Got it',
            onPrimary: () => Navigator.pop(sheetContext),
          ),
        ],
      ),
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'StayNest',
      applicationVersion: AppInfo.version,
      applicationIcon: const AppIcon(
        AppIcons.homeWorkRounded,
        color: AppColors.primary,
        size: AppIconSize.lg,
      ),
      children: const [
        Text(
          'StayNest is a student hostel discovery and accommodation '
          'platform designed to help students explore and compare '
          'hostel options.',
        ),
        SizedBox(height: 12),
        Text(AppInfo.tagline),
      ],
    );
  }

  Future<void> _confirmLogout() => confirmAndLogout(context);

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: AppText.body,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: AppIcon(icon, color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
    );
  }
}




/// One step in the help sheet: a round icon, a title and a short text.
class _HelpStep extends StatelessWidget {
  const _HelpStep({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: AppIcon(
              icon,
              color: AppColors.primary,
              size: AppIconSize.sm,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: AppText.body,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: AppText.small,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

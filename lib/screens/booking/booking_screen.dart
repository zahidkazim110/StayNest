import 'package:flutter/material.dart';

import '../../components/motion/motion.dart';
import '../../components/sheets/app_sheets.dart';
import '../../core/theme/app_colors.dart';
import '../room_selection/room_selection_screen.dart' show roomPictureFor;
import '../../models/hostel.dart';
import '../../models/profile_storage.dart';
import '../payment/payment_screen.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';
import '../../core/theme/app_text.dart';

class BookingScreen extends StatefulWidget {
  final Hostel hostel;
  final String roomType;

  const BookingScreen({
    super.key,
    required this.hostel,
    required this.roomType,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? checkInDate;

  @override
  void initState() {
    super.initState();
    _prefillFromProfile();
  }

  /// Fills the form from the saved student profile so it is not typed twice.
  Future<void> _prefillFromProfile() async {
    try {
      final profile = await ProfileStorage.getProfile();
      if (!mounted || profile == null) return;
      if (_nameController.text.isEmpty) {
        _nameController.text = profile.fullName;
      }
      if (_phoneController.text.isEmpty) {
        _phoneController.text = profile.phoneNumber;
      }
    } catch (_) {
      // The form simply stays empty if the profile cannot be read.
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selected != null) {
      setState(() {
        checkInDate = selected;
      });
    }
  }

  String _money(int value) => value.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );

  String _rupees(int value) {
    final digits = value.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
    return 'PKR $digits';
  }

  /// Shows the request as a sheet so the student can check it, then goes on to
  /// the payment step.
  Future<void> _reviewAndContinue() async {
    final rent = widget.hostel.rentFor(widget.roomType);

    final confirmed = await showAppSheet<bool>(
      context,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSheetHeader(
            title: 'Review your request',
            subtitle: 'Check the details, then continue to payment.',
            icon: AppIcons.eventAvailableRounded,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                AppSheetFact(label: 'Hostel', value: widget.hostel.name),
                AppSheetFact(label: 'Room', value: widget.roomType),
                AppSheetFact(
                  label: 'Rent',
                  value: '${_rupees(rent)} a month',
                ),
                AppSheetFact(label: 'Check-in', value: formattedDate),
                AppSheetFact(
                  label: 'Name',
                  value: _nameController.text.trim(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          AppSheetActions(
            primaryLabel: 'Continue to payment',
            onPrimary: () => Navigator.pop(sheetContext, true),
            secondaryLabel: 'Edit details',
            onSecondary: () => Navigator.pop(sheetContext, false),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          hostel: widget.hostel,
          roomType: widget.roomType,
          studentName: _nameController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          checkInDate: formattedDate,
        ),
      ),
    );
  }

  String get formattedDate {
    if (checkInDate == null) return 'Select check-in date';

    return '${checkInDate!.day}/${checkInDate!.month}/${checkInDate!.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Complete Your Booking'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Booking Summary',
              style: TextStyle(
                fontSize: AppText.title,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Reveal(
              index: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12172B2A),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            roomPictureFor(widget.roomType),
                            width: 76,
                            height: 76,
                            fit: BoxFit.cover,
                            cacheWidth: 260,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.hostel.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: AppText.subtitle,
                                  height: 1.25,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.hostel.area,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: AppText.small,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 26),
                    _summaryRow('Room Type', widget.roomType),
                    const SizedBox(height: 12),
                    _summaryRow(
                      'Monthly Rent',
                      'PKR ${_money(widget.hostel.rentFor(widget.roomType))}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Student Information',
              style: TextStyle(
                fontSize: AppText.title,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Full Name',
                prefixIcon: const AppIcon(AppIcons.personOutline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              },
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: const AppIcon(AppIcons.phoneOutlined),
                hintText: '03XXXXXXXXX',
              ),
              validator: (value) {
                if (value == null || value.trim().length < 10) {
                  return 'Enter a valid phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 22),
            const Text(
              'Check-in Date',
              style: TextStyle(
                fontSize: AppText.subtitle,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: selectDate,
              icon: const AppIcon(AppIcons.calendarMonth),
              label: Text(formattedDate),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 17),
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;

                  if (checkInDate == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select a check-in date'),
                      ),
                    );
                    return;
                  }

                  _reviewAndContinue();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text(
                  'Confirm Booking',
                  style: TextStyle(
                    fontSize: AppText.subtitle,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}



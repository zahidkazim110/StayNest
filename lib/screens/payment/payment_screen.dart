import '../../components/motion/motion.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../room_selection/room_selection_screen.dart' show roomPictureFor;
import '../../models/hostel.dart';
import '../../models/booking_record.dart';
import '../../models/booking_storage.dart';
import '../booking/my_bookings_screen.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';
import '../../core/theme/app_text.dart';

class PaymentScreen extends StatefulWidget {
  final Hostel hostel;
  final String roomType;
  final String studentName;
  final String phoneNumber;
  final String checkInDate;

  const PaymentScreen({
    super.key,
    required this.hostel,
    required this.roomType,
    required this.studentName,
    required this.phoneNumber,
    required this.checkInDate,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? selectedMethod;

  final List<Map<String, dynamic>> methods = [
    {
      'name': 'JazzCash',
      'subtitle': 'Pay using JazzCash mobile wallet',
      'icon': AppIcons.accountBalanceWalletOutlined,
    },
    {
      'name': 'EasyPaisa',
      'subtitle': 'Pay using EasyPaisa mobile wallet',
      'icon': AppIcons.phoneAndroid,
    },
    {
      'name': 'Bank Transfer',
      'subtitle': 'Transfer through your bank',
      'icon': AppIcons.accountBalanceOutlined,
    },
    {
      'name': 'Cash',
      'subtitle': 'Pay directly at the hostel',
      'icon': AppIcons.paymentsOutlined,
    },
  ];

  String formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
  }

  Future<void> confirmPayment() async {
    if (selectedMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a payment method'),
        ),
      );
      return;
    }

    final booking = BookingRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      hostelName: widget.hostel.name,
      area: widget.hostel.area,
      roomType: widget.roomType,
      monthlyRent: widget.hostel.rentFor(widget.roomType),
      studentName: widget.studentName,
      phoneNumber: widget.phoneNumber,
      checkInDate: widget.checkInDate,
      paymentMethod: selectedMethod!,
      status: BookingStatus.pending,
      createdAt: DateTime.now(),
      ownerListingId: widget.hostel.ownerListingId,
      hostelPhone: widget.hostel.contactPhone,
      mapsUrl: widget.hostel.googleMapsUrl,
    );

    try {
      await BookingStorage.saveBooking(booking);

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: const DrawnCheck(size: 68),
          title: const Text('Request sent'),
          content: Text(
            'Your booking request ${booking.reference} for '
            '${widget.hostel.name} (${widget.roomType} room) was saved. '
            '${widget.hostel.isOwnerListing ? 'The owner will confirm it. ' : 'The hostel will confirm it. '}'
            'You can follow it, call the hostel or cancel it from My Bookings. '
            'This is a demo payment: no money was taken.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('View my bookings'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      final navigator = Navigator.of(context);
      navigator.popUntil((route) => route.isFirst);
      navigator.push(
        MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save booking. Please try again.'),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Payment'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: ListView(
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
          const SizedBox(height: 15),
          Container(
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
                  'PKR ${formatPrice(widget.hostel.rentFor(widget.roomType))}',
                ),
                const Divider(height: 25),
                _summaryRow(
                  'Total Amount',
                  'PKR ${formatPrice(widget.hostel.rentFor(widget.roomType))}',
                  bold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Choose Payment Method',
            style: TextStyle(
              fontSize: AppText.title,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ...methods.map((method) {
            final name = method['name'] as String;
            final isSelected = selectedMethod == name;

            return Pressable(
              onTap: () => setState(() => selectedMethod = name),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryLight : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    AppIcon(
                      method['icon'] as IconData,
                      color: AppColors.primary,
                      size: AppIconSize.lg,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            method['subtitle'] as String,
                            style: const TextStyle(
                              fontSize: AppText.small,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppIcon(
                      isSelected
                          ? AppIcons.radioButtonChecked
                          : AppIcons.radioButtonUnchecked,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                AppIcon(
                  AppIcons.infoOutline,
                  color: AppColors.primary,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Demo payment only. No real money will be transferred.',
                    style: TextStyle(
                      fontSize: AppText.small,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: confirmPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text(
                'Confirm Payment',
                style: TextStyle(
                  fontSize: AppText.subtitle,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}


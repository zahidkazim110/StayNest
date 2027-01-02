import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/user_role.dart';
import 'login_screen.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';
import '../../components/motion/motion.dart';
import '../../core/theme/app_text.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Choose your role',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppText.subtitle,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Reveal(index: 0, child: _banner()),
              const SizedBox(height: 26),
              Reveal(
                index: 1,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'I am here as a...',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppText.title,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Choose the option that best describes you.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppText.small,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Reveal(
                index: 2,
                child: _RoleCard(
                  icon: AppIcons.schoolRounded,
                  title: 'Student',
                  description:
                      'Explore hostels, compare monthly rent and find a stay near your university.',
                  semanticsId: 'role_student',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const LoginScreen(selectedRole: UserRole.student),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Reveal(
                index: 3,
                child: _RoleCard(
                  icon: AppIcons.apartmentRounded,
                  title: 'Hostel Owner',
                  description:
                      'Keep track of your property, room listings and student bookings.',
                  semanticsId: 'role_owner',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(
                          selectedRole: UserRole.hostelOwner,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(
                    AppIcons.lockOutlineRounded,
                    color: AppColors.success,
                    size: AppIconSize.xs,
                  ),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'You can continue securely with your account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: AppText.small,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _banner() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B6F66), Color(0xFF0B3B36)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33087F75),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 24, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to StayNest',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: AppText.display,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.7,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'A comfortable place to stay is just a few steps away. Tell us how you plan to use the app.',
                  style: TextStyle(
                    color: Color(0xFFE1F3EF),
                    fontSize: AppText.small,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 96,
            child: Image.asset(
              'assets/images/hostels/cover_campus_view.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              cacheWidth: 900,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String semanticsId;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.semanticsId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: semanticsId,
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14172B2A),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: AppIcon(icon, color: AppColors.primary, size: AppIconSize.lg),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppText.title,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppText.small,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 34,
                width: 34,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const AppIcon(
                  AppIcons.arrowForwardRounded,
                  color: Colors.white,
                  size: AppIconSize.xs,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

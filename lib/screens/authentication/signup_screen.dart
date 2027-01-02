import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../components/buttons/primary_button.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_messages.dart';
import '../../core/utils/validators.dart';
import '../../models/auth_storage.dart';
import '../../models/profile_storage.dart';
import '../../models/session_storage.dart';
import '../../models/student_profile.dart';
import '../../models/user_role.dart';
import '../home/home_screen.dart';
import '../owner/owner_dashboard_screen.dart';
import 'login_screen.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';
import '../../core/theme/app_text.dart';

class SignupScreen extends StatefulWidget {
  final UserRole selectedRole;

  const SignupScreen({super.key, this.selectedRole = UserRole.student});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    final profile = StudentProfile(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      occupation: widget.selectedRole == UserRole.hostelOwner
          ? 'Hostel Owner'
          : 'Student',
      universityName: '',
      cnic: '',
    );

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      if (await AuthStorage.isEmailRegistered(_emailController.text)) {
        if (!mounted) return;

        AppMessages.show(
          context,
          'An account with this email already exists. Please sign in instead.',
        );
        return;
      }

      await ProfileStorage.saveProfile(profile);

      await AuthStorage.saveCredentials(
        _emailController.text.trim(),
        _passwordController.text,
        role: widget.selectedRole,
      );

      if (!mounted) return;

      await SessionStorage.saveSession(widget.selectedRole);

      if (!mounted) return;

      final Widget destination = widget.selectedRole == UserRole.hostelOwner
          ? const OwnerDashboardScreen()
          : const HomeScreen();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => destination),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;

      AppMessages.show(
        context,
        'Could not create your account. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: AppText.small,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
    required String semanticsId,
    String? helperText,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    return Semantics(identifier: semanticsId, child: TextFormField(
      controller: controller,
      enabled: !_isLoading,
      scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 170),
      inputFormatters: [LengthLimitingTextInputFormatter(64)],
      obscureText: obscure,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        hintText: hint,
        helperText: helperText,
        prefixIcon: const AppIcon(AppIcons.lockOutlineRounded),
        suffixIcon: IconButton(
          tooltip: obscure ? 'Show password' : 'Hide password',
          onPressed: onToggle,
          icon: AppIcon(
            obscure
                ? AppIcons.visibilityOffOutlined
                : AppIcons.visibilityOutlined,
          ),
        ),
      ),
      validator: validator,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () => Navigator.maybePop(context),
                  tooltip: 'Go back',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border),
                    fixedSize: const Size(44, 44),
                  ),
                  icon: const AppIcon(AppIcons.arrowBackRounded, size: AppIconSize.sm),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    height: 62,
                    width: 62,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF087F75), AppColors.primaryDark],
                      ),
                      borderRadius: BorderRadius.circular(19),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const AppIcon(
                      AppIcons.personAddAlt1Rounded,
                      color: Colors.white,
                      size: AppIconSize.lg,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                const Center(
                  child: Text(
                    'Create your account',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppText.display,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.7,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                const Center(
                  child: Text(
                    'A better student stay starts here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppText.small,
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow.withValues(alpha: 0.4),
                        blurRadius: 22,
                        offset: const Offset(0, 9),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your details',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: AppText.subtitle,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Fill in the information below to get started.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppText.small,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _fieldLabel('Full name'),
                      Semantics(identifier: 'signup_name', child: TextFormField(
                        controller: _nameController,
                        enabled: !_isLoading,
                        inputFormatters: [LengthLimitingTextInputFormatter(60)],
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'Enter your full name',
                          prefixIcon: AppIcon(AppIcons.personOutlineRounded),
                        ),
                        validator: Validators.fullName,
                      )),
                      const SizedBox(height: 17),
                      _fieldLabel('Email address'),
                      Semantics(identifier: 'signup_email', child: TextFormField(
                        controller: _emailController,
                        enabled: !_isLoading,
                        inputFormatters: [LengthLimitingTextInputFormatter(100)],
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'name@example.com',
                          prefixIcon: AppIcon(AppIcons.mailOutlineRounded),
                        ),
                        validator: Validators.email,
                      )),
                      const SizedBox(height: 17),
                      _fieldLabel('Phone number'),
                      Semantics(identifier: 'signup_phone', child: TextFormField(
                        controller: _phoneController,
                        enabled: !_isLoading,
                        inputFormatters: [LengthLimitingTextInputFormatter(20)],
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'Enter your phone number',
                          prefixIcon: AppIcon(AppIcons.phoneOutlined),
                        ),
                        validator: Validators.phone,
                      )),
                      const SizedBox(height: 17),
                      _fieldLabel('Password'),
                      _passwordField(
                        controller: _passwordController,
                        hint: 'Create a password',
                        helperText:
                            'At least 8 characters with a letter and a number',
                        semanticsId: 'signup_password',
                        obscure: _obscurePassword,
                        onToggle: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        validator: Validators.password,
                      ),
                      const SizedBox(height: 17),
                      _fieldLabel('Confirm password'),
                      _passwordField(
                        controller: _confirmPasswordController,
                        hint: 'Re-enter your password',
                        semanticsId: 'signup_confirm_password',
                        obscure: _obscureConfirmPassword,
                        textInputAction: TextInputAction.done,
                        onToggle: () {
                          setState(() {
                            _obscureConfirmPassword =
                                !_obscureConfirmPassword;
                          });
                        },
                        validator: (value) => Validators.confirmPassword(
                          value,
                          _passwordController.text,
                        ),
                      ),
                      const SizedBox(height: 25),
                      PrimaryButton(
                        text: 'Create Account',
                        icon: AppIcons.arrowForwardRounded,
                        onPressed: _handleSignup,
                        isLoading: _isLoading,
                        semanticsId: 'btn_create_account',
                        height: 56,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Already a member?',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: AppText.small,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                                return;
                              }

                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LoginScreen(selectedRole: widget.selectedRole),
                                ),
                              );
                            },
                            child: const Text(
                              'Sign in',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: AppText.small,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 17),
                const Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(
                        AppIcons.verifiedUserOutlined,
                        color: AppColors.success,
                        size: AppIconSize.xs,
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Quick and simple account setup',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: AppText.small,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

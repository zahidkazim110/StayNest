import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../components/buttons/primary_button.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_messages.dart';
import '../../core/utils/validators.dart';
import '../../models/auth_storage.dart';
import '../../models/login_attempts.dart';
import '../../models/session_storage.dart';
import '../../models/user_role.dart';
import '../home/home_screen.dart';
import '../owner/owner_dashboard_screen.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';

class LoginScreen extends StatefulWidget {
  final UserRole selectedRole;

  const LoginScreen({super.key, required this.selectedRole});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final lockedSeconds = await LoginAttempts.secondsLocked();

      if (!mounted) return;

      if (lockedSeconds > 0) {
        AppMessages.show(
          context,
          'Too many failed attempts. Please try again in $lockedSeconds seconds.',
        );
        return;
      }

      final isValid = await AuthStorage.verifyCredentials(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (!isValid) {
        await LoginAttempts.recordFailure();

        final lockedNow = await LoginAttempts.secondsLocked();

        if (!mounted) return;

        AppMessages.show(
          context,
          lockedNow > 0
              ? 'Too many failed attempts. Please try again in $lockedNow seconds.'
              : 'Incorrect email or password. Please try again.',
        );
        return;
      }

      final registeredRole = await AuthStorage.registeredRole();

      if (!mounted) return;

      if (registeredRole != null && registeredRole != widget.selectedRole) {
        AppMessages.show(
          context,
          'This account is registered as a ${registeredRole.label}. '
          'Please go back and choose that role to sign in.',
        );
        return;
      }

      await LoginAttempts.reset();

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
        'Something went wrong while signing in. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      ),
    );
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
                Semantics(identifier: 'btn_back', child: IconButton(
                  onPressed: () => Navigator.maybePop(context),
                  tooltip: 'Go back',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border),
                    fixedSize: const Size(44, 44),
                  ),
                  icon: const AppIcon(AppIcons.arrowBackRounded, size: 20),
                )),
                const SizedBox(height: 24),
                Center(
                  child: Container(
                    height: 68,
                    width: 68,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF087F75), AppColors.primaryDark],
                      ),
                      borderRadius: BorderRadius.circular(21),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.22),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const AppIcon(
                      AppIcons.homeWorkRounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Center(
                  child: Text(
                    'StayNest',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                    ),
                  ),
                ),
                const SizedBox(height: 34),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow.withValues(alpha: 0.45),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIcon(
                              AppIcons.wavingHandRounded,
                              color: AppColors.primary,
                              size: 14,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'WELCOME BACK',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.selectedRole == UserRole.hostelOwner
                            ? 'Hostel Owner Sign In'
                            : 'Student Sign In',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 25,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.7,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.selectedRole == UserRole.hostelOwner
                            ? 'Sign in to manage your hostel and bookings.'
                            : 'Continue your search for a place that feels like home.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 25),
                      _fieldLabel('Email address'),
                      Semantics(identifier: 'email_input', child: TextFormField(
                        controller: _emailController,
                        scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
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
                      const SizedBox(height: 19),
                      _fieldLabel('Password'),
                      Semantics(identifier: 'password_input', child: TextFormField(
                        controller: _passwordController,
                        scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 170),
                        enabled: !_isLoading,
                        inputFormatters: [LengthLimitingTextInputFormatter(64)],
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleLogin(),
                        decoration: InputDecoration(
                          hintText: 'Enter your password',
                          prefixIcon: const AppIcon(AppIcons.lockOutlineRounded),
                          suffixIcon: Semantics(identifier: 'btn_toggle_password', child: IconButton(
                            tooltip: _obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: AppIcon(
                              _obscurePassword
                                  ? AppIcons.visibilityOffOutlined
                                  : AppIcons.visibilityOutlined,
                            ),
                          )),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }

                          if (value.length < 6) {
                            return 'Password must contain at least 6 characters';
                          }

                          return null;
                        },
                      )),
                      const SizedBox(height: 5),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Semantics(identifier: 'link_forgot', child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ForgotPasswordScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Forgot password?',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )),
                      ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        text: 'Sign In',
                        icon: AppIcons.arrowForwardRounded,
                        onPressed: _handleLogin,
                        isLoading: _isLoading,
                        semanticsId: 'btn_signin',
                        height: 56,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Expanded(child: Divider(color: AppColors.border)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'NEW TO STAYNEST?',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const Expanded(child: Divider(color: AppColors.border)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            "Don't have an account?",
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          Semantics(identifier: 'link_create_account', child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SignupScreen(selectedRole: widget.selectedRole),
                                ),
                              );
                            },
                            child: const Text(
                              'Create account',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(
                        AppIcons.shieldOutlined,
                        color: AppColors.success,
                        size: 15,
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Your account details stay on this device',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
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

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../components/buttons/primary_button.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_messages.dart';
import '../../core/utils/validators.dart';
import '../../models/auth_storage.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';
import '../../core/theme/app_text.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final success = await AuthStorage.resetPassword(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (!success) {
        AppMessages.show(
          context,
          'No registered account found with this email.',
        );
        return;
      }

      AppMessages.show(
        context,
        'Password updated successfully. Please login.',
        isError: false,
      );

      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;

      AppMessages.show(
        context,
        'Could not reset your password. Please try again.',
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
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Forgot Password'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppIcon(
                  AppIcons.lockResetRounded,
                  size: AppIconSize.xl,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Reset your password',
                  style: TextStyle(
                    fontSize: AppText.display,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Enter your registered email and choose a new password.',
                  style: TextStyle(
                    fontSize: AppText.body,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 30),

                const Text('Email Address'),
                const SizedBox(height: 9),
                TextFormField(
                  controller: _emailController,
                  inputFormatters: [LengthLimitingTextInputFormatter(100)],
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'Enter your registered email',
                    prefixIcon: AppIcon(AppIcons.emailOutlined),
                  ),
                  validator: Validators.email,
                ),
                const SizedBox(height: 20),

                const Text('New Password'),
                const SizedBox(height: 9),
                TextFormField(
                  controller: _passwordController,
                  inputFormatters: [LengthLimitingTextInputFormatter(64)],
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: 'Enter new password',
                    helperText:
                        'At least 8 characters with a letter and a number',
                    prefixIcon: const AppIcon(AppIcons.lockOutline),
                    suffixIcon: IconButton(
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
                    ),
                  ),
                  validator: (value) => Validators.password(
                    value,
                    emptyMessage: 'Please enter a new password',
                  ),
                ),
                const SizedBox(height: 20),

                const Text('Confirm New Password'),
                const SizedBox(height: 9),
                TextFormField(
                  controller: _confirmController,
                  inputFormatters: [LengthLimitingTextInputFormatter(64)],
                  obscureText: _obscureConfirm,
                  decoration: InputDecoration(
                    hintText: 'Confirm new password',
                    prefixIcon: const AppIcon(AppIcons.lockOutline),
                    suffixIcon: IconButton(
                      tooltip: _obscureConfirm
                          ? 'Show password'
                          : 'Hide password',
                      onPressed: () {
                        setState(() {
                          _obscureConfirm = !_obscureConfirm;
                        });
                      },
                      icon: AppIcon(
                        _obscureConfirm
                            ? AppIcons.visibilityOffOutlined
                            : AppIcons.visibilityOutlined,
                      ),
                    ),
                  ),
                  validator: (value) => Validators.confirmPassword(
                    value,
                    _passwordController.text,
                  ),
                ),
                const SizedBox(height: 30),

                PrimaryButton(
                  text: _isSaving ? 'Updating...' : 'Reset Password',
                  icon: AppIcons.lockResetRounded,
                  onPressed: () {
                    if (!_isSaving) {
                      _resetPassword();
                    }
                  },
                  height: 56,
                  semanticsId: 'btn_reset_password',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


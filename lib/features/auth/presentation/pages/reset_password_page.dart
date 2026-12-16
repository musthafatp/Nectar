import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/auth_background.dart';
import '../bloc/auth_bloc.dart';

/// Allows completing password recovery either via the deep link in email
/// (`arrivedViaDeepLink: true`) or by entering the 6-digit recovery OTP sent to
/// [email].
class ResetPasswordPage extends StatefulWidget {
  final String? email;
  final bool arrivedViaDeepLink;

  const ResetPasswordPage({
    super.key,
    this.email,
    this.arrivedViaDeepLink = false,
  });

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirm = true;

  @override
  void dispose() {
    _otpController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
          AuthPasswordUpdateSubmitted(
            newPassword: _passwordController.text,
            email: widget.email,
            otpCode: widget.arrivedViaDeepLink ? null : _otpController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == AuthStatus.passwordUpdated ||
              current.status == AuthStatus.failure),
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state.status == AuthStatus.passwordUpdated) {
          AppSnackbar.show(
            context,
            state.message ?? 'Password updated! Please log in.',
          );
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.login,
            (route) => false,
          );
        } else if (state.status == AuthStatus.failure) {
          AppSnackbar.show(
            context,
            state.message ?? 'Could not update password.',
            isError: true,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.offWhite,
          body: AuthBackground(
            child: SafeArea(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Padding(
                      padding: EdgeInsets.all(24.w),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(
                                  Icons.arrow_back_ios_new,
                                  size: 20,
                                  color: AppColors.darkText,
                                ),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ),
                            SizedBox(height: 18.h),
                            Text(
                              'Set New Password',
                              style: TextStyle(
                                fontSize: 26.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkText,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              widget.arrivedViaDeepLink
                                  ? 'Your recovery link was verified. Enter a strong new password below.'
                                  : 'Check ${widget.email ?? 'your email'}! Tap the Reset Password link in your inbox, or enter the 6-digit recovery code below.',
                              style: TextStyle(
                                fontSize: 14.5.sp,
                                color: AppColors.mutedText,
                                height: 1.45,
                              ),
                            ),
                            SizedBox(height: 24.h),
                            if (!widget.arrivedViaDeepLink) ...[
                              TextFormField(
                                controller: _otpController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(6),
                                ],
                                decoration: const InputDecoration(
                                  labelText: '6-Digit Recovery Code (from email)',
                                  hintText: 'Enter 6-digit code',
                                ),
                                validator: (value) {
                                  final v = value?.trim() ?? '';
                                  if (v.length != 6) {
                                    return 'Enter the 6-digit code from your reset email';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 16.h),
                            ],
                            AppPasswordField(
                              controller: _passwordController,
                              labelText: 'New Password',
                              obscureText: _hidePassword,
                              validator: Validators.password,
                              onToggleObscure: () => setState(
                                () => _hidePassword = !_hidePassword,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            AppPasswordField(
                              controller: _confirmController,
                              labelText: 'Confirm New Password',
                              obscureText: _hideConfirm,
                              validator: (v) => Validators.confirmPassword(
                                v,
                                _passwordController.text,
                              ),
                              onToggleObscure: () => setState(
                                () => _hideConfirm = !_hideConfirm,
                              ),
                            ),
                            SizedBox(height: 26.h),
                            AppPrimaryButton(
                              text: 'Update Password',
                              isLoading: state.isLoading,
                              onPressed: state.isLoading ? null : _onSubmit,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

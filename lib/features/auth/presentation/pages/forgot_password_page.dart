import 'package:flutter/material.dart';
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

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onReset() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
          AuthPasswordResetRequested(_emailController.text.trim()),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == AuthStatus.passwordResetSent ||
              current.status == AuthStatus.failure),
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state.status == AuthStatus.passwordResetSent) {
          setState(() => _emailSent = true);
          AppSnackbar.show(
            context,
            'Reset link sent! Check your inbox or spam folder to set a new password.',
          );
        } else if (state.status == AuthStatus.failure) {
          AppSnackbar.show(
            context,
            state.message ?? 'Failed to send reset email.',
            isError: true,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.offWhite,
          body: AuthBackground(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 600,
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(24.w),
                        child: Form(
                          key: _formKey,
                          child: IntrinsicHeight(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  alignment: Alignment.centerLeft,
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new,
                                    size: 20,
                                    color: AppColors.darkText,
                                  ),
                                  onPressed: () => Navigator.of(context).pop(),
                                ),
                                SizedBox(height: 24.h),
                                Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    fontSize: 26.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.darkText,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                Text(
                                  "Don't worry! Enter the email address linked "
                                  'with your account and we will send a password reset link.',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    color: AppColors.mutedText,
                                    height: 1.5,
                                  ),
                                ),
                                SizedBox(height: 28.h),
                                AppTextField(
                                  controller: _emailController,
                                  labelText: 'Email',
                                  hintText: 'Enter your email',
                                  keyboardType: TextInputType.emailAddress,
                                  validator: Validators.email,
                                ),
                                SizedBox(height: 26.h),
                                AppPrimaryButton(
                                  text: _emailSent
                                      ? 'Send Reset Link Again'
                                      : 'Send Reset Link',
                                  isLoading: state.isLoading,
                                  onPressed: _onReset,
                                ),
                                if (_emailSent) ...[
                                  SizedBox(height: 20.h),
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(16.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(16.r),
                                      border: Border.all(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.mark_email_read_outlined,
                                          color: AppColors.primary,
                                          size: 24,
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Check your Inbox or Spam',
                                                style: TextStyle(
                                                  fontSize: 15.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.darkText,
                                                ),
                                              ),
                                              SizedBox(height: 4.h),
                                              Text(
                                                'We sent a reset link to ${_emailController.text.trim()}. Tap the link in that email and it will open the Set New Password screen right inside Nectar.',
                                                style: TextStyle(
                                                  fontSize: 13.5.sp,
                                                  color: AppColors.mutedText,
                                                  height: 1.4,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Remember Password? ',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.black87,
                                          fontSize: 15.sp,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => Navigator.of(
                                        context,
                                      ).pushReplacementNamed(AppRoutes.login),
                                      child: Text(
                                        'Login',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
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
            ),
          ),
        );
      },
    );
  }
}

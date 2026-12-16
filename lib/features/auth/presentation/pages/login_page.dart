import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app/routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/auth_background.dart';
import '../bloc/auth_bloc.dart';
import '../utils/auth_navigation.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscureText = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
          AuthSignInWithEmailRequested(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  void _onLoginWithOtp() {
    final email = _emailController.text.trim();
    final emailError = Validators.email(email);
    if (emailError != null) {
      AppSnackbar.show(context, emailError, isError: true);
      return;
    }
    context.read<AuthBloc>().add(AuthLoginOtpRequested(email));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == AuthStatus.authenticated ||
              current.status == AuthStatus.emailOtpSent ||
              current.status == AuthStatus.emailOtpResent ||
              current.status == AuthStatus.failure),
      listener: (context, state) {
        // Only the top page reacts: routes below in the stack
        // (e.g. SignIn under Login) must not navigate/snack again.
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state.status == AuthStatus.authenticated) {
          AuthNavigation.onAuthenticated(context, state.user);
        } else if (state.status == AuthStatus.emailOtpSent &&
            state.isLoginOtp) {
          Navigator.of(context).pushNamed(
            AppRoutes.emailOtp,
            arguments: {
              'email': state.otpEmail ?? _emailController.text.trim(),
              'isLoginOtp': true,
            },
          );
        } else if (state.status == AuthStatus.emailOtpResent) {
          Navigator.of(context).pushNamed(
            AppRoutes.emailOtp,
            arguments: state.otpEmail ?? _emailController.text.trim(),
          );
        } else if (state.status == AuthStatus.failure) {
          AppSnackbar.show(
            context,
            state.message ?? 'Login failed.',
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
                      padding: EdgeInsets.symmetric(
                        horizontal: 25.w,
                        vertical: 32.h,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Image.asset(AppAssets.carrot, height: 56),
                            ),
                            SizedBox(height: 56.h),
                            Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 26.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkText,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Enter your emails and password',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppColors.mutedText,
                              ),
                            ),
                            SizedBox(height: 36.h),
                            AppTextField(
                              controller: _emailController,
                              labelText: 'Email',
                              keyboardType: TextInputType.emailAddress,
                              validator: Validators.email,
                            ),
                            SizedBox(height: 28.h),
                            AppPasswordField(
                              controller: _passwordController,
                              labelText: 'Password',
                              obscureText: _obscureText,
                              onToggleObscure: () =>
                                  setState(() => _obscureText = !_obscureText),
                              validator: Validators.password,
                            ),
                            SizedBox(height: 8.h),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.forgotPassword),
                                child: Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: AppColors.darkText,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 24.h),
                            AppPrimaryButton(
                              text: 'Log In',
                              isLoading: state.isLoading,
                              onPressed: state.isLoading ? null : _onLogin,
                            ),
                            SizedBox(height: 12.h),
                            SizedBox(
                              width: double.infinity,
                              height: 54.h.clamp(48.0, 62.0),
                              child: OutlinedButton.icon(
                                onPressed:
                                    state.isLoading ? null : _onLoginWithOtp,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(
                                    color: AppColors.primary,
                                    width: 1.4,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18.r),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.mark_email_read_outlined,
                                  size: 20,
                                ),
                                label: Text(
                                  'Log In with 6-Digit Email OTP',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 22.h),
                            Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      "Don't have an account? ",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.darkText,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.signUp),
                                    child: Text(
                                      'Signup',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (state.accountNotFoundEmail != null) ...[
                              SizedBox(height: 14.h),
                              Container(
                                padding: EdgeInsets.all(14.w),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(
                                    color: Colors.red.shade200,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.person_add_alt_1_outlined,
                                      color: Colors.red.shade700,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        "No account found for ${state.accountNotFoundEmail}.",
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          color: Colors.red.shade900,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.of(context)
                                          .pushNamed(AppRoutes.signUp),
                                      child: const Text('Sign Up'),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (state.unverifiedEmail != null) ...[
                              SizedBox(height: 12.h),
                              Center(
                                child: TextButton.icon(
                                  onPressed: state.isLoading
                                      ? null
                                      : () => context.read<AuthBloc>().add(
                                            AuthEmailOtpRequested(
                                              state.unverifiedEmail!,
                                            ),
                                          ),
                                  icon: const Icon(
                                    Icons.mark_email_unread_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  label: Text(
                                    'Verify email with 6-digit OTP',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            if (!Navigator.of(context).canPop()) ...[
                              SizedBox(height: 10.h),
                              Center(
                                child: TextButton(
                                  onPressed: state.isLoading
                                      ? null
                                      : () => Navigator.of(context)
                                          .pushReplacementNamed(
                                              AppRoutes.signIn),
                                  child: Text(
                                    'Back to Google & Sign-In options',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: AppColors.mutedText,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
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

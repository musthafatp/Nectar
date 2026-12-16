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

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _obscureText = true;
  bool _isEmailValid = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onEmailChanged);
  }

  void _onEmailChanged() {
    final valid = Validators.email(_emailController.text) == null;
    if (valid != _isEmailValid) {
      setState(() => _isEmailValid = valid);
    }
  }

  @override
  void dispose() {
    _emailController.removeListener(_onEmailChanged);
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSignUp() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
          AuthSignUpRequested(
            name: _usernameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == AuthStatus.emailOtpSent ||
              current.status == AuthStatus.failure),
      listener: (context, state) {
        // Only the top page reacts: routes below in the stack
        // must not navigate/snack again.
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state.status == AuthStatus.emailOtpSent) {
          final targetEmail = state.otpEmail ?? _emailController.text.trim();
          AppSnackbar.show(
            context,
            state.message ?? 'A 6-digit OTP code has been sent to $targetEmail.',
          );
          Navigator.of(context).pushNamed(
            AppRoutes.emailOtp,
            arguments: targetEmail,
          );
        } else if (state.status == AuthStatus.failure) {
          AppSnackbar.show(
            context,
            state.message ?? 'Sign up failed.',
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
                        vertical: 28.h,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Image.asset(AppAssets.carrot, height: 56),
                            ),
                            SizedBox(height: 44.h),
                            Text(
                              'Sign Up',
                              style: TextStyle(
                                fontSize: 26.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkText,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Enter your credentials to continue',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppColors.mutedText,
                              ),
                            ),
                            SizedBox(height: 32.h),
                            AppTextField(
                              controller: _usernameController,
                              labelText: 'Username',
                              validator: (value) =>
                                  Validators.required(value, label: 'Username'),
                            ),
                            SizedBox(height: 24.h),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              validator: Validators.email,
                              decoration: InputDecoration(
                                labelText: 'Email',
                                suffixIcon: _isEmailValid
                                    ? const Icon(
                                        Icons.check,
                                        color: AppColors.primary,
                                      )
                                    : null,
                              ),
                            ),
                            SizedBox(height: 24.h),
                            AppPasswordField(
                              controller: _passwordController,
                              labelText: 'Password',
                              obscureText: _obscureText,
                              onToggleObscure: () =>
                                  setState(() => _obscureText = !_obscureText),
                              validator: Validators.password,
                            ),
                            SizedBox(height: 24.h),
                            AppPasswordField(
                              controller: _confirmPasswordController,
                              labelText: 'Confirm Password',
                              obscureText: _obscureText,
                              onToggleObscure: () =>
                                  setState(() => _obscureText = !_obscureText),
                              validator: (value) => Validators.confirmPassword(
                                value,
                                _passwordController.text,
                              ),
                            ),
                            SizedBox(height: 18.h),
                            Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: AppColors.mutedText,
                                  height: 1.5,
                                ),
                                children: const [
                                  TextSpan(
                                    text: 'By continuing you agree to our ',
                                  ),
                                  TextSpan(
                                    text: 'Terms of Service',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  TextSpan(text: ' and '),
                                  TextSpan(
                                    text: 'Privacy Policy.',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 24.h),
                            AppPrimaryButton(
                              text: 'Sign Up',
                              isLoading: state.isLoading,
                              onPressed: _onSignUp,
                            ),
                            SizedBox(height: 20.h),
                            Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Already have an account? ',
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
                                    ).pushNamed(AppRoutes.login),
                                    child: Text(
                                      'Sign In',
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

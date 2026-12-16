import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/auth_background.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../bloc/auth_bloc.dart';
import '../utils/auth_navigation.dart';

/// 6-digit Email OTP verification screen powered by Supabase Auth
/// (`verifyOTP(type: email)` and `resend()`).
///
/// Includes 6 individual digit boxes, a 5-minute expiry countdown,
/// and a 60-second resend cooldown.
class EmailOtpPage extends StatefulWidget {
  final String? email;
  final bool isLoginOtp;

  const EmailOtpPage({
    super.key,
    this.email,
    this.isLoginOtp = false,
  });

  @override
  State<EmailOtpPage> createState() => _EmailOtpPageState();
}

class _EmailOtpPageState extends State<EmailOtpPage> {
  static const int _otpLength = 6;
  static const int _expiryDurationSeconds = 300; // 5 minutes
  static const int _resendCooldownDurationSeconds = 60;

  final TextEditingController _emailController = TextEditingController();
  late final List<TextEditingController> _digitControllers;
  late final List<FocusNode> _digitFocusNodes;

  Timer? _countdownTimer;
  int _expirySeconds = _expiryDurationSeconds;
  int _resendCooldown = _resendCooldownDurationSeconds;
  late bool _otpActive;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    final initialEmail = widget.email?.trim() ?? '';
    _emailController.text = initialEmail;
    _otpActive = initialEmail.isNotEmpty;

    _digitControllers = List.generate(
      _otpLength,
      (_) => TextEditingController(),
    );
    _digitFocusNodes = List.generate(_otpLength, (index) {
      return FocusNode(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              _digitControllers[index].text.isEmpty &&
              index > 0) {
            _digitControllers[index - 1].clear();
            _digitFocusNodes[index - 1].requestFocus();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
      );
    });

    if (_otpActive) {
      _startTimers();
    }
  }

  void _startTimers() {
    _countdownTimer?.cancel();
    setState(() {
      _expirySeconds = _expiryDurationSeconds;
      _resendCooldown = _resendCooldownDurationSeconds;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_expirySeconds <= 0 && _resendCooldown <= 0) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_expirySeconds > 0) _expirySeconds -= 1;
        if (_resendCooldown > 0) _resendCooldown -= 1;
      });
    });
  }

  String get _enteredCode =>
      _digitControllers.map((controller) => controller.text.trim()).join();

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _onDigitChanged(int index, String raw) {
    final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (_inlineError != null) {
      setState(() => _inlineError = null);
    }

    if (digitsOnly.isEmpty) {
      _digitControllers[index].clear();
      setState(() {});
      return;
    }

    // Spread pasted multi-digit OTP across boxes from the current or first box.
    if (digitsOnly.length >= 3) {
      final start = digitsOnly.length >= _otpLength ? 0 : index;
      for (var i = 0; i < _otpLength; i++) {
        if (i + start < _otpLength && i < digitsOnly.length) {
          _digitControllers[start + i].text = digitsOnly[i];
        }
      }
      final nextIndex = (start + digitsOnly.length).clamp(0, _otpLength - 1);
      if (start + digitsOnly.length >= _otpLength) {
        _digitFocusNodes[_otpLength - 1].unfocus();
      } else {
        _digitFocusNodes[nextIndex].requestFocus();
      }
      setState(() {});
      return;
    }

    // If a filled box receives a new keystroke, keep only the newly typed digit.
    final digit = digitsOnly.length == 2
        ? digitsOnly[digitsOnly.length - 1]
        : digitsOnly;
    _digitControllers[index].text = digit;
    _digitControllers[index].selection = const TextSelection.collapsed(
      offset: 1,
    );
    if (index < _otpLength - 1) {
      _digitFocusNodes[index + 1].requestFocus();
    } else {
      _digitFocusNodes[index].unfocus();
    }
    setState(() {});
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text ?? '';
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < _otpLength) {
      if (mounted) {
        AppSnackbar.show(
          context,
          'Copy a 6-digit OTP code first, then tap Paste.',
          isError: true,
        );
      }
      return;
    }
    for (var i = 0; i < _otpLength; i++) {
      _digitControllers[i].text = digits[i];
    }
    _digitFocusNodes.last.unfocus();
    if (mounted) {
      setState(() => _inlineError = null);
    }
  }

  void _clearDigits() {
    for (final controller in _digitControllers) {
      controller.clear();
    }
    if (_digitFocusNodes.isNotEmpty) {
      _digitFocusNodes.first.requestFocus();
    }
  }

  void _resendCode() {
    final email = _emailController.text.trim();
    final emailError = Validators.email(email);
    if (emailError != null) {
      AppSnackbar.show(context, emailError, isError: true);
      return;
    }
    if (widget.isLoginOtp) {
      context.read<AuthBloc>().add(AuthLoginOtpRequested(email));
    } else {
      context.read<AuthBloc>().add(AuthEmailOtpRequested(email));
    }
  }

  void _submitCode() {
    if (_expirySeconds <= 0) {
      setState(() {
        _inlineError =
            'Your OTP code has expired. Tap Resend OTP to get a new 6-digit code.';
      });
      AppSnackbar.show(context, _inlineError!, isError: true);
      return;
    }

    final code = _enteredCode;
    if (code.length != _otpLength) {
      setState(() {
        _inlineError = 'Please enter all 6 digits from your email.';
      });
      AppSnackbar.show(context, _inlineError!, isError: true);
      return;
    }

    context.read<AuthBloc>().add(
          AuthEmailOtpSubmitted(
            email: _emailController.text.trim(),
            code: code,
            isLoginOtp: widget.isLoginOtp,
          ),
        );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _emailController.dispose();
    for (final controller in _digitControllers) {
      controller.dispose();
    }
    for (final node in _digitFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isExpired = _expirySeconds <= 0;

    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == AuthStatus.emailOtpSent ||
              current.status == AuthStatus.emailOtpResent ||
              current.status == AuthStatus.authenticated ||
              current.status == AuthStatus.failure),
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        switch (state.status) {
          case AuthStatus.emailOtpSent:
          case AuthStatus.emailOtpResent:
            setState(() {
              _otpActive = true;
              _inlineError = null;
            });
            _clearDigits();
            _startTimers();
            AppSnackbar.show(
              context,
              state.message ?? 'A 6-digit OTP code has been sent to your email.',
            );
          case AuthStatus.authenticated:
            AppSnackbar.show(context, 'Email verified successfully!');
            AuthNavigation.onAuthenticated(context, state.user);
          case AuthStatus.failure:
            final message =
                state.message ?? 'Invalid or expired OTP. Please try again.';
            setState(() => _inlineError = message);
            AppSnackbar.show(context, message, isError: true);
          default:
            break;
        }
      },
      builder: (context, state) {
        final isLoading = state.isLoading;
        final displayEmail = _emailController.text.trim();

        return Scaffold(
          backgroundColor: AppColors.offWhite,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            leading: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.darkText,
                size: 20,
              ),
            ),
          ),
          extendBodyBehindAppBar: true,
          body: AuthBackground(
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 25.w,
                        vertical: 16.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          StaggeredEntrance(
                            index: 0,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const Icon(
                                    Icons.mark_email_read_outlined,
                                    color: AppColors.primary,
                                    size: 28,
                                  ),
                                ),
                                SizedBox(height: 20.h),
                                Text(
                                  _otpActive
                                      ? (widget.isLoginOtp
                                          ? 'Login with Email OTP'
                                          : 'Verify Your Email')
                                      : 'Email Verification',
                                  style: TextStyle(
                                    fontSize: 26.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkText,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  _otpActive
                                      ? (widget.isLoginOtp
                                          ? 'Enter the 6-digit login code sent to\n$displayEmail'
                                          : 'Enter the 6-digit OTP code sent to\n$displayEmail')
                                      : 'Enter your registered email to receive a 6-digit OTP code.',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    color: AppColors.mutedText,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 28.h),
                          if (!_otpActive) ...[
                            AppTextField(
                              controller: _emailController,
                              labelText: 'Email',
                              hintText: 'Enter your email',
                              keyboardType: TextInputType.emailAddress,
                            ),
                            SizedBox(height: 24.h),
                            AppPrimaryButton(
                              text: 'Send 6-Digit OTP',
                              isLoading: isLoading,
                              onPressed: isLoading ? null : _resendCode,
                            ),
                          ] else ...[
                            StaggeredEntrance(
                              index: 1,
                              child: Row(
                                children: List.generate(_otpLength, (index) {
                                  final hasError = _inlineError != null;
                                  final isFilled =
                                      _digitControllers[index].text.isNotEmpty;
                                  return Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: index == _otpLength - 1 ? 0 : 8.w,
                                      ),
                                      child: Container(
                                        height: 56.h.clamp(46.0, 62.0),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(14.r),
                                          border: Border.all(
                                            color: hasError
                                                ? Colors.red.shade400
                                                : isFilled
                                                    ? AppColors.primary
                                                    : AppColors.borderGray,
                                            width: isFilled || hasError
                                                ? 1.8
                                                : 1.2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: (isFilled
                                                      ? AppColors.primary
                                                      : Colors.black)
                                                  .withValues(alpha: 0.05),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        alignment: Alignment.center,
                                        child: TextField(
                                          controller: _digitControllers[index],
                                          focusNode: _digitFocusNodes[index],
                                          enabled: !isLoading,
                                          textAlign: TextAlign.center,
                                          keyboardType: TextInputType.number,
                                          autofillHints: const [
                                            AutofillHints.oneTimeCode,
                                          ],
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                          ],
                                          style: TextStyle(
                                            fontSize: 20.sp,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.darkestText,
                                          ),
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            enabledBorder: InputBorder.none,
                                            focusedBorder: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                          onChanged: (value) =>
                                              _onDigitChanged(index, value),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                            SizedBox(height: 18.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  size: 16,
                                  color: isExpired
                                      ? Colors.red.shade600
                                      : AppColors.mutedText,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isExpired
                                      ? 'OTP code expired (00:00)'
                                      : 'Code expires in ${_formatDuration(_expirySeconds)}',
                                  style: TextStyle(
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w600,
                                    color: isExpired
                                        ? Colors.red.shade600
                                        : AppColors.mutedText,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                TextButton.icon(
                                  onPressed:
                                      isLoading ? null : _pasteFromClipboard,
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  icon: const Icon(
                                    Icons.content_paste_rounded,
                                    size: 15,
                                    color: AppColors.primary,
                                  ),
                                  label: const Text(
                                    'Paste',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_inlineError != null) ...[
                              SizedBox(height: 14.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 10.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(12.r),
                                  border:
                                      Border.all(color: Colors.red.shade200),
                                ),
                                child: Text(
                                  _inlineError!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.red.shade700,
                                  ),
                                ),
                              ),
                            ],
                            SizedBox(height: 26.h),
                            AppPrimaryButton(
                              text: 'Verify OTP',
                              isLoading: isLoading,
                              onPressed:
                                  isLoading || isExpired ? null : _submitCode,
                            ),
                            SizedBox(height: 16.h),
                            Center(
                              child: _resendCooldown > 0
                                  ? Text(
                                      'Resend OTP in ${_resendCooldown}s',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.mutedText,
                                      ),
                                    )
                                  : TextButton(
                                      onPressed: isLoading ? null : _resendCode,
                                      child: Text(
                                        'Resend OTP',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              "Didn't get the email? Check your Spam or Promotions folder.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                color: AppColors.mutedText,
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
        );
      },
    );
  }
}

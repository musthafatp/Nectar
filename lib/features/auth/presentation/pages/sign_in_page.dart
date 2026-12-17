import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../bloc/auth_bloc.dart';
import '../utils/auth_navigation.dart';

/// Auth entry screen after onboarding — vibrant 3D grocery hero header
/// paired with Continue with Google and Continue with Email actions.
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> with WidgetsBindingObserver {
  bool _isGoogleLoading = false;
  bool _wasBackgrounded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _wasBackgrounded = true;
    } else if (state == AppLifecycleState.resumed && _wasBackgrounded) {
      _wasBackgrounded = false;
      if (!mounted) return;
      final authState = context.read<AuthBloc>().state;
      if (!authState.isLoading && _isGoogleLoading) {
        setState(() => _isGoogleLoading = false);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == AuthStatus.authenticated ||
              current.status == AuthStatus.failure),
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state.status == AuthStatus.authenticated) {
          if (_isGoogleLoading) setState(() => _isGoogleLoading = false);
          AuthNavigation.onAuthenticated(context, state.user);
        } else if (state.status == AuthStatus.failure) {
          if (_isGoogleLoading) setState(() => _isGoogleLoading = false);
          AppSnackbar.show(
            context,
            state.message ?? 'Google sign-in failed. Please try again.',
            isError: true,
          );
        }
      },
      builder: (context, state) {
        final isGoogleBusy = _isGoogleLoading || state.isLoading;
        return Scaffold(
          backgroundColor: const Color(0xFFF3F8F4),
          body: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HeroCanopy(
                          height: (constraints.maxHeight * 0.42).clamp(
                            220.0,
                            360.0,
                          ),
                        ),
                        Transform.translate(
                          offset: Offset(0, -24.h),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: StaggeredEntrance(
                              index: 1,
                              child: Container(
                                padding: EdgeInsets.fromLTRB(
                                  22.w,
                                  24.h,
                                  22.w,
                                  22.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(30.r),
                                  border: Border.all(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.12),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF144B2A)
                                          .withValues(alpha: 0.10),
                                      blurRadius: 34,
                                      offset: const Offset(0, 16),
                                    ),
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Fresh groceries,\ndelivered in minutes',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 23.sp,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.darkestText,
                                        height: 1.18,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      'Choose how you’d like to continue and start filling your basket.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        color: AppColors.mutedText,
                                        height: 1.4,
                                      ),
                                    ),
                                    SizedBox(height: 16.h),
                                    Row(
                                      children: [
                                        const Expanded(
                                          child: _PerkBadge(
                                            icon: Icons.eco_rounded,
                                            title: 'Farm Fresh',
                                            bgColor: Color(0xFFEAF7EE),
                                            accentColor: AppColors.primary,
                                          ),
                                        ),
                                        SizedBox(width: 10.w),
                                        const Expanded(
                                          child: _PerkBadge(
                                            icon: Icons.bolt_rounded,
                                            title: '60 Min Drop',
                                            bgColor: Color(0xFFFFF3E8),
                                            accentColor: Color(0xFFE67E22),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 22.h),
                                    _ActionGradientButton(
                                      label: 'Continue with Google',
                                      isLoading: isGoogleBusy,
                                      gradientColors: const [
                                        Color(0xFF5383EC),
                                        Color(0xFF3B6FD9),
                                      ],
                                      shadowColor: AppColors.googleBlue,
                                      leading: Container(
                                        width: 30,
                                        height: 30,
                                        padding: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(9),
                                        ),
                                        child: Image.asset(
                                          AppAssets.google,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                      onPressed: isGoogleBusy
                                          ? null
                                          : () {
                                              setState(
                                                () => _isGoogleLoading = true,
                                              );
                                              context.read<AuthBloc>().add(
                                                    const AuthGoogleSignInRequested(),
                                                  );
                                            },
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 14.h,
                                      ),
                                      child: Row(
                                        children: [
                                          const Expanded(
                                            child: Divider(
                                              color: AppColors.borderGray,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                            ),
                                            child: Text(
                                              'or',
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.mutedText,
                                              ),
                                            ),
                                          ),
                                          const Expanded(
                                            child: Divider(
                                              color: AppColors.borderGray,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    _ActionGradientButton(
                                      label: 'Continue with Email',
                                      isLoading: false,
                                      gradientColors: const [
                                        Color(0xFF5EC282),
                                        Color(0xFF3E9C61),
                                      ],
                                      shadowColor: AppColors.primary,
                                      leading: Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.2),
                                          borderRadius:
                                              BorderRadius.circular(9),
                                        ),
                                        child: const Icon(
                                          Icons.mail_rounded,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                      onPressed: isGoogleBusy
                                          ? null
                                          : () => Navigator.of(
                                                context,
                                              ).pushNamed(AppRoutes.login),
                                    ),
                                    SizedBox(height: 10.h),
                                    Center(
                                      child: TextButton(
                                        onPressed: isGoogleBusy
                                            ? null
                                            : () =>
                                                AuthNavigation.continueAsGuest(
                                                    context),
                                        child: Text(
                                          'Visit without signing in',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 20.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.lock_outline_rounded,
                                size: 15,
                                color: AppColors.mutedText,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Secure checkout • Easy order tracking',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.mutedText,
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
        );
      },
    );
  }
}

class _HeroCanopy extends StatelessWidget {
  final double height;

  const _HeroCanopy({required this.height});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(38.r)),
      child: Container(
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1F6E43),
              Color(0xFF42A569),
              Color(0xFF57BA7B),
            ],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: 0.16,
              child: Image.asset(
                AppAssets.signIn,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: -40,
              right: -30,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
            ),
            Positioned(
              bottom: -20,
              left: -40,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Center(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 34.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Floating3DItem(
                            floatDistance: 5,
                            tiltAngle: 0.08,
                            duration: const Duration(milliseconds: 2600),
                            child: _FloatingFruitOrb(
                              asset: AppAssets.redApple,
                              size: 46,
                            ),
                          ),
                          SizedBox(width: 18.w),
                          Floating3DItem(
                            floatDistance: 7,
                            tiltAngle: 0.05,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.55),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 24,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(22),
                                child: Image.asset(
                                  AppAssets.appIcon,
                                  width: 78,
                                  height: 78,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 18.w),
                          Floating3DItem(
                            floatDistance: 5,
                            tiltAngle: -0.08,
                            duration: const Duration(milliseconds: 3000),
                            child: _FloatingFruitOrb(
                              asset: AppAssets.valenciaOrange,
                              size: 46,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14.h),
                      Text(
                        'Nectar Market',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        'Fresh produce, pantry staples & organic picks',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          color: Colors.white.withValues(alpha: 0.88),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingFruitOrb extends StatelessWidget {
  final String asset;
  final double size;

  const _FloatingFruitOrb({required this.asset, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Image.asset(asset, fit: BoxFit.contain),
    );
  }
}

class _PerkBadge extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color bgColor;
  final Color accentColor;

  const _PerkBadge({
    required this.icon,
    required this.title,
    required this.bgColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: accentColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionGradientButton extends StatelessWidget {
  final String label;
  final List<Color> gradientColors;
  final Color shadowColor;
  final Widget leading;
  final bool isLoading;
  final VoidCallback? onPressed;

  const _ActionGradientButton({
    required this.label,
    required this.gradientColors,
    required this.shadowColor,
    required this.leading,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tactile3DPress(
      onTap: isLoading ? null : onPressed,
      child: Container(
        height: 58.h.clamp(48.0, 64.0),
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withValues(alpha: 0.30),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: isLoading
            ? const Center(
                child: SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                ),
              )
            : Row(
                children: [
                  leading,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ),
      ),
    );
  }
}

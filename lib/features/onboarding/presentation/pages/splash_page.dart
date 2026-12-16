import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

/// Animated splash that also acts as the auth gate: once the fade
/// animation finishes *and* the first auth state arrives, it routes
/// to Main (signed in) or Onboarding (signed out). Previously it
/// always went to Onboarding after a fixed delay.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _tiltAnimation;

  bool _animationDone = false;
  bool _authResolved = false;
  bool _navigated = false;
  Timer? _fallbackTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _animationDone = true;
          _maybeNavigate();
        }
      });
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
      ),
    );
    _scaleAnimation = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOutBack),
      ),
    );
    _tiltAnimation = Tween<double>(begin: 0.24, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _controller.forward();

    // Safety net: never trap the user on the splash screen.
    _fallbackTimer = Timer(const Duration(seconds: 6), () {
      _authResolved = true;
      _maybeNavigate();
    });

    final initialStatus = context.read<AuthBloc>().state.status;
    if (initialStatus == AuthStatus.authenticated ||
        initialStatus == AuthStatus.unauthenticated) {
      _authResolved = true;
    }
  }

  void _maybeNavigate() {
    if (_navigated || !_animationDone || !_authResolved || !mounted) return;
    _navigated = true;
    final status = context.read<AuthBloc>().state.status;
    final targetRoute = status == AuthStatus.authenticated
        ? AppRoutes.main
        : AppRoutes.onboarding;
    Navigator.of(context).pushNamedAndRemoveUntil(
      targetRoute,
      (route) => false,
    );
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          current.status == AuthStatus.authenticated ||
          current.status == AuthStatus.unauthenticated,
      listener: (context, state) {
        _authResolved = true;
        _maybeNavigate();
      },
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final transform = Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(_tiltAnimation.value)
              ..scaleByDouble(
                _scaleAnimation.value,
                _scaleAnimation.value,
                1.0,
                1.0,
              );
            return Opacity(
              opacity: _fadeAnimation.value.clamp(0.0, 1.0),
              child: Transform(
                alignment: Alignment.center,
                transform: transform,
                child: child,
              ),
            );
          },
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.22),
                            blurRadius: 28,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: Image.asset(
                          AppAssets.appIcon,
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Image.asset(AppAssets.nectarLogo, width: 220.w),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Soft pastel top-and-bottom atmospheric backdrop matching the Figma auth,
/// location, verification, and order-accepted screens.
class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: AppColors.offWhite),
        ),
        Positioned(
          top: -90,
          left: -70,
          child: _GlowBlob(
            size: 260,
            color: const Color(0xFFE7F6EC).withValues(alpha: 0.75),
          ),
        ),
        Positioned(
          top: -70,
          right: -60,
          child: _GlowBlob(
            size: 250,
            color: const Color(0xFFFDECE5).withValues(alpha: 0.75),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -60,
          child: _GlowBlob(
            size: 260,
            color: const Color(0xFFEAEAFD).withValues(alpha: 0.65),
          ),
        ),
        Positioned(
          bottom: -90,
          right: -60,
          child: _GlowBlob(
            size: 240,
            color: const Color(0xFFFCEEE6).withValues(alpha: 0.65),
          ),
        ),
        child,
      ],
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowBlob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

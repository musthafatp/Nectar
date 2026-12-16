import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Smooth entrance animation combining opacity, vertical slide, and a subtle
/// 3D perspective settle (`rotateX`) using [TweenAnimationBuilder] so no manual
/// timers or controllers can leak across route disposals.
class StaggeredEntrance extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration duration;
  final double offsetY;

  const StaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 280),
    this.offsetY = 14,
  });

  @override
  Widget build(BuildContext context) {
    final delayFraction = (index.clamp(0, 4) * 0.05);
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: Duration(
          milliseconds: (duration.inMilliseconds * (1 + delayFraction)).round(),
        ),
        curve: Interval(
          delayFraction.clamp(0.0, 0.3),
          1.0,
          curve: Curves.easeOutCubic,
        ),
        builder: (context, value, child) {
          final inverse = 1 - value;
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..translateByDouble(0.0, offsetY * inverse, 0.0, 1.0)
            ..rotateX(0.06 * inverse);
          return Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: Transform(
              alignment: Alignment.center,
              transform: transform,
              child: child,
            ),
          );
        },
        child: child,
      ),
    );
  }
}

/// Interactive 3D perspective tilt + scale press wrapper.
///
/// Tilts slightly toward the user's touch point in 3D space (`Matrix4`
/// perspective) and compresses smoothly on tap.
class Tactile3DPress extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final double maxTilt;

  const Tactile3DPress({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.965,
    this.maxTilt = 0.06,
  });

  @override
  State<Tactile3DPress> createState() => _Tactile3DPressState();
}

class _Tactile3DPressState extends State<Tactile3DPress> {
  bool _pressed = false;
  Offset _normalizedOffset = Offset.zero;

  void _updatePointer(Offset localPosition) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || box.size.isEmpty) return;
    final dx = ((localPosition.dx / box.size.width) - 0.5) * 2;
    final dy = ((localPosition.dy / box.size.height) - 0.5) * 2;
    final clampedX = dx.clamp(-1.0, 1.0);
    final clampedY = dy.clamp(-1.0, 1.0);
    if ((clampedX - _normalizedOffset.dx).abs() < 0.04 &&
        (clampedY - _normalizedOffset.dy).abs() < 0.04) {
      return;
    }
    setState(() {
      _normalizedOffset = Offset(clampedX, clampedY);
    });
  }

  void _reset() {
    if (_pressed || _normalizedOffset != Offset.zero) {
      setState(() {
        _pressed = false;
        _normalizedOffset = Offset.zero;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final targetScale = _pressed ? widget.pressedScale : 1.0;
    final tiltX = _pressed ? -_normalizedOffset.dy * widget.maxTilt : 0.0;
    final tiltY = _pressed ? _normalizedOffset.dx * widget.maxTilt : 0.0;

    final animated = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        setState(() => _pressed = true);
        _updatePointer(event.localPosition);
      },
      onPointerMove: (event) => _updatePointer(event.localPosition),
      onPointerUp: (_) => _reset(),
      onPointerCancel: (_) => _reset(),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 1.0, end: targetScale),
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        builder: (context, scale, child) {
          final progress =
              (1.0 - scale) / (1.0 - widget.pressedScale).clamp(0.001, 1.0);
          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..rotateX(tiltX * progress)
            ..rotateY(tiltY * progress)
            ..scaleByDouble(scale, scale, 1.0, 1.0);
          return Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: child,
          );
        },
        child: widget.child,
      ),
    );

    if (widget.onTap == null) return animated;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: widget.onTap,
      child: animated,
    );
  }
}

/// Gentle continuous 3D levitation + subtle perspective sway for hero
/// illustrations and product showcase imagery.
class Floating3DItem extends StatefulWidget {
  final Widget child;
  final double floatDistance;
  final double tiltAngle;
  final Duration duration;
  final bool showShadow;

  const Floating3DItem({
    super.key,
    required this.child,
    this.floatDistance = 7,
    this.tiltAngle = 0.04,
    this.duration = const Duration(milliseconds: 2800),
    this.showShadow = false,
  });

  @override
  State<Floating3DItem> createState() => _Floating3DItemState();
}

class _Floating3DItemState extends State<Floating3DItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final wave = math.sin(_controller.value * math.pi);
          final sway = math.cos(_controller.value * math.pi);
          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..translateByDouble(0.0, -widget.floatDistance * wave, 0.0, 1.0)
            ..rotateY(widget.tiltAngle * sway)
            ..rotateX(widget.tiltAngle * 0.5 * wave);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform(
                alignment: Alignment.center,
                transform: matrix,
                child: child,
              ),
              if (widget.showShadow) ...[
                const SizedBox(height: 6),
                Opacity(
                  opacity: (0.22 - 0.08 * wave).clamp(0.05, 0.25),
                  child: Container(
                    width: 96 - 14 * wave,
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black54,
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
        child: widget.child,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import 'motion_widgets.dart';

/// Full-width primary button matching the Figma 67px / 19px-radius button
/// component with a built-in loading state and subtle 3D depth.
class AppPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const AppPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.height = 67,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height.h < 48 ? 48.0 : height.h;
    final bg = backgroundColor ?? AppColors.primary;
    final fg = foregroundColor ?? const Color(0xFFFFF9FF);
    final enabled = !isLoading && onPressed != null;

    return Tactile3DPress(
      pressedScale: enabled ? 0.975 : 1.0,
      maxTilt: enabled ? 0.03 : 0.0,
      child: Container(
        width: double.infinity,
        height: effectiveHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19.r),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: bg.withValues(alpha: 0.28),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(19.r),
            ),
            textStyle: TextStyle(
              fontSize: 18.sp.clamp(14.0, 20.0),
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: isLoading ? null : onPressed,
          child: isLoading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: fg,
                  ),
                )
              : Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
      ),
    );
  }
}

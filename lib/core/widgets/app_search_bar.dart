import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';

/// Rounded `#F2F3F2` search bar matching the Figma Home, Explore, and Search screens.
class AppSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final String hintText;
  final bool readOnly;
  final bool autofocus;
  final bool showClearButton;

  const AppSearchBar({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onClear,
    this.hintText = 'Search Store',
    this.readOnly = false,
    this.autofocus = false,
    this.showClearButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      readOnly: readOnly,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.darkText,
      ),
      decoration: InputDecoration(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: Color(0xFF181B19),
          size: 22,
        ),
        suffixIcon: showClearButton
            ? IconButton(
                icon: const Icon(
                  Icons.cancel,
                  color: Color(0xFFC4C4C4),
                  size: 18,
                ),
                onPressed: onClear,
              )
            : null,
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.mutedText,
        ),
        contentPadding: EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 12.w,
        ),
      ),
    );

    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.surfaceGray,
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: readOnly && onTap != null
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: IgnorePointer(child: field),
            )
          : field,
    );
  }
}

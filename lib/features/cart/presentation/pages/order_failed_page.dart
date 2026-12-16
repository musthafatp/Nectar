import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../main_shell/presentation/cubit/navigation_cubit.dart';

/// Figma "Oops! Order Failed" screen, shown when checkout fails.
class OrderFailedPage extends StatelessWidget {
  final String? message;

  const OrderFailedPage({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.45),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 20.h),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: StaggeredEntrance(
                offsetY: 22,
                child: Container(
                  padding: EdgeInsets.fromLTRB(25.w, 16.h, 25.w, 28.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18.r),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x26000000),
                        blurRadius: 28,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.darkText,
                            size: 24,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Center(
                        child: Floating3DItem(
                          floatDistance: 5,
                          tiltAngle: 0.05,
                          child: Container(
                            width: 170,
                            height: 170,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primarySoftBackground,
                            ),
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              size: 86,
                              color: AppColors.starRating,
                            ),
                          ),
                        ),
                      ),
                    SizedBox(height: 36.h),
                    Text(
                      'Oops! Order Failed',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      message ?? 'Something went terribly wrong.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.mutedText,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: 44.h),
                    AppPrimaryButton(
                      text: 'Please Try Again',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    SizedBox(height: 10.h),
                    TextButton(
                      onPressed: () {
                        context.read<NavigationCubit>().setTab(
                              ShellTabs.shop,
                            );
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        'Back to home',
                        style: TextStyle(
                          fontSize: 18.sp,
                          color: AppColors.darkText,
                          fontWeight: FontWeight.w600,
                        ),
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
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/auth_background.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../main_shell/presentation/cubit/navigation_cubit.dart';

/// Figma "Your Order has been accepted" screen, shown after a
/// successful checkout.
class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key});

  void _goToTab(BuildContext context, int tab) {
    context.read<NavigationCubit>().setTab(tab);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: AuthBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 25.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 210,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              top: 12,
                              left: 110,
                              child: _ConfettiDot(
                                size: 12,
                                color: AppColors.primary,
                              ),
                            ),
                            Positioned(
                              top: 28,
                              right: 85,
                              child: _ConfettiDot(
                                size: 10,
                                color: AppColors.starRating,
                              ),
                            ),
                            Positioned(
                              bottom: 24,
                              left: 72,
                              child: _ConfettiDot(
                                size: 14,
                                color: AppColors.chipOrange,
                              ),
                            ),
                            Positioned(
                              bottom: 18,
                              right: 98,
                              child: _ConfettiDot(
                                size: 11,
                                color: const Color(0xFF7B61FF),
                              ),
                            ),
                            Floating3DItem(
                              floatDistance: 6,
                              tiltAngle: 0.05,
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      AppColors.primary.withValues(alpha: 0.14),
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: 108,
                                  height: 108,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primary,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.35),
                                        blurRadius: 24,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 56,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 28.h),
                      StaggeredEntrance(
                        index: 1,
                        child: Text(
                          'Your Order has been accepted',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkText,
                            height: 1.2,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      StaggeredEntrance(
                        index: 2,
                        child: Text(
                          'Your items have been placed and are on\n'
                          'their way to being processed',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: AppColors.mutedText,
                            height: 1.5,
                          ),
                        ),
                      ),
                      SizedBox(height: 60.h),
                      StaggeredEntrance(
                        index: 3,
                        child: AppPrimaryButton(
                          text: 'Track Order',
                          onPressed: () =>
                              _goToTab(context, ShellTabs.account),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      TextButton(
                        onPressed: () => _goToTab(context, ShellTabs.shop),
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

class _ConfettiDot extends StatelessWidget {
  final double size;
  final Color color;

  const _ConfettiDot({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

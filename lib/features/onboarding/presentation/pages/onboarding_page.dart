import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app/routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/motion_widgets.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFCFC),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(AppAssets.onboarding, fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.35, 0.72, 1.0],
                  colors: [
                    Colors.transparent,
                    const Color(0xFF0E1727).withValues(alpha: 0.45),
                    const Color(0xFF0E1727).withValues(alpha: 0.72),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(30.w, 24.h, 30.w, 56.h),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Floating3DItem(
                              floatDistance: 5,
                              tiltAngle: 0.06,
                              child: Image.asset(
                                AppAssets.nectar,
                                width: 48,
                                height: 56,
                              ),
                            ),
                            SizedBox(height: 24.h),
                            StaggeredEntrance(
                              index: 1,
                              child: Text(
                                'Welcome\nto our store',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 44.sp.clamp(28.0, 48.0),
                                  fontWeight: FontWeight.w600,
                                  height: 1.08,
                                ),
                              ),
                            ),
                            SizedBox(height: 14.h),
                            StaggeredEntrance(
                              index: 2,
                              child: Text(
                                'Get your groceries in as fast as one hour',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: 16.sp.clamp(13.0, 17.0),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            SizedBox(height: 36.h),
                            StaggeredEntrance(
                              index: 3,
                              child: AppPrimaryButton(
                                text: 'Get Started',
                                height: 67,
                                onPressed: () => Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.signIn),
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
        ],
      ),
    );
  }
}

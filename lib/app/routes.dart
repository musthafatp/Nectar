import 'package:flutter/material.dart';

import '../features/auth/presentation/pages/email_otp_page.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/reset_password_page.dart';
import '../features/auth/presentation/pages/select_location_page.dart';
import '../features/auth/presentation/pages/sign_in_page.dart';
import '../features/auth/presentation/pages/sign_up_page.dart';
import '../features/catalog/domain/entities/product.dart';
import '../features/explore/presentation/pages/beverages_page.dart';
import '../features/explore/presentation/pages/category_placeholder_page.dart';
import '../features/explore/presentation/pages/search_page.dart';
import '../features/main_shell/presentation/pages/main_shell_page.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../features/product_detail/presentation/pages/product_detail_page.dart';

/// Named routes, replacing the `MaterialPageRoute` calls scattered
/// through every old page.
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String signIn = '/sign-in';
  static const String emailOtp = '/email-otp';
  static const String selectLocation = '/select-location';
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String main = '/main';
  static const String beverages = '/beverages';
  static const String search = '/search';
  static const String categoryPlaceholder = '/category';
  static const String productDetail = '/product-detail';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return _page(const OnboardingPage(), settings);
      case signIn:
        return _page(const SignInPage(), settings);
      case emailOtp:
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          return _page(
            EmailOtpPage(
              email: args['email'] as String?,
              isLoginOtp: (args['isLoginOtp'] as bool?) ?? false,
            ),
            settings,
          );
        }
        return _page(
          EmailOtpPage(email: args as String?),
          settings,
        );
      case selectLocation:
        return _page(const SelectLocationPage(), settings);
      case login:
        return _page(const LoginPage(), settings);
      case signUp:
        return _page(const SignUpPage(), settings);
      case forgotPassword:
        return _page(const ForgotPasswordPage(), settings);
      case resetPassword:
        final args = settings.arguments as Map<String, dynamic>?;
        return _page(
          ResetPasswordPage(
            email: args?['email'] as String?,
            arrivedViaDeepLink: (args?['arrivedViaDeepLink'] as bool?) ?? true,
          ),
          settings,
        );
      case main:
        return _page(const MainShellPage(), settings);
      case beverages:
        return _page(
          BeveragesPage(query: settings.arguments as String?),
          settings,
        );
      case search:
        return _page(
          SearchPage(initialQuery: settings.arguments as String?),
          settings,
        );
      case categoryPlaceholder:
        return _page(
          CategoryPlaceholderPage(
            title: settings.arguments as String? ?? 'Category',
          ),
          settings,
        );
      case productDetail:
        return _page(
          ProductDetailPage(product: settings.arguments as Product),
          settings,
        );
      default:
        if (settings.name != null &&
            settings.name!.contains('reset-password')) {
          return _page(
            const ResetPasswordPage(arrivedViaDeepLink: true),
            settings,
          );
        }
        if (settings.name != null && settings.name!.contains('google-auth')) {
          return _page(const SignInPage(), settings);
        }
        return _page(const OnboardingPage(), settings);
    }
  }

  static PageRouteBuilder<dynamic> _page(
    Widget child,
    RouteSettings settings,
  ) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 340),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final offsetTween = Tween<Offset>(
          begin: const Offset(0.05, 0.02),
          end: Offset.zero,
        );
        final scaleTween = Tween<double>(begin: 0.97, end: 1.0);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: offsetTween.animate(curved),
            child: ScaleTransition(
              scale: scaleTween.animate(curved),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

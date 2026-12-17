import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes.dart';
import '../../../main_shell/presentation/cubit/navigation_cubit.dart';
import '../../domain/entities/app_user.dart';
import '../bloc/auth_bloc.dart';

/// Where to go after a successful sign-in/up:
///
/// - First-time user (`isNewUser`, from the sign-in operation's own
///   emission): location setup, which continues to Main on save.
/// - Returning / Google users: straight to Main (Home tab), clearing
///   the auth stack.
///
/// Page listeners are transition-guarded, so the auth-state stream's
/// later emission (which reports `isNewUser == false`) does not
/// navigate a second time.
abstract final class AuthNavigation {
  static void onAuthenticated(BuildContext context, AppUser? user) {
    if (user?.isNewUser == true) {
      Navigator.of(context).pushNamed(AppRoutes.selectLocation);
    } else {
      try {
        context.read<NavigationCubit>().setTab(ShellTabs.shop);
      } catch (_) {
        // Optional in minimal widget tests that omit NavigationCubit.
      }
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
    }
  }

  /// Guest browsing: enter Main (Shop tab) without signing in.
  /// Restricted actions (add to cart/favourite, checkout) prompt
  /// via [ensureLoggedIn] instead.
  static void continueAsGuest(BuildContext context) {
    try {
      context.read<NavigationCubit>().setTab(ShellTabs.shop);
    } catch (_) {
      // Optional in minimal widget tests that omit NavigationCubit.
    }
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
  }

  /// Returns true when signed in. When browsing as guest, shows a
  /// "Please Login" dialog (Login goes to the SignIn page) and
  /// returns false so callers skip the action.
  static bool ensureLoggedIn(BuildContext context) {
    bool signedIn;
    try {
      signedIn = context.read<AuthBloc>().state.user != null;
    } catch (_) {
      // No AuthBloc provided (e.g. minimal widget tests): don't block.
      return true;
    }
    if (signedIn) return true;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Please Login'),
        content: const Text(
          'Please login to continue. You need to login to make or '
          'add anything in the app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pushNamed(AppRoutes.signIn);
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
    return false;
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes.dart';
import '../../../main_shell/presentation/cubit/navigation_cubit.dart';
import '../../domain/entities/app_user.dart';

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
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/cart/presentation/bloc/cart_bloc.dart';
import '../features/favourites/presentation/bloc/favourites_bloc.dart';
import '../features/onboarding/presentation/pages/splash_page.dart';
import 'routes.dart';

/// Root widget. Connects auth user transitions to user-scoped Cart/Favourites
/// persistence and handles password-recovery deep links globally.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.user?.id != current.user?.id &&
              current.status != AuthStatus.loading,
          listener: (context, state) {
            final userId = state.user?.id;
            context.read<CartBloc>().add(CartUserChanged(userId));
            context.read<FavouritesBloc>().add(FavouritesUserChanged(userId));
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == AuthStatus.passwordRecovery,
          listener: (context, state) {
            _navigatorKey.currentState?.pushNamed(
              AppRoutes.resetPassword,
              arguments: const {'arrivedViaDeepLink': true},
            );
          },
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        builder: (context, child) => MaterialApp(
          navigatorKey: _navigatorKey,
          title: 'Nectar',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const SplashPage(),
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
  }
}

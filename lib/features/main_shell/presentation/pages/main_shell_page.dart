import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../explore/presentation/pages/explore_page.dart';
import '../../../favourites/presentation/pages/favourites_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../cubit/navigation_cubit.dart';

/// Bottom-navigation shell (the old `widgets/main_tab_view.dart`).
///
/// Uses an [IndexedStack] driven by [NavigationCubit] instead of a
/// `TabBarView`, so tab pages keep their state and a tab switch
/// doesn't rebuild the whole tree. Also reacts to sign-out by
/// returning to the SignIn page, and shows a badge on the Cart tab.
///
/// [NavigationCubit] itself is provided at the app root (see
/// `main.dart`) so pushed routes like product detail can switch
/// tabs; this widget only resets the tab to Shop for the new session.
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<NavigationCubit>().setTab(ShellTabs.shop);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.user != null && current.status == AuthStatus.unauthenticated,
      listener: (context, state) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.signIn,
          (route) => false,
        );
      },
      child: const _MainShellView(),
    );
  }
}

class _MainShellView extends StatelessWidget {
  const _MainShellView();

  static const List<Widget> _pages = [
    HomePage(),
    ExplorePage(),
    CartPage(),
    FavouritesPage(),
    AccountPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      // Ignore transient loading states (user is null there)
      // so the gate never flashes the shell mid-request.
      buildWhen: (previous, current) =>
          current.status != AuthStatus.loading &&
          (previous.user != current.user || previous.status != current.status),
      builder: (context, authState) {
        return BlocBuilder<NavigationCubit, int>(
          builder: (context, selectedIndex) {
            return Scaffold(
              body: IndexedStack(
                index: selectedIndex,
                children: List.generate(
                  _pages.length,
                  (index) => AnimatedOpacity(
                    opacity: selectedIndex == index ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: AnimatedScale(
                      scale: selectedIndex == index ? 1.0 : 0.98,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: _pages[index],
                    ),
                  ),
                ),
              ),
              bottomNavigationBar: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x17555E58),
                      blurRadius: 15,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                  child: BottomNavigationBar(
                    type: BottomNavigationBarType.fixed,
                    backgroundColor: Colors.white,
                    elevation: 0,
                    currentIndex: selectedIndex,
                    onTap: context.read<NavigationCubit>().setTab,
                    selectedItemColor: AppColors.primary,
                    unselectedItemColor: AppColors.darkText,
                    selectedLabelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    items: [
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.storefront_outlined),
                        activeIcon: Icon(Icons.storefront),
                        label: 'Shop',
                      ),
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.manage_search_rounded),
                        label: 'Explore',
                      ),
                      BottomNavigationBarItem(
                        icon: BlocBuilder<CartBloc, CartState>(
                          buildWhen: (previous, current) =>
                              previous.totalQuantity != current.totalQuantity,
                          builder: (context, state) {
                            return Badge(
                              isLabelVisible: state.totalQuantity > 0,
                              label: Text('${state.totalQuantity}'),
                              backgroundColor: AppColors.primary,
                              child: const Icon(Icons.shopping_cart_outlined),
                            );
                          },
                        ),
                        label: 'Cart',
                      ),
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.favorite_border),
                        activeIcon: Icon(Icons.favorite),
                        label: 'Favourite',
                      ),
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.person_outline),
                        activeIcon: Icon(Icons.person),
                        label: 'Account',
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

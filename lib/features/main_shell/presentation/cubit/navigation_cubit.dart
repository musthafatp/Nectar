import 'package:flutter_bloc/flutter_bloc.dart';

/// Tab indices for the main shell, matching the Figma bottom bar order:
/// 0 Shop · 1 Explore · 2 Cart · 3 Favourite · 4 Account.
abstract final class ShellTabs {
  static const int shop = 0;
  static const int explore = 1;
  static const int cart = 2;
  static const int favourites = 3;
  static const int account = 4;
}

/// Drives the bottom navigation. Pages (e.g. Home search bar,
/// Favourites "add all") switch tabs through this instead of
/// pushing a second copy of the Cart page onto the stack.
class NavigationCubit extends Cubit<int> {
  NavigationCubit() : super(ShellTabs.shop);

  void setTab(int index) {
    if (index != state) emit(index);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cached_product_image.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../auth/presentation/utils/auth_navigation.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../main_shell/presentation/cubit/navigation_cubit.dart';
import '../bloc/favourites_bloc.dart';

class FavouritesPage extends StatelessWidget {
  const FavouritesPage({super.key});

  void _addAllToCart(BuildContext context, List<Product> items) {
    if (items.isEmpty) return;
    if (!AuthNavigation.ensureLoggedIn(context)) return;
    context.read<CartBloc>().add(CartItemsAdded(items));
    context.read<FavouritesBloc>().add(const FavouritesCleared());
    AppSnackbar.show(context, 'All items added to cart!');
    // Switch to the Cart tab instead of pushing a second Cart page.
    context.read<NavigationCubit>().setTab(ShellTabs.cart);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesBloc, FavouritesState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            title: Text(
              'Favourite',
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1),
            ),
          ),
          body: state.items.isEmpty
              ? const EmptyState(
                  icon: Icons.favorite_outline,
                  message: 'No favourite items yet!',
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            padding: EdgeInsets.symmetric(vertical: 8.h),
                            itemCount: state.items.length,
                            separatorBuilder: (context, index) => Padding(
                              padding: EdgeInsets.symmetric(horizontal: 25.w),
                              child: const Divider(height: 1),
                            ),
                            itemBuilder: (context, index) {
                              final product = state.items[index];
                              return StaggeredEntrance(
                                index: index,
                                child: ListTile(
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 25.w,
                                    vertical: 14.h,
                                  ),
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(12.r),
                                    child: CachedProductImage(
                                      imageUrl: product.image,
                                      height: 55.h,
                                      width: 55.w,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  title: Text(
                                    product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16.sp,
                                      color: AppColors.darkText,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: EdgeInsets.only(top: 4.h),
                                    child: Text(
                                      product.quantity,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: AppColors.mutedText,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '\$${product.price.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16.sp,
                                          color: AppColors.darkText,
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      const Icon(
                                        Icons.chevron_right,
                                        color: AppColors.darkText,
                                      ),
                                    ],
                                  ),
                                  onTap: () => Navigator.of(context).pushNamed(
                                    AppRoutes.productDetail,
                                    arguments: product,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.fromLTRB(
                            25.w,
                            12.h,
                            25.w,
                            20.h,
                          ),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              top: BorderSide(color: AppColors.borderGray),
                            ),
                          ),
                          child: AppPrimaryButton(
                            text: 'Add All To Cart',
                            onPressed: () =>
                                _addAllToCart(context, state.items),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

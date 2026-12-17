import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cached_product_image.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../auth/presentation/utils/auth_navigation.dart';
import '../../domain/entities/cart_item.dart';
import '../bloc/cart_bloc.dart';
import '../widgets/checkout_bottom_sheet.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Checkout feedback (success/failure screens) is handled by
    // the checkout bottom sheet, not here.
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            title: Text(
              'My Cart',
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
          body: state.isEmpty
              ? const EmptyState(
                  icon: Icons.shopping_cart_outlined,
                  message:
                      'Your cart is empty.\nAdd some groceries to get started!',
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            padding: EdgeInsets.symmetric(vertical: 8.h),
                            itemCount: state.itemList.length,
                            separatorBuilder: (context, index) => Padding(
                              padding: EdgeInsets.symmetric(horizontal: 25.w),
                              child: const Divider(),
                            ),
                            itemBuilder: (context, index) {
                              final item = state.itemList[index];
                              return StaggeredEntrance(
                                index: index,
                                child: _CartItemTile(item: item),
                              );
                            },
                          ),
                        ),
                        _CheckoutBar(state: state),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItem item;

  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CartBloc>();
    final product = item.product;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 18.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: CachedProductImage(
              imageUrl: product.image,
              height: 70.h.clamp(54.0, 82.0),
              width: 70.h.clamp(54.0, 82.0),
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 18.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                          color: AppColors.darkText,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => bloc.add(CartItemRemoved(product.id)),
                      child: const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Icon(
                          Icons.close,
                          color: Color(0xFFB3B3B3),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  product.quantity.isNotEmpty
                      ? product.quantity
                      : '\$${product.price.toStringAsFixed(2)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.mutedText,
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    _SquareIconButton(
                      icon: Icons.remove,
                      color: const Color(0xFFB3B3B3),
                      onPressed: () =>
                          bloc.add(CartItemDecremented(product.id)),
                    ),
                    SizedBox(
                      width: 38,
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          transitionBuilder: (child, anim) => ScaleTransition(
                            scale: anim,
                            child: child,
                          ),
                          child: Text(
                            '${item.quantity}',
                            key: ValueKey<int>(item.quantity),
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkText,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _SquareIconButton(
                      icon: Icons.add,
                      color: AppColors.primary,
                      onPressed: () =>
                          bloc.add(CartItemIncremented(product.id)),
                    ),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        '\$${item.total.toStringAsFixed(2)}',
                        key: ValueKey<double>(item.total),
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _SquareIconButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(17.r),
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17.r),
          border: Border.all(color: AppColors.borderGray),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  final CartState state;

  const _CheckoutBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final buttonHeight = 67.h < 48 ? 48.0 : 67.h;
    return Container(
      padding: EdgeInsets.fromLTRB(25.w, 12.h, 25.w, 20.h),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.borderGray)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: buttonHeight,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(19.r),
            ),
          ),
          onPressed: state.isCheckingOut
              ? null
              : () {
                  if (!AuthNavigation.ensureLoggedIn(context)) return;
                  showCheckoutBottomSheet(context);
                },
          child: state.isCheckingOut
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Stack(
                  alignment: Alignment.center,
                  children: [
                    Center(
                      child: Text(
                        'Go to Checkout',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.offWhite,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 3,
                          horizontal: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDarkBadge,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '\$${state.totalAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: AppColors.offWhite,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

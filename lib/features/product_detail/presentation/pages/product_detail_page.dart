import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cached_product_image.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../auth/presentation/utils/auth_navigation.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../favourites/presentation/bloc/favourites_bloc.dart';
import '../../../main_shell/presentation/cubit/navigation_cubit.dart';
import '../bloc/product_detail_bloc.dart';

/// Product detail page (the page half of the old
/// `widgets/product_detail.dart`; the `Product` model and the
/// Firestore service that also lived in that file now live in
/// `features/catalog/`).
class ProductDetailPage extends StatelessWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductDetailBloc(),
      child: _ProductDetailView(product: product),
    );
  }
}

class _ProductDetailView extends StatelessWidget {
  final Product product;

  const _ProductDetailView({required this.product});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailBloc, ProductDetailState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ImageSection(product: product),
                          _InfoSection(product: product),
                          _QuantitySection(product: product, state: state),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 25.w),
                            child: const Divider(),
                          ),
                          _DetailSection(product: product, state: state),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 25.w),
                            child: const Divider(),
                          ),
                          const _NutritionSection(),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 25.w),
                            child: const Divider(),
                          ),
                          _ReviewSection(product: product),
                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _AddToBasketBar(product: product, state: state),
            ],
          ),
        );
      },
    );
  }
}

class _ImageSection extends StatelessWidget {
  final Product product;

  const _ImageSection({required this.product});

  @override
  Widget build(BuildContext context) {
    final heroHeight = 340.h.clamp(210.0, 380.0).toDouble();
    return Container(
      height: heroHeight,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceGray,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25.r)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: AppColors.darkText,
                      size: 20,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.ios_share,
                      color: AppColors.darkText,
                      size: 22,
                    ),
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(
                          text:
                              '${product.name} (${product.quantity}) - \$${product.price.toStringAsFixed(2)} on Nectar',
                        ),
                      );
                      AppSnackbar.show(
                        context,
                        'Copied "${product.name}" details to clipboard!',
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 8.h),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final imageHeight =
                        (constraints.maxHeight - 24).clamp(60.0, 240.0);
                    return Center(
                      child: Floating3DItem(
                        floatDistance: 6,
                        tiltAngle: 0.05,
                        showShadow: true,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18.r),
                          child: CachedProductImage(
                            imageUrl: product.image,
                            height: imageHeight,
                            width: imageHeight,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 16,
                    height: 3,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    width: 3,
                    height: 3,
                    decoration: BoxDecoration(
                      color: AppColors.hintText,
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    width: 3,
                    height: 3,
                    decoration: BoxDecoration(
                      color: AppColors.hintText,
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final Product product;

  const _InfoSection({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(25.w, 26.h, 25.w, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  product.quantity,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          BlocBuilder<FavouritesBloc, FavouritesState>(
            builder: (context, favouritesState) {
              final isFavourite = favouritesState.isFavourite(product.id);
              return GestureDetector(
                onTap: () {
                  if (!AuthNavigation.ensureLoggedIn(context)) return;
                  context.read<FavouritesBloc>().add(
                        FavouriteToggled(product),
                      );
                  AppSnackbar.show(
                    context,
                    isFavourite
                        ? '${product.name} removed from Favourite'
                        : '${product.name} added to Favourite',
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Icon(
                      isFavourite ? Icons.favorite : Icons.favorite_border,
                      key: ValueKey<bool>(isFavourite),
                      color: isFavourite ? Colors.red : AppColors.mutedText,
                      size: 24,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuantitySection extends StatelessWidget {
  final Product product;
  final ProductDetailState state;

  const _QuantitySection({required this.product, required this.state});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductDetailBloc>();
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(25.w, 24.h, 25.w, 24.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => bloc.add(const ProductDetailQuantityDecremented()),
                child: const SizedBox(
                  width: 34,
                  height: 45,
                  child: Icon(
                    Icons.remove,
                    color: Color(0xFFB3B3B3),
                    size: 22,
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              Container(
                width: 45,
                height: 45,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.borderGray),
                  borderRadius: BorderRadius.circular(17.r),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: anim,
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Text(
                    '${state.quantity}',
                    key: ValueKey<int>(state.quantity),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              GestureDetector(
                onTap: () => bloc.add(const ProductDetailQuantityIncremented()),
                child: const SizedBox(
                  width: 34,
                  height: 45,
                  child: Icon(
                    Icons.add,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          Flexible(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.15),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: Text(
                '\$${(product.price * state.quantity).toStringAsFixed(2)}',
                key: ValueKey<double>(product.price * state.quantity),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final Product product;
  final ProductDetailState state;

  const _DetailSection({required this.product, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.read<ProductDetailBloc>().add(
                  const ProductDetailSectionToggled(),
                ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 18.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Product Detail',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                  ),
                  AnimatedRotation(
                    turns: state.isDetailExpanded ? 0.25 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: const Icon(
                      Icons.chevron_right,
                      color: AppColors.darkText,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: state.isDetailExpanded
                ? Padding(
                    padding: EdgeInsets.fromLTRB(25.w, 0, 25.w, 18.h),
                    child: Text(
                      product.description,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.mutedText,
                        height: 1.6,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _NutritionSection extends StatelessWidget {
  const _NutritionSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 18.h),
      child: Row(
        children: [
          Text(
            'Nutritions',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFEBEBEB),
              borderRadius: BorderRadius.circular(5.r),
            ),
            child: Text(
              '100gr',
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedText,
              ),
            ),
          ),
          SizedBox(width: 14.w),
          const Icon(
            Icons.chevron_right,
            color: AppColors.darkText,
            size: 22,
          ),
        ],
      ),
    );
  }
}

class _ReviewSection extends StatelessWidget {
  final Product product;

  const _ReviewSection({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 18.h),
      child: Row(
        children: [
          Text(
            'Review',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
          const Spacer(),
          ...List.generate(
            5,
            (index) => Icon(
              Icons.star,
              size: 18,
              color: index < product.rating
                  ? AppColors.starRating
                  : AppColors.borderGray,
            ),
          ),
          SizedBox(width: 14.w),
          const Icon(
            Icons.chevron_right,
            color: AppColors.darkText,
            size: 22,
          ),
        ],
      ),
    );
  }
}

class _AddToBasketBar extends StatelessWidget {
  final Product product;
  final ProductDetailState state;

  const _AddToBasketBar({required this.product, required this.state});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(25.w, 12.h, 25.w, 20.h),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: AppPrimaryButton(
              text: 'Add To Basket',
              onPressed: () {
                if (!AuthNavigation.ensureLoggedIn(context)) return;
                context.read<CartBloc>().add(
                      CartItemAdded(product, quantity: state.quantity),
                    );
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to cart'),
                      backgroundColor: AppColors.primary,
                      behavior: SnackBarBehavior.floating,
                      action: SnackBarAction(
                        label: 'View Cart',
                        textColor: Colors.white,
                        onPressed: () {
                          context
                              .read<NavigationCubit>()
                              .setTab(ShellTabs.cart);
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  );
              },
            ),
          ),
        ),
      ),
    );
  }
}

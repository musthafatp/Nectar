import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../auth/presentation/utils/auth_navigation.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../catalog/data/catalog_seed.dart';
import '../../../catalog/domain/entities/product.dart';

/// Full interactive category product grid displaying curated products for every
/// Explore category with instant search filtering and Add-to-Basket actions.
class CategoryPlaceholderPage extends StatefulWidget {
  final String title;

  const CategoryPlaceholderPage({super.key, required this.title});

  @override
  State<CategoryPlaceholderPage> createState() =>
      _CategoryPlaceholderPageState();
}

class _CategoryPlaceholderPageState extends State<CategoryPlaceholderPage> {
  final TextEditingController _searchController = TextEditingController();
  late final List<Product> _allProducts =
      CatalogSeed.forCategoryTitle(widget.title);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _allProducts;
    return _allProducts
        .where(
          (p) =>
              p.name.toLowerCase().contains(query) ||
              p.description.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final cleanTitle = widget.title.replaceAll('\n', ' ');
    final products = _filtered;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.darkText,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          cleanTitle,
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 19.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          Center(
            child: Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${products.length} items',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 12.h),
                  child: AppSearchBar(
                    controller: _searchController,
                    hintText: 'Search in $cleanTitle…',
                    showClearButton: _searchController.text.isNotEmpty,
                    onChanged: (_) => setState(() {}),
                    onClear: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  ),
                ),
                Expanded(
                  child: products.isEmpty
                      ? const EmptyState(
                          icon: Icons.search_off_rounded,
                          message: 'No matching products in this category',
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final crossAxisCount = constraints.maxWidth >= 700
                                ? 4
                                : constraints.maxWidth >= 500
                                    ? 3
                                    : 2;
                            return GridView.builder(
                              padding: EdgeInsets.fromLTRB(
                                20.w,
                                6.h,
                                20.w,
                                24.h,
                              ),
                              physics: const BouncingScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 14.w,
                                mainAxisSpacing: 14.h,
                                childAspectRatio: 0.68,
                              ),
                              itemCount: products.length,
                              itemBuilder: (context, index) {
                                final product = products[index];
                                return StaggeredEntrance(
                                  index: index,
                                  child: ProductCard(
                                    product: product,
                                    onTap: () =>
                                        Navigator.of(context).pushNamed(
                                      AppRoutes.productDetail,
                                      arguments: product,
                                    ),
                                    onAdd: () {
                                      if (!AuthNavigation.ensureLoggedIn(
                                        context,
                                      )) {
                                        return;
                                      }
                                      context
                                          .read<CartBloc>()
                                          .add(CartItemAdded(product));
                                      AppSnackbar.show(
                                        context,
                                        'Added ${product.name} to basket',
                                      );
                                    },
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

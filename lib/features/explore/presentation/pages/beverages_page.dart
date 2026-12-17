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
import '../../../catalog/domain/repositories/product_repository.dart';
import '../bloc/beverages_bloc.dart';
import 'filters_page.dart';

/// Beverages product grid (Firestore `groceries/beverages/items`).
///
/// Fixes from the old page: the "+" button navigated to the cart
/// *without adding anything* — it now adds the product; and the
/// search controller existed but no search field was rendered —
/// there is one now, wired to [BeveragesBloc].
class BeveragesPage extends StatelessWidget {
  final String? query;

  const BeveragesPage({super.key, this.query});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BeveragesBloc(context.read<ProductRepository>())
        ..add(const BeveragesStarted()),
      child: _BeveragesView(initialQuery: query),
    );
  }
}

class _BeveragesView extends StatefulWidget {
  final String? initialQuery;

  const _BeveragesView({this.initialQuery});

  @override
  State<_BeveragesView> createState() => _BeveragesViewState();
}

class _BeveragesViewState extends State<_BeveragesView> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;
  FilterCriteria _filters = const FilterCriteria();

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _showSearch = true;
      _searchController.text = widget.initialQuery!;
      context.read<BeveragesBloc>().add(
            BeveragesSearchChanged(widget.initialQuery!),
          );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final result = await Navigator.of(context).push<FilterCriteria>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => FiltersPage(initialCriteria: _filters),
      ),
    );
    if (result != null && mounted) {
      setState(() => _filters = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.darkText,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Beverages',
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _showSearch ? Icons.search_off : Icons.search,
              color: AppColors.darkText,
            ),
            onPressed: () => setState(() => _showSearch = !_showSearch),
          ),
          IconButton(
            padding: EdgeInsets.only(right: 12.w),
            icon: Icon(
              Icons.tune,
              color: _filters.isEmpty ? AppColors.darkText : AppColors.primary,
            ),
            onPressed: _openFilters,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                child: _showSearch
                    ? Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 14.h),
                        child: AppSearchBar(
                          controller: _searchController,
                          hintText: 'Search beverages',
                          showClearButton: _searchController.text.isNotEmpty,
                          onChanged: (query) {
                            setState(() {});
                            context
                                .read<BeveragesBloc>()
                                .add(BeveragesSearchChanged(query));
                          },
                          onClear: () {
                            _searchController.clear();
                            setState(() {});
                            context
                                .read<BeveragesBloc>()
                                .add(const BeveragesSearchChanged(''));
                          },
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Expanded(
                child: BlocBuilder<BeveragesBloc, BeveragesState>(
                  builder: (context, state) {
                    if (state.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state.status == BeveragesStatus.failure) {
                      return const EmptyState(
                        icon: Icons.error_outline,
                        message: 'Error loading beverages',
                      );
                    }
                    final products = state.visibleProducts.where((product) {
                      if (_filters.isEmpty) return true;
                      final hay = '${product.name} ${product.description}'
                          .toLowerCase();
                      final matchesCat = _filters.categories.isEmpty ||
                          _filters.categories.any(
                            (c) =>
                                hay.contains(c.split(' ').first.toLowerCase()),
                          );
                      final matchesBrand = _filters.brands.isEmpty ||
                          _filters.brands.any(
                            (b) =>
                                hay.contains(b.split(' ').first.toLowerCase()),
                          );
                      return matchesCat && matchesBrand;
                    }).toList();
                    if (products.isEmpty) {
                      return const EmptyState(
                        icon: Icons.local_drink_outlined,
                        message: 'No beverages found.',
                      );
                    }
                    return GridView.builder(
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      itemCount: products.length,
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 205,
                        childAspectRatio: 0.70,
                        crossAxisSpacing: 15.w,
                        mainAxisSpacing: 15.h,
                      ),
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return StaggeredEntrance(
                          index: index,
                          child: ProductCard(
                            product: product,
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.productDetail,
                              arguments: product,
                            ),
                            onAdd: () {
                              if (!AuthNavigation.ensureLoggedIn(context)) {
                                return;
                              }
                              context
                                  .read<CartBloc>()
                                  .add(CartItemAdded(product));
                              AppSnackbar.show(
                                context,
                                '${product.name} added to basket',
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
    );
  }
}

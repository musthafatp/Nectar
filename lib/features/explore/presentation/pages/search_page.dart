import 'dart:async';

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
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/repositories/product_repository.dart';
import 'filters_page.dart';

/// Product search screen matching the Figma `Search` screen (`1:1682`),
/// combining all catalog streams with search and [FiltersPage] filtering.
class SearchPage extends StatefulWidget {
  final String? initialQuery;

  const SearchPage({super.key, this.initialQuery});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final List<StreamSubscription<List<Product>>> _subs = [];
  final List<List<Product>> _buckets = [[], [], [], []];

  String _query = '';
  FilterCriteria _filters = const FilterCriteria();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _controller.text = widget.initialQuery!;
      _query = widget.initialQuery!;
    }
    final repo = context.read<ProductRepository>();
    final streams = [
      repo.watchExclusive(),
      repo.watchBestSelling(),
      repo.watchGroceries(),
      repo.watchBeverages(),
    ];
    for (var i = 0; i < streams.length; i++) {
      _subs.add(
        streams[i].listen(
          (items) {
            if (!mounted) return;
            setState(() {
              _buckets[i] = items;
              _loaded = true;
            });
          },
          onError: (_) {
            if (!mounted) return;
            setState(() => _loaded = true);
          },
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _controller.dispose();
    super.dispose();
  }

  List<Product> get _allProducts {
    final byId = <String, Product>{};
    for (final bucket in _buckets) {
      for (final product in bucket) {
        byId[product.id] = product;
      }
    }
    return byId.values.toList();
  }

  List<Product> get _filteredProducts {
    final q = _query.trim().toLowerCase();
    return _allProducts.where((product) {
      final matchesQuery = q.isEmpty ||
          product.name.toLowerCase().contains(q) ||
          product.description.toLowerCase().contains(q);
      if (!matchesQuery) return false;
      if (_filters.isEmpty) return true;
      final hay = '${product.name} ${product.description}'.toLowerCase();
      final matchesCategory = _filters.categories.isEmpty ||
          _filters.categories.any(
            (cat) => hay.contains(cat.split(' ').first.toLowerCase()),
          );
      final matchesBrand = _filters.brands.isEmpty ||
          _filters.brands.any(
            (brand) => hay.contains(brand.split(' ').first.toLowerCase()),
          );
      return matchesCategory && matchesBrand;
    }).toList();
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
    final products = _filteredProducts;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(12.w, 12.h, 16.w, 16.h),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: AppColors.darkText,
                          size: 20,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: AppSearchBar(
                          controller: _controller,
                          autofocus: widget.initialQuery == null,
                          showClearButton: _query.isNotEmpty,
                          onChanged: (value) => setState(() => _query = value),
                          onClear: () {
                            _controller.clear();
                            setState(() => _query = '');
                          },
                        ),
                      ),
                      SizedBox(width: 8.w),
                      IconButton(
                        icon: Icon(
                          Icons.tune,
                          color: _filters.isEmpty
                              ? AppColors.darkText
                              : AppColors.primary,
                        ),
                        onPressed: _openFilters,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: !_loaded
                      ? const Center(child: CircularProgressIndicator())
                      : products.isEmpty
                          ? const EmptyState(
                              icon: Icons.search_off_rounded,
                              message: 'No matching groceries found.',
                            )
                          : GridView.builder(
                              padding: EdgeInsets.fromLTRB(
                                20.w,
                                4.h,
                                20.w,
                                24.h,
                              ),
                              itemCount: products.length,
                              gridDelegate:
                                  SliverGridDelegateWithMaxCrossAxisExtent(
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
                                        '${product.name} added to basket',
                                      );
                                    },
                                  ),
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

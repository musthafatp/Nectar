import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/cached_product_image.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../domain/entities/category.dart';
import '../bloc/explore_bloc.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ExploreBloc(),
      child: const _ExploreView(),
    );
  }
}

class _ExploreView extends StatefulWidget {
  const _ExploreView();

  @override
  State<_ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<_ExploreView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCategory(Category category) {
    if (category.route == '/beverages') {
      Navigator.of(context).pushNamed(AppRoutes.beverages);
    } else {
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.categoryPlaceholder, arguments: category.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              children: [
                SizedBox(height: 16.h),
                Text(
                  'Find Products',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 18.h),
                  child: AppSearchBar(
                    controller: _searchController,
                    showClearButton: _searchController.text.isNotEmpty,
                    onChanged: (query) {
                      setState(() {});
                      context.read<ExploreBloc>().add(
                            ExploreSearchChanged(query),
                          );
                    },
                    onSubmitted: (query) => Navigator.of(context).pushNamed(
                      AppRoutes.search,
                      arguments: query,
                    ),
                    onClear: () {
                      _searchController.clear();
                      setState(() {});
                      context.read<ExploreBloc>().add(
                            const ExploreSearchChanged(''),
                          );
                    },
                  ),
                ),
                Expanded(
                  child: BlocBuilder<ExploreBloc, ExploreState>(
                    builder: (context, state) {
                      if (state.categories.isEmpty) {
                        return const Center(child: Text('No categories found'));
                      }
                      return GridView.builder(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 210,
                          childAspectRatio: 0.90,
                          crossAxisSpacing: 15.w,
                          mainAxisSpacing: 15.h,
                        ),
                        itemCount: state.categories.length,
                        itemBuilder: (context, index) {
                          final category = state.categories[index];
                          return StaggeredEntrance(
                            index: index,
                            child: _CategoryCard(
                              category: category,
                              onTap: () => _openCategory(category),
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

class _CategoryCard extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;

  const _CategoryCard({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tactile3DPress(
      pressedScale: 0.955,
      maxTilt: 0.06,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: category.color,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: category.borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: category.borderColor.withValues(alpha: 0.22),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 6.h),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final imageWidth = 120.w < constraints.maxWidth
                        ? 120.w
                        : constraints.maxWidth;
                    final imageHeight = 120.h < constraints.maxHeight
                        ? 120.h
                        : constraints.maxHeight;
                    return category.isNetworkImage
                        ? CachedProductImage(
                            imageUrl: category.image,
                            height: imageHeight,
                            width: imageWidth,
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(14.r),
                            child: Image.asset(
                              category.image,
                              fit: BoxFit.cover,
                              height: imageHeight,
                              width: imageWidth,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                Icons.broken_image,
                                size: 40,
                                color: Colors.grey,
                              ),
                            ),
                          );
                  },
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 16.h),
              child: Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

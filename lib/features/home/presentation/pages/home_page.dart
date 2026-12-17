import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/routes.dart';
import '../../../../core/config/selected_city.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/cached_product_image.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/presentation/pages/select_location_page.dart';
import '../../../auth/presentation/utils/auth_navigation.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/repositories/product_repository.dart';
import '../../../main_shell/presentation/cubit/navigation_cubit.dart';
import '../bloc/home_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          HomeBloc(context.read<ProductRepository>())..add(const HomeStarted()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.status == HomeStatus.failure &&
            state.exclusive.isEmpty &&
            state.bestSelling.isEmpty &&
            state.groceries.isEmpty) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.errorMessage ?? 'Failed to load products.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<HomeBloc>().add(const HomeStarted()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const StaggeredEntrance(index: 0, child: _HomeHeader()),
                  const StaggeredEntrance(index: 1, child: _HomeCarousel()),
                  StaggeredEntrance(
                    index: 2,
                    child: SectionHeader(
                      title: 'Exclusive Offer',
                      onSeeAll: () => context.read<NavigationCubit>().setTab(
                            ShellTabs.explore,
                          ),
                    ),
                  ),
                  _ProductSection(products: state.exclusive),
                  StaggeredEntrance(
                    index: 3,
                    child: SectionHeader(
                      title: 'Best Selling',
                      onSeeAll: () => context.read<NavigationCubit>().setTab(
                            ShellTabs.explore,
                          ),
                    ),
                  ),
                  _ProductSection(products: state.bestSelling),
                  StaggeredEntrance(
                    index: 4,
                    child: SectionHeader(
                      title: 'Groceries',
                      onSeeAll: () => context.read<NavigationCubit>().setTab(
                            ShellTabs.explore,
                          ),
                    ),
                  ),
                  const _GroceryCategories(),
                  _ProductSection(products: state.groceries),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  Future<void> _showCityPickerSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => _CityPickerBottomSheet(
        onOpenFullAddress: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const SelectLocationPage(
                popOnComplete: true,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
      child: Column(
        children: [
          Center(
            child: Image.asset(AppAssets.carrot, height: 32),
          ),
          SizedBox(height: 8.h),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _showCityPickerSheet(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: ValueListenableBuilder<String>(
                valueListenable: SelectedCityStore.locationLabel,
                builder: (context, label, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF4C4F4D),
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF4C4F4D),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          AppSearchBar(
            readOnly: true,
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.search),
          ),
        ],
      ),
    );
  }
}

/// Carousel with rich promo badges and smooth 3D center-enlarge slides.
class _HomeCarousel extends StatefulWidget {
  const _HomeCarousel();

  @override
  State<_HomeCarousel> createState() => _HomeCarouselState();
}

class _HomeCarouselState extends State<_HomeCarousel> {
  int _currentIndex = 0;

  static const List<(String, String)?> _slideCaptions = [
    ('Fresh Greens', 'Organic Farm Picks • 30% Off'),
    ('Summer Harvest', 'Avocados, Berries & More'),
    ('Chilled Drinks', 'Cold-Pressed Juices & Lattes'),
    ('Daily Pantry', 'Up to 25% Off Staples'),
    ('Express Basket', 'Delivered Fresh in 45 Mins'),
  ];

  @override
  Widget build(BuildContext context) {
    final bannerHeight = 122.h.clamp(104.0, 162.0).toDouble();
    return Padding(
      padding: EdgeInsets.only(top: 18.h),
      child: Column(
        children: [
          CarouselSlider.builder(
            itemCount: AppAssets.banners.length,
            itemBuilder: (context, index, _) {
              final caption =
                  index < _slideCaptions.length ? _slideCaptions[index] : null;
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: AppColors.surfaceGray),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14181725),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        AppAssets.banners[index],
                        fit: BoxFit.cover,
                      ),
                      if (caption != null)
                        Positioned(
                          left: 14.w,
                          top: 0,
                          bottom: 0,
                          child: SizedBox(
                            width: 170.w,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    caption.$1,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  caption.$2,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkestText,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
            options: CarouselOptions(
              height: bannerHeight,
              autoPlay: true,
              enlargeCenterPage: true,
              enlargeFactor: 0.14,
              viewportFraction: 1.0,
              autoPlayAnimationDuration: const Duration(milliseconds: 650),
              autoPlayCurve: Curves.easeOutCubic,
              autoPlayInterval: const Duration(seconds: 3),
              onPageChanged: (index, reason) =>
                  setState(() => _currentIndex = index),
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              AppAssets.banners.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                height: 5,
                width: _currentIndex == index ? 16 : 5,
                decoration: BoxDecoration(
                  color: _currentIndex == index
                      ? AppColors.primary
                      : AppColors.darkestText.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductSection extends StatelessWidget {
  final List<Product> products;

  const _ProductSection({required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text('No products found'),
      );
    }
    // Derive the section height (and card width) from the screen
    // height, clamped: 240.h x 170.w became a squashed 368x111 card
    // in landscape (wide but short) and giant cards on tablets.
    // At the 390x844 design size this is exactly 240 high / 170 wide.
    final sectionHeight = 248.h.clamp(190.0, 320.0).toDouble();
    final cardWidth = sectionHeight * 173 / 248;
    return SizedBox(
      height: sectionHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.only(left: 20.w),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return Padding(
            padding: EdgeInsets.only(right: 15.w),
            child: SizedBox(
              width: cardWidth,
              child: StaggeredEntrance(
                index: index,
                offsetY: 14,
                child: ProductCard(
                  product: product,
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.productDetail, arguments: product),
                  onAdd: () {
                    if (!AuthNavigation.ensureLoggedIn(context)) return;
                    context.read<CartBloc>().add(CartItemAdded(product));
                    AppSnackbar.show(
                      context,
                      '${product.name} added to basket',
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Grocery category chips — same entries the old HomeScreen kept as
/// hard-coded `Map<String, dynamic>`s with hot-linked images.
class _GroceryCategories extends StatelessWidget {
  const _GroceryCategories();

  static const List<({String name, String image, Color color})> _categories = [
    (
      name: 'Pulses',
      image:
          'https://static.vecteezy.com/system/resources/previews/054/774/118/non_2x/a-bowl-of-mix-pulses-transparent-background-png.png',
      color: Color(0xFFFFC36A),
    ),
    (
      name: 'Rice',
      image:
          'https://static.vecteezy.com/system/resources/previews/047/827/455/non_2x/rice-in-sack-bag-on-transparent-background-free-png.png',
      color: Color(0xFFB4E197),
    ),
    (
      name: 'Cooking Oil',
      image:
          'https://png.pngtree.com/png-vector/20231023/ourmid/pngtree-cooking-oils-isolated-on-white-with-png-image_10297524.png',
      color: Color(0xFFFFE29A),
    ),
    (
      name: 'Spices',
      image:
          'https://static.vecteezy.com/system/resources/thumbnails/054/299/186/small/colorful-assortment-of-spices-in-wooden-bowl-with-transparent-background-png.png',
      color: Color(0xFFFF9A76),
    ),
    (
      name: 'Flour',
      image:
          'https://static.vecteezy.com/system/resources/previews/051/674/509/non_2x/wooden-bowl-of-flour-with-wheat-branch-on-transparent-background-free-png.png',
      color: Color(0xFFE0C097),
    ),
    (
      name: 'Sugar',
      image:
          'https://png.pngtree.com/png-clipart/20250105/original/pngtree-white-sugar-crystals-and-cubes-on-a-plain-background-perfect-for-png-image_18753423.png',
      color: Color(0xFFF5EEDC),
    ),
    (
      name: 'Coffee',
      image:
          'https://static.vecteezy.com/system/resources/previews/055/183/321/non_2x/roasted-coffee-beans-and-ground-coffee-powder-png.png',
      color: Color(0xFFB5DEFF),
    ),
    (
      name: 'Salt',
      image:
          'https://static.vecteezy.com/system/resources/previews/047/087/042/non_2x/salt-in-a-bowl-on-transparent-background-free-png.png',
      color: Color(0xFFCBC3E3),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final chipHeight = 105.h.clamp(82.0, 125.0).toDouble();
    return Padding(
      padding: EdgeInsets.only(bottom: 18.h),
      child: SizedBox(
        height: chipHeight,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.only(left: 20.w),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final category = _categories[index];
            return Tactile3DPress(
              pressedScale: 0.96,
              maxTilt: 0.05,
              onTap: () =>
                  context.read<NavigationCubit>().setTab(ShellTabs.explore),
              child: Container(
                width: 248.w.clamp(190.0, 290.0).toDouble(),
                margin: EdgeInsets.only(right: 15.w, bottom: 6),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(18.r),
                  boxShadow: [
                    BoxShadow(
                      color: category.color.withValues(alpha: 0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: CachedProductImage(
                        imageUrl: category.image,
                        height: chipHeight * 0.68,
                        width: chipHeight * 0.68,
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Flexible(
                      child: Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF3E423F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CityPickerBottomSheet extends StatefulWidget {
  final VoidCallback onOpenFullAddress;

  const _CityPickerBottomSheet({required this.onOpenFullAddress});

  @override
  State<_CityPickerBottomSheet> createState() => _CityPickerBottomSheetState();
}

class _CityPickerBottomSheetState extends State<_CityPickerBottomSheet> {
  final TextEditingController _customController = TextEditingController();

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _applyCustomCity() {
    final city = _customController.text.trim();
    if (city.isEmpty) return;
    FocusScope.of(context).unfocus();
    SelectedCityStore.update(city: city);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderGray,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Delivery City',
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onOpenFullAddress();
                  },
                  child: const Text(
                    'Full Address',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: SelectedCityStore.cities.map((city) {
                final selected = SelectedCityStore.currentCity == city;
                return ChoiceChip(
                  label: Text(city),
                  selected: selected,
                  selectedColor: AppColors.primary.withValues(alpha: 0.16),
                  labelStyle: TextStyle(
                    color: selected ? AppColors.primary : AppColors.darkText,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.borderGray,
                  ),
                  onSelected: (_) {
                    SelectedCityStore.update(city: city);
                    Navigator.of(context).pop();
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _applyCustomCity(),
                    decoration: InputDecoration(
                      hintText: 'Or type another city…',
                      filled: true,
                      fillColor: AppColors.surfaceGray,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                SizedBox(
                  width: 88,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(88, 48),
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: _applyCustomCity,
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

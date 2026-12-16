import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';

/// Filter selections returned by [FiltersPage].
class FilterCriteria {
  final Set<String> categories;
  final Set<String> brands;

  const FilterCriteria({
    this.categories = const {},
    this.brands = const {},
  });

  bool get isEmpty => categories.isEmpty && brands.isEmpty;
}

/// Full-screen modal matching the Figma `filters` screen (`1:956`).
class FiltersPage extends StatefulWidget {
  final FilterCriteria initialCriteria;

  const FiltersPage({
    super.key,
    this.initialCriteria = const FilterCriteria(),
  });

  @override
  State<FiltersPage> createState() => _FiltersPageState();
}

class _FiltersPageState extends State<FiltersPage> {
  static const List<String> _categories = [
    'Eggs',
    'Noodles & Pasta',
    'Chips & Crisps',
    'Fast Food',
  ];

  static const List<String> _brands = [
    'Individual Collection',
    'Cocola',
    'Ifad',
    'Kazi Farmas',
  ];

  late Set<String> _selectedCategories;
  late Set<String> _selectedBrands;

  @override
  void initState() {
    super.initState();
    _selectedCategories = Set<String>.from(widget.initialCriteria.categories);
    _selectedBrands = Set<String>.from(widget.initialCriteria.brands);
  }

  void _toggle(Set<String> target, String value) {
    setState(() {
      if (!target.add(value)) {
        target.remove(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.darkText, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Filters',
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceGray,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(25.w, 30.h, 25.w, 20.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Categories',
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkText,
                            ),
                          ),
                          SizedBox(height: 20.h),
                          for (final category in _categories)
                            _FilterCheckboxRow(
                              label: category,
                              selected: _selectedCategories.contains(category),
                              onTap: () =>
                                  _toggle(_selectedCategories, category),
                            ),
                          SizedBox(height: 28.h),
                          Text(
                            'Brand',
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkText,
                            ),
                          ),
                          SizedBox(height: 20.h),
                          for (final brand in _brands)
                            _FilterCheckboxRow(
                              label: brand,
                              selected: _selectedBrands.contains(brand),
                              onTap: () => _toggle(_selectedBrands, brand),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(25.w, 12.h, 25.w, 24.h),
                    child: AppPrimaryButton(
                      text: 'Apply Filter',
                      onPressed: () => Navigator.of(context).pop(
                        FilterCriteria(
                          categories: _selectedCategories,
                          brands: _selectedBrands,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterCheckboxRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterCheckboxRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selected
                      ? AppColors.primary
                      : const Color(0xFFB1B1B1),
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.darkText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

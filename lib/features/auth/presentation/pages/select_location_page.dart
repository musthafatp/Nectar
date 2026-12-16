import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/routes.dart';
import '../../../../core/config/selected_city.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/services/postal_code_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/auth_background.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../main_shell/presentation/cubit/navigation_cubit.dart';
import '../bloc/auth_bloc.dart';

/// First-time (and Account -> Delivery Address) setup panel: enter postal code
/// to automatically find the place & city, add street details, or skip.
class SelectLocationPage extends StatefulWidget {
  final bool popOnComplete;
  final PostalCodeService? postalService;

  const SelectLocationPage({
    super.key,
    this.popOnComplete = false,
    this.postalService,
  });

  @override
  State<SelectLocationPage> createState() => _SelectLocationPageState();
}

class _SelectLocationPageState extends State<SelectLocationPage> {
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalController = TextEditingController();
  final _placeController = TextEditingController();
  final _landmarkController = TextEditingController();

  late final PostalCodeService _postalService =
      widget.postalService ?? PostalCodeService();

  Timer? _lookupDebounce;
  int _lookupGeneration = 0;
  bool _isLookingUpPostal = false;
  String? _postalStatusText;
  bool _postalFound = false;

  String _selectedLabel = 'Home';
  String _selectedCity =
      SelectedCityStore.cities.contains(SelectedCityStore.currentCity)
          ? SelectedCityStore.currentCity
          : 'Other';

  static const List<String> _cityOptions = [
    ...SelectedCityStore.cities,
    'Other',
  ];

  static const List<(String, IconData)> _labels = [
    ('Home', Icons.home_outlined),
    ('Work', Icons.work_outline_rounded),
    ('Other', Icons.location_on_outlined),
  ];

  @override
  void initState() {
    super.initState();
    if (_selectedCity == 'Other') {
      _cityController.text = SelectedCityStore.currentCity;
    }
    if (SelectedCityStore.currentPostalCode.isNotEmpty) {
      _postalController.text = SelectedCityStore.currentPostalCode;
    }
    if (SelectedCityStore.currentPlace.isNotEmpty) {
      _placeController.text = SelectedCityStore.currentPlace;
    }
  }

  @override
  void dispose() {
    _lookupDebounce?.cancel();
    _streetController.dispose();
    _cityController.dispose();
    _postalController.dispose();
    _placeController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  void _onPostalChanged(String value) {
    _lookupDebounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 4) {
      setState(() {
        _isLookingUpPostal = false;
        _postalStatusText = null;
        _postalFound = false;
      });
      return;
    }

    // Apply built-in cache synchronously for instant visual feedback.
    final quick = PostalCodeService.lookupQuick(trimmed);
    if (quick != null) {
      _applyPostalResult(quick);
      return;
    }

    _lookupDebounce = Timer(
      const Duration(milliseconds: 450),
      () => _lookupPostalCode(trimmed),
    );
  }

  Future<void> _lookupPostalCode(String code) async {
    final trimmed = code.trim();
    if (trimmed.length < 4) return;
    final generation = ++_lookupGeneration;

    setState(() {
      _isLookingUpPostal = true;
      _postalStatusText = 'Finding place for $trimmed...';
      _postalFound = false;
    });

    final result = await _postalService.lookup(trimmed);
    if (!mounted || generation != _lookupGeneration) return;

    if (result != null) {
      _applyPostalResult(result);
    } else {
      setState(() {
        _isLookingUpPostal = false;
        _postalStatusText =
            'Could not auto-detect place — enter place and city manually.';
        _postalFound = false;
      });
    }
  }

  void _applyPostalResult(PostalPlaceResult result) {
    final matchedCity = SelectedCityStore.cities.firstWhere(
      (c) => c.toLowerCase() == result.city.trim().toLowerCase(),
      orElse: () => '',
    );

    setState(() {
      _isLookingUpPostal = false;
      _postalFound = true;
      _placeController.text = result.place;
      if (matchedCity.isNotEmpty) {
        _selectedCity = matchedCity;
        _cityController.clear();
      } else if (result.city.trim().isNotEmpty) {
        _selectedCity = 'Other';
        _cityController.text = result.city.trim();
      }
      _postalStatusText = 'Auto-detected: ${result.displayPlace}';
    });
  }

  void _navigateNext() {
    if (widget.popOnComplete) {
      Navigator.of(context).pop();
      return;
    }
    try {
      context.read<NavigationCubit>().setTab(ShellTabs.shop);
    } catch (_) {
      // Optional in isolated widget tests without NavigationCubit.
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.main,
      (route) => false,
    );
  }

  void _onSubmit() {
    final postalCode = _postalController.text.trim();
    final place = _placeController.text.trim();
    final street = _streetController.text.trim();
    final city = _selectedCity == 'Other'
        ? _cityController.text.trim()
        : _selectedCity;

    if (postalCode.isEmpty) {
      AppSnackbar.show(
        context,
        'Please enter your postal code to find your delivery place.',
        isError: true,
      );
      return;
    }
    if (city.isEmpty) {
      AppSnackbar.show(
        context,
        'Please enter or select your city.',
        isError: true,
      );
      return;
    }
    if (street.isEmpty) {
      AppSnackbar.show(
        context,
        'Please enter your street / house address, or tap Skip.',
        isError: true,
      );
      return;
    }

    SelectedCityStore.update(
      city: city,
      place: place,
      postalCode: postalCode,
    );
    context.read<AuthBloc>().add(
          AuthSaveLocationRequested(
            city: city,
            postalCode: postalCode,
            place: place,
            label: _selectedLabel,
            street: street,
            landmark: _landmarkController.text.trim().isEmpty
                ? null
                : _landmarkController.text.trim(),
          ),
        );
  }

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    IconData? icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null
          ? null
          : Icon(icon, size: 19, color: AppColors.primary),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.surfaceGray.withValues(alpha: 0.6),
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: const BorderSide(color: AppColors.borderGray),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: const BorderSide(color: AppColors.borderGray),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == AuthStatus.locationSaved ||
              current.status == AuthStatus.failure),
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state.status == AuthStatus.locationSaved) {
          if (widget.popOnComplete) {
            AppSnackbar.show(context, 'Delivery address saved.');
          }
          _navigateNext();
        } else if (state.status == AuthStatus.failure) {
          AppSnackbar.show(
            context,
            state.message ?? 'Failed to save your address.',
            isError: true,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.offWhite,
          body: AuthBackground(
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 22.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: 10.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                padding: EdgeInsets.zero,
                                alignment: Alignment.centerLeft,
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: AppColors.darkText,
                                  size: 20,
                                ),
                              ),
                              TextButton(
                                onPressed:
                                    state.isLoading ? null : _navigateNext,
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 8.h,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: BorderSide(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'Skip',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Center(
                            child: Floating3DItem(
                              floatDistance: 6,
                              tiltAngle: 0.05,
                              child: Image.asset(
                                AppAssets.locationMap,
                                height: 118.h.clamp(80.0, 140.0),
                                width: 170.w,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          SizedBox(height: 18.h),
                          StaggeredEntrance(
                            index: 0,
                            child: Column(
                              children: [
                                Text(
                                  'Address Details',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 25.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkText,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  'Enter your postal code to auto-find your place,\nor skip to add it later.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppColors.mutedText,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 22.h),
                          StaggeredEntrance(
                            index: 1,
                            child: Container(
                              padding: EdgeInsets.all(18.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22.r),
                                border: Border.all(
                                  color: AppColors.borderGray
                                      .withValues(alpha: 0.7),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 22,
                                    offset: const Offset(0, 10),
                                  ),
                                  BoxShadow(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.06),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Save address as',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.mutedText,
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  Row(
                                    children: _labels.map((item) {
                                      final (label, icon) = item;
                                      final selected = _selectedLabel == label;
                                      return Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            right: label == 'Other' ? 0 : 8.w,
                                          ),
                                          child: Tactile3DPress(
                                            onTap: () => setState(
                                              () => _selectedLabel = label,
                                            ),
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              padding: EdgeInsets.symmetric(
                                                vertical: 10.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: selected
                                                    ? AppColors.primary
                                                        .withValues(alpha: 0.12)
                                                    : AppColors.surfaceGray,
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                                border: Border.all(
                                                  color: selected
                                                      ? AppColors.primary
                                                      : AppColors.borderGray,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    icon,
                                                    size: 16,
                                                    color: selected
                                                        ? AppColors.primary
                                                        : AppColors.mutedText,
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Flexible(
                                                    child: Text(
                                                      label,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 13.sp,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: selected
                                                            ? AppColors.primary
                                                            : AppColors
                                                                .darkText,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  SizedBox(height: 16.h),
                                  TextField(
                                    controller: _postalController,
                                    keyboardType: TextInputType.text,
                                    textInputAction: TextInputAction.next,
                                    onChanged: _onPostalChanged,
                                    onSubmitted: _lookupPostalCode,
                                    decoration: _fieldDecoration(
                                      label: 'Postal Code / PIN Code',
                                      hint: 'e.g. 682001 or 1212',
                                      icon: Icons.markunread_mailbox_outlined,
                                      suffixIcon: _isLookingUpPostal
                                          ? const Padding(
                                              padding: EdgeInsets.all(12),
                                              child: SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                            )
                                          : IconButton(
                                              tooltip: 'Find Place',
                                              icon: const Icon(
                                                Icons.my_location_rounded,
                                                color: AppColors.primary,
                                                size: 20,
                                              ),
                                              onPressed: () =>
                                                  _lookupPostalCode(
                                                _postalController.text,
                                              ),
                                            ),
                                    ),
                                  ),
                                  if (_postalStatusText != null) ...[
                                    SizedBox(height: 8.h),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 8.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _postalFound
                                            ? AppColors.primary
                                                .withValues(alpha: 0.1)
                                            : AppColors.surfaceGray,
                                        borderRadius:
                                            BorderRadius.circular(10.r),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            _postalFound
                                                ? Icons.check_circle_outline
                                                : Icons.info_outline,
                                            size: 16,
                                            color: _postalFound
                                                ? AppColors.primary
                                                : AppColors.mutedText,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              _postalStatusText!,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w500,
                                                color: _postalFound
                                                    ? AppColors.primary
                                                    : AppColors.mutedText,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: 12.h),
                                  TextField(
                                    controller: _placeController,
                                    textInputAction: TextInputAction.next,
                                    decoration: _fieldDecoration(
                                      label: 'Place / Locality',
                                      hint: 'Auto-filled from postal code',
                                      icon: Icons.place_outlined,
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  DropdownButtonFormField<String>(
                                    key: ValueKey(_selectedCity),
                                    isExpanded: true,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down,
                                      color: AppColors.mutedText,
                                    ),
                                    decoration: _fieldDecoration(
                                      label: 'Select City',
                                      hint: 'Choose city',
                                      icon: Icons.location_city_outlined,
                                    ),
                                    initialValue: _selectedCity,
                                    items: _cityOptions
                                        .map(
                                          (city) => DropdownMenuItem(
                                            value: city,
                                            child: Text(
                                              city,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                color: AppColors.darkText,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      if (value == null) return;
                                      setState(() => _selectedCity = value);
                                    },
                                  ),
                                  if (_selectedCity == 'Other') ...[
                                    SizedBox(height: 12.h),
                                    TextField(
                                      controller: _cityController,
                                      textInputAction: TextInputAction.next,
                                      decoration: _fieldDecoration(
                                        label: 'Custom City Name',
                                        hint: 'Enter your city',
                                        icon: Icons.location_city_outlined,
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: 12.h),
                                  TextField(
                                    controller: _streetController,
                                    textInputAction: TextInputAction.next,
                                    decoration: _fieldDecoration(
                                      label: 'House / Flat & Street Address',
                                      hint: 'e.g. Apt 4B, 22 Green Road',
                                      icon: Icons.home_work_outlined,
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  TextField(
                                    controller: _landmarkController,
                                    textInputAction: TextInputAction.done,
                                    decoration: _fieldDecoration(
                                      label: 'Landmark / Note (Optional)',
                                      hint: 'Near park gate, call on arrival',
                                      icon: Icons.edit_note_rounded,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 22.h),
                          StaggeredEntrance(
                            index: 2,
                            child: AppPrimaryButton(
                              text: 'Save Address',
                              isLoading: state.isLoading,
                              onPressed: state.isLoading ? null : _onSubmit,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Center(
                            child: TextButton(
                              onPressed: state.isLoading ? null : _navigateNext,
                              child: Text(
                                'Skip for now',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

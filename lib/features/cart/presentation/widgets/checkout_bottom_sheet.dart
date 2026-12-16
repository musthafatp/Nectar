import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/routes.dart';
import '../../../../core/config/selected_city.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../bloc/cart_bloc.dart';
import '../pages/order_failed_page.dart';
import '../pages/order_success_page.dart';

/// Shows the Figma-style checkout sheet over the cart. "Place
/// Order" dispatches the checkout event; the result routes to Order
/// Accepted / Order Failed screens.
Future<void> showCheckoutBottomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceGray,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
    ),
    builder: (_) => const CheckoutBottomSheet(),
  );
}

class CheckoutBottomSheet extends StatefulWidget {
  const CheckoutBottomSheet({super.key});

  @override
  State<CheckoutBottomSheet> createState() => _CheckoutBottomSheetState();
}

class _CheckoutBottomSheetState extends State<CheckoutBottomSheet> {
  static const List<String> _paymentMethods = [
    'Card •••• 4242',
    'UPI / Instant Pay',
    'Cash on Delivery',
  ];

  static const List<(String label, double discountRate)> _promos = [
    ('None', 0.0),
    ('FRESH10 (10% Off)', 0.10),
    ('NECTAR20 (20% Off)', 0.20),
  ];

  int _paymentIndex = 0;
  int _promoIndex = 0;

  void _cyclePayment() =>
      setState(() => _paymentIndex = (_paymentIndex + 1) % _paymentMethods.length);

  void _cyclePromo() =>
      setState(() => _promoIndex = (_promoIndex + 1) % _promos.length);

  @override
  Widget build(BuildContext context) {
    final (_, discountRate) = _promos[_promoIndex];
    final promoLabel = _promos[_promoIndex].$1;

    return BlocConsumer<CartBloc, CartState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == CartStatus.orderPlaced ||
              current.status == CartStatus.failure),
      listener: (context, state) {
        final navigator = Navigator.of(context);
        navigator.pop();
        navigator.push(
          MaterialPageRoute(
            builder: (_) => state.status == CartStatus.orderPlaced
                ? const OrderSuccessPage()
                : OrderFailedPage(message: state.message),
          ),
        );
      },
      builder: (context, state) {
        final payable = state.totalAmount * (1 - discountRate);
        return SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(25.w, 26.h, 16.w, 18.h),
                      child: Row(
                        children: [
                          Text(
                            'Checkout',
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkText,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.darkText,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ValueListenableBuilder<String>(
                            valueListenable: SelectedCityStore.locationLabel,
                            builder: (context, location, _) => _SheetRow(
                              label: 'Delivery',
                              value: location,
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.selectLocation),
                            ),
                          ),
                          const Divider(),
                          _SheetRow(
                            label: 'Payment',
                            value: _paymentMethods[_paymentIndex],
                            onTap: _cyclePayment,
                          ),
                          const Divider(),
                          _SheetRow(
                            label: 'Promo Code',
                            value: _promoIndex == 0
                                ? 'Tap to apply discount'
                                : promoLabel,
                            onTap: _cyclePromo,
                          ),
                          const Divider(),
                          _SheetRow(
                            label: 'Total Cost',
                            value: '\$${payable.toStringAsFixed(2)}',
                            onTap: () {},
                          ),
                          const Divider(),
                          SizedBox(height: 18.h),
                          Text.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.mutedText,
                                height: 1.5,
                              ),
                              children: const [
                                TextSpan(
                                  text: 'By placing an order you agree to our\n',
                                ),
                                TextSpan(
                                  text: 'Terms',
                                  style: TextStyle(
                                    color: AppColors.darkText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(text: ' And '),
                                TextSpan(
                                  text: 'Conditions',
                                  style: TextStyle(
                                    color: AppColors.darkText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 22.h),
                          AppPrimaryButton(
                            text: 'Place Order',
                            isLoading: state.isCheckingOut,
                            onPressed: state.isCheckingOut
                                ? null
                                : () => context.read<CartBloc>().add(
                                      const CartCheckoutRequested(),
                                    ),
                          ),
                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SheetRow extends StatelessWidget {
  final String label;
  final String? value;
  final VoidCallback onTap;

  const _SheetRow({
    required this.label,
    required this.onTap,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 18.h),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedText,
              ),
            ),
            SizedBox(width: 16.w),
            if (value != null)
              Expanded(
                child: Text(
                  value!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                ),
              ),
            if (value != null) ...[
              SizedBox(width: 10.w),
              const Icon(Icons.chevron_right, color: AppColors.darkText),
            ],
          ],
        ),
      ),
    );
  }
}

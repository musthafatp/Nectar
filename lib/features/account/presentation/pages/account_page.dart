import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

import '../../../../app/routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/supabase_tables.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/cached_product_image.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/pages/select_location_page.dart';
import 'my_profile_page.dart';

/// Account tab: profile editor (with photo picker), live order history,
/// delivery address setup, promo codes, support, and sign-out.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  static const List<(IconData, String)> _tiles = [
    (Icons.shopping_bag_outlined, 'Orders'),
    (Icons.badge_outlined, 'My Profile'),
    (Icons.location_on_outlined, 'Delivery Address'),
    (Icons.payment_outlined, 'Payment Methods'),
    (Icons.local_offer_outlined, 'Promo Code'),
    (Icons.notifications_none_outlined, 'Notifications'),
    (Icons.help_outline, 'Help'),
    (Icons.info_outline, 'About'),
  ];

  void _openOrdersSheet(BuildContext context, String userId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _OrdersHistorySheet(userId: userId),
    );
  }

  void _openInfoSheet(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String body,
    String? copyText,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderGray,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(icon, color: AppColors.primary, size: 24),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                body,
                style: TextStyle(
                  fontSize: 14.5.sp,
                  color: AppColors.mutedText,
                  height: 1.5,
                ),
              ),
              if (copyText != null) ...[
                SizedBox(height: 16.h),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: copyText));
                    Navigator.of(sheetContext).pop();
                    AppSnackbar.show(context, 'Copied "$copyText"');
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text('Copy $copyText'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _handleTileTap(BuildContext context, String title, String userId) {
    switch (title) {
      case 'My Profile':
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MyProfilePage()),
        );
      case 'Delivery Address':
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const SelectLocationPage(popOnComplete: true),
          ),
        );
      case 'Orders':
        _openOrdersSheet(context, userId);
      case 'Payment Methods':
        _openInfoSheet(
          context,
          title: 'Payment Methods',
          icon: Icons.payment_outlined,
          body: 'Supported checkout options:\n'
              '• Card (•••• 4242)\n'
              '• UPI / Instant Wallet\n'
              '• Cash on Delivery\n\n'
              'You can switch between payment options directly inside the Checkout sheet.',
        );
      case 'Promo Code':
        _openInfoSheet(
          context,
          title: 'Active Promo Codes',
          icon: Icons.local_offer_outlined,
          body:
              'Use code FRESH10 at checkout for 10% off your organic grocery basket, or NECTAR20 for 20% off weekend bundles.',
          copyText: 'FRESH10',
        );
      case 'Notifications':
        _openInfoSheet(
          context,
          title: 'Order & Promo Notifications',
          icon: Icons.notifications_none_outlined,
          body:
              'Real-time order updates and email verification OTP codes are active for your verified email account.',
        );
      case 'Help':
        _openInfoSheet(
          context,
          title: 'Help & Support',
          icon: Icons.help_outline,
          body:
              'Need assistance with an order, delivery address, or refund? Reach Nectar Support 24/7 at support@nectarmarket.app.',
          copyText: 'support@nectarmarket.app',
        );
      case 'About':
        _openInfoSheet(
          context,
          title: 'About Nectar Groceries',
          icon: Icons.info_outline,
          body: 'Nectar Market v0.1.0\n'
              'Fresh produce, artisanal bakery items, dairy, seafood, and chilled beverages delivered fast.\n'
              'Powered by Flutter, BLoC, and Supabase (Auth OTP, Google OAuth & Realtime PostgreSQL).',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state.user;
        if (user == null) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Column(
              children: [
                const Expanded(
                  child: EmptyState(
                    icon: Icons.person_outline,
                    message:
                        'No user logged in\nPlease login to view your account',
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(25.w, 0, 25.w, 24.h),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52.h < 48 ? 48 : 52.h,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.signIn),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(19.r),
                        ),
                      ),
                      child: Text(
                        'Please Login',
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(25.w, 22.h, 25.w, 24.h),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const MyProfilePage(),
                              ),
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(27.r),
                                  child: CachedProductImage(
                                    imageUrl: (user.photoUrl != null &&
                                            user.photoUrl!.isNotEmpty)
                                        ? user.photoUrl!
                                        : AppAssets.appIcon,
                                    width: 64,
                                    height: 64,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  right: -2,
                                  bottom: -2,
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.8,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 20.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        user.name ?? 'User',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.darkText,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    GestureDetector(
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => const MyProfilePage(),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.edit_outlined,
                                        color: AppColors.primary,
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  user.email ?? 'No email',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: AppColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView.separated(
                        itemCount: _tiles.length,
                        separatorBuilder: (context, index) => const Divider(),
                        itemBuilder: (context, index) {
                          final (icon, title) = _tiles[index];
                          return StaggeredEntrance(
                            index: index,
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 25.w,
                                vertical: 4.h,
                              ),
                              leading: Icon(
                                icon,
                                color: AppColors.darkText,
                                size: 22,
                              ),
                              title: Text(
                                title,
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkText,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: AppColors.darkText,
                              ),
                              onTap: () =>
                                  _handleTileTap(context, title, user.id),
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(),
                    Padding(
                      padding: EdgeInsets.fromLTRB(25.w, 16.h, 25.w, 22.h),
                      child: SizedBox(
                        width: double.infinity,
                        height: 67.h < 48 ? 48 : 67.h,
                        child: ElevatedButton(
                          onPressed: () => context
                              .read<AuthBloc>()
                              .add(const AuthSignOutRequested()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.surfaceGray,
                            foregroundColor: AppColors.primary,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(horizontal: 22.w),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(19.r),
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Icon(
                                  Icons.logout,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              Text(
                                'Log Out',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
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

class _OrdersHistorySheet extends StatefulWidget {
  final String userId;

  const _OrdersHistorySheet({required this.userId});

  @override
  State<_OrdersHistorySheet> createState() => _OrdersHistorySheetState();
}

class _OrdersHistorySheetState extends State<_OrdersHistorySheet> {
  late final Future<List<Map<String, dynamic>>> _ordersFuture = _loadOrders();

  Future<List<Map<String, dynamic>>> _loadOrders() async {
    try {
      final rows = await Supabase.instance.client
          .from(SupabaseTables.orders)
          .select('id, items, total_amount, status, created_at')
          .eq('user_id', widget.userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows);
    } catch (_) {
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.65,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(22.w, 16.h, 22.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderGray,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'Order History',
                style: TextStyle(
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkText,
                ),
              ),
              SizedBox(height: 12.h),
              Flexible(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _ordersFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }
                    final orders = snapshot.data ?? const [];
                    if (orders.isEmpty) {
                      return const EmptyState(
                        icon: Icons.shopping_bag_outlined,
                        message: 'No orders placed yet.',
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      itemCount: orders.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        final rawItems =
                            order['items'] as List<dynamic>? ?? const [];
                        final total =
                            (order['total_amount'] as num?)?.toDouble() ?? 0.0;
                        final status = order['status']?.toString() ?? 'placed';
                        final itemSummary = rawItems
                            .whereType<Map<String, dynamic>>()
                            .map((i) => '${i['name']} ×${i['quantity']}')
                            .take(3)
                            .join(', ');
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '\$${total.toStringAsFixed(2)} • ${rawItems.length} item(s)',
                            style: TextStyle(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkText,
                            ),
                          ),
                          subtitle: Text(
                            itemSummary.isEmpty ? 'Grocery order' : itemSummary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Chip(
                            label: Text(
                              status.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.12),
                            side: BorderSide.none,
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

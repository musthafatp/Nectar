import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_tables.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/cart_item.dart';

class OrderRemoteDataSource {
  final SupabaseClient _supabase;

  const OrderRemoteDataSource(this._supabase);

  /// Saves an order row to the Supabase `orders` table.
  Future<void> placeOrder(List<CartItem> items) async {
    final totalAmount = items.fold<double>(
      0,
      (accumulator, item) => accumulator + item.total,
    );
    final userId = _supabase.auth.currentUser?.id;
    try {
      await _supabase.from(SupabaseTables.orders).insert({
        'items': items
            .map(
              (item) => {
                'name': item.product.name,
                'price': item.product.price,
                'quantity': item.quantity,
                'total': item.total,
                'image': item.product.image,
              },
            )
            .toList(),
        'total_amount': totalAmount,
        if (userId != null) 'user_id': userId,
      });
    } on PostgrestException catch (e) {
      throw AppFailure(
        e.message.isNotEmpty
            ? 'Could not save order: ${e.message}'
            : 'Failed to save your order. Please try again.',
      );
    } on SocketException {
      throw const AppFailure(
        'Network error. Please check your connection and try again.',
      );
    } on TimeoutException {
      throw const AppFailure('Request timed out. Please try again.');
    } catch (_) {
      throw const AppFailure('Failed to save your order. Please try again.');
    }
  }
}

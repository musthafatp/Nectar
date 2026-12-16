import 'package:equatable/equatable.dart';

import '../../../catalog/domain/entities/product.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

/// Add [quantity] of [product] (merges with any existing line).
final class CartItemAdded extends CartEvent {
  final Product product;
  final int quantity;

  const CartItemAdded(this.product, {this.quantity = 1});

  @override
  List<Object?> get props => [product, quantity];
}

/// Add every product once (used by "Add All To Cart" on Favourites).
final class CartItemsAdded extends CartEvent {
  final List<Product> products;

  const CartItemsAdded(this.products);

  @override
  List<Object?> get props => [products];
}

final class CartItemRemoved extends CartEvent {
  final String productId;

  const CartItemRemoved(this.productId);

  @override
  List<Object?> get props => [productId];
}

final class CartItemQuantityChanged extends CartEvent {
  final String productId;
  final int quantity;

  const CartItemQuantityChanged(this.productId, this.quantity);

  @override
  List<Object?> get props => [productId, quantity];
}

final class CartItemIncremented extends CartEvent {
  final String productId;

  const CartItemIncremented(this.productId);

  @override
  List<Object?> get props => [productId];
}

final class CartItemDecremented extends CartEvent {
  final String productId;

  const CartItemDecremented(this.productId);

  @override
  List<Object?> get props => [productId];
}

final class CartCheckoutRequested extends CartEvent {
  const CartCheckoutRequested();
}

final class CartCleared extends CartEvent {
  const CartCleared();
}

/// Reloads persisted cart for the currently signed-in [userId], or clears
/// in-memory cart when signed out / switching users.
final class CartUserChanged extends CartEvent {
  final String? userId;

  const CartUserChanged(this.userId);

  @override
  List<Object?> get props => [userId];
}

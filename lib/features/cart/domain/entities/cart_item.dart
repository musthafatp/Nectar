import 'package:equatable/equatable.dart';

import '../../../catalog/domain/entities/product.dart';

/// One line of the cart: a product plus how many.
///
/// Migrated from the old `utils/cart_and_favourite.dart` globals
/// (`List<Product> cartItems` had no quantity at all — quantity was
/// tracked separately by list index in the old cart page).
class CartItem extends Equatable {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        product: Product.fromJson(
          (json['product'] as Map<String, dynamic>?) ?? const {},
        ),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      );

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
      };

  double get total => product.price * quantity;

  CartItem copyWithQuantity(int quantity) =>
      CartItem(product: product, quantity: quantity);

  @override
  List<Object?> get props => [product, quantity];
}

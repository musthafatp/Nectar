import 'package:equatable/equatable.dart';

import '../../domain/entities/cart_item.dart';

enum CartStatus { initial, checkingOut, orderPlaced, failure }

class CartState extends Equatable {
  /// Keyed by product id, so quantity/removal never depends on
  /// list indices (the old page used `Map<int, int>` by index).
  final Map<String, CartItem> items;
  final CartStatus status;
  final String? message;

  const CartState({
    this.items = const {},
    this.status = CartStatus.initial,
    this.message,
  });

  List<CartItem> get itemList => items.values.toList(growable: false);

  double get totalAmount =>
      items.values.fold(0, (accumulator, item) => accumulator + item.total);

  /// Total number of units — used for the cart tab badge.
  int get totalQuantity => items.values.fold(
        0,
        (accumulator, item) => accumulator + item.quantity,
      );

  bool get isEmpty => items.isEmpty;
  bool get isCheckingOut => status == CartStatus.checkingOut;

  /// [clearMessage] exists because `message ?? this.message` can
  /// never reset a stale failure message back to null.
  CartState copyWith({
    Map<String, CartItem>? items,
    CartStatus? status,
    String? message,
    bool clearMessage = false,
  }) {
    return CartState(
      items: items ?? this.items,
      status: status ?? this.status,
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [items, status, message];
}

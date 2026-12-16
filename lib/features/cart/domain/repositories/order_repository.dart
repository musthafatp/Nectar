import '../entities/cart_item.dart';

/// Persists a completed order. The cart itself lives in memory
/// (`CartBloc`); only checkout hits the backend.
abstract interface class OrderRepository {
  Future<void> placeOrder(List<CartItem> items);
}

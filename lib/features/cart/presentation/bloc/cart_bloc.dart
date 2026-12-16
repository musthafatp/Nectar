import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/storage/local_user_store.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/order_repository.dart';
import 'cart_event.dart';
import 'cart_state.dart';

export 'cart_event.dart';
export 'cart_state.dart';

/// Replaces the old global `cartItems` list + free functions.
/// Provided once at the app root, so Home / Detail / Favourites /
/// Cart tab all share the same cart and persist it locally across restarts.
class CartBloc extends Bloc<CartEvent, CartState> {
  final OrderRepository _orderRepository;
  final LocalUserStore? _localStore;
  String? _activeUserId;

  CartBloc(
    this._orderRepository, {
    LocalUserStore? localStore,
    String? initialUserId,
  })  : _localStore = localStore,
        _activeUserId = initialUserId,
        super(
          CartState(
            items: (localStore != null && initialUserId != null)
                ? localStore.loadCart(userId: initialUserId)
                : const {},
          ),
        ) {
    on<CartUserChanged>((event, emit) {
      if (_activeUserId == event.userId) return;
      _activeUserId = event.userId;
      final store = _localStore;
      final userId = event.userId;
      final restored = (store != null && userId != null)
          ? store.loadCart(userId: userId)
          : const <String, CartItem>{};
      emit(CartState(items: restored));
    });
    on<CartItemAdded>((event, emit) {
      final items = _withAdded(state.items, event.product, event.quantity);
      _persist(items);
      emit(state.copyWith(
          items: items,
          status: CartStatus.initial,
          clearMessage: true));
    });

    on<CartItemsAdded>((event, emit) {
      var items = state.items;
      for (final product in event.products) {
        items = _withAdded(items, product, 1);
      }
      _persist(items);
      emit(state.copyWith(
          items: items, status: CartStatus.initial, clearMessage: true));
    });

    on<CartItemRemoved>((event, emit) {
      final items = Map.of(state.items)..remove(event.productId);
      _persist(items);
      emit(state.copyWith(
          items: items, status: CartStatus.initial, clearMessage: true));
    });

    on<CartItemQuantityChanged>((event, emit) {
      final items = _withQuantity(state.items, event.productId, event.quantity);
      _persist(items);
      emit(state.copyWith(
          items: items,
          status: CartStatus.initial,
          clearMessage: true));
    });

    on<CartItemIncremented>((event, emit) {
      final item = state.items[event.productId];
      if (item == null) return;
      final items =
          _withQuantity(state.items, event.productId, item.quantity + 1);
      _persist(items);
      emit(state.copyWith(
          items: items,
          status: CartStatus.initial,
          clearMessage: true));
    });

    on<CartItemDecremented>((event, emit) {
      final item = state.items[event.productId];
      if (item == null) return;
      // Decrementing past 1 removes the line (the old page ignored
      // it and required the ✕ button instead).
      final items =
          _withQuantity(state.items, event.productId, item.quantity - 1);
      _persist(items);
      emit(state.copyWith(
          items: items,
          status: CartStatus.initial,
          clearMessage: true));
    });

    on<CartCleared>((event, emit) {
      _persist(const {});
      emit(state.copyWith(
          items: const {}, status: CartStatus.initial, clearMessage: true));
    });

    on<CartCheckoutRequested>((event, emit) async {
      if (state.items.isEmpty) return;
      emit(state.copyWith(status: CartStatus.checkingOut, clearMessage: true));
      try {
        await _orderRepository.placeOrder(state.itemList);
        _persist(const {});
        emit(state.copyWith(
            items: const {},
            status: CartStatus.orderPlaced,
            clearMessage: true));
      } on AppFailure catch (failure) {
        emit(state.copyWith(
            status: CartStatus.failure, message: failure.message));
      } catch (_) {
        emit(state.copyWith(
            status: CartStatus.failure,
            message: 'Checkout failed. Please try again.'));
      }
    });
  }

  void _persist(Map<String, CartItem> items) {
    final store = _localStore;
    final userId = _activeUserId;
    if (store == null || userId == null || userId.isEmpty) return;
    unawaited(store.saveCart(items, userId: userId));
  }

  Map<String, CartItem> _withAdded(
    Map<String, CartItem> items,
    Product product,
    int quantity,
  ) {
    final next = Map.of(items);
    final existing = next[product.id];
    next[product.id] = CartItem(
      product: product,
      quantity: (existing?.quantity ?? 0) + quantity,
    );
    return next;
  }

  Map<String, CartItem> _withQuantity(
    Map<String, CartItem> items,
    String productId,
    int quantity,
  ) {
    final next = Map.of(items);
    if (quantity <= 0) {
      next.remove(productId);
    } else if (next.containsKey(productId)) {
      next[productId] = next[productId]!.copyWithQuantity(quantity);
    }
    return next;
  }
}

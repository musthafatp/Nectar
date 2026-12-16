import 'package:nectar/core/errors/app_failure.dart';
import 'package:nectar/features/cart/domain/entities/cart_item.dart';
import 'package:nectar/features/cart/domain/repositories/order_repository.dart';
import 'package:nectar/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:nectar/features/catalog/domain/entities/product.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeOrderRepository implements OrderRepository {
  List<CartItem>? savedItems;
  bool shouldFail = false;

  @override
  Future<void> placeOrder(List<CartItem> items) async {
    if (shouldFail) throw const AppFailure('Failed to save your order.');
    savedItems = items;
  }
}

const apple = Product(
  id: 'apple-1',
  name: 'Apple',
  price: 2.5,
  description: 'Fresh apple',
  image: 'https://example.com/apple.png',
  rating: 4.5,
  reviewCount: 12,
  quantity: '1kg',
);

void main() {
  group('CartBloc', () {
    late FakeOrderRepository repository;
    late CartBloc bloc;

    setUp(() {
      repository = FakeOrderRepository();
      bloc = CartBloc(repository);
      addTearDown(bloc.close);
    });

    Future<CartState> nextState(bool Function(CartState) predicate) {
      return bloc.stream.firstWhere(predicate);
    }

    test('adding the same product merges quantities by product id', () async {
      final first = nextState((s) => s.items.isNotEmpty);
      bloc.add(const CartItemAdded(apple));
      var state = await first;
      expect(state.items[apple.id]?.quantity, 1);

      final merged = nextState((s) => s.items[apple.id]?.quantity == 3);
      bloc.add(const CartItemAdded(apple, quantity: 2));
      state = await merged;
      expect(state.items.length, 1);
      expect(state.items[apple.id]?.total, 7.5);
    });

    test('decrementing a quantity of 1 removes the line', () async {
      final added = nextState((s) => s.items.isNotEmpty);
      bloc.add(const CartItemAdded(apple));
      await added;

      final removed = nextState((s) => s.isEmpty);
      bloc.add(CartItemDecremented(apple.id));
      final state = await removed;
      expect(state.isEmpty, isTrue);
    });

    test('checkout saves the order and clears the cart', () async {
      final added = nextState((s) => s.items.isNotEmpty);
      bloc.add(const CartItemAdded(apple, quantity: 2));
      await added;

      final placed = nextState((s) => s.status == CartStatus.orderPlaced);
      bloc.add(const CartCheckoutRequested());
      final state = await placed;

      expect(state.isEmpty, isTrue);
      expect(repository.savedItems, hasLength(1));
      expect(repository.savedItems!.first.quantity, 2);
      expect(repository.savedItems!.first.total, 5.0);
    });

    test(
        'mutating the cart after a failed checkout resets status '
        'and clears the stale message', () async {
      repository.shouldFail = true;
      final added = nextState((s) => s.items.isNotEmpty);
      bloc.add(const CartItemAdded(apple));
      await added;

      final failed = nextState((s) => s.status == CartStatus.failure);
      bloc.add(const CartCheckoutRequested());
      await failed;

      final reset = nextState(
        (s) => s.status == CartStatus.initial && s.message == null,
      );
      bloc.add(CartItemIncremented(apple.id));
      final state = await reset;

      expect(state.items[apple.id]?.quantity, 2);
    });

    test('failed checkout keeps the cart items', () async {
      repository.shouldFail = true;
      final added = nextState((s) => s.items.isNotEmpty);
      bloc.add(const CartItemAdded(apple));
      await added;

      final failed = nextState((s) => s.status == CartStatus.failure);
      bloc.add(const CartCheckoutRequested());
      final state = await failed;

      expect(state.message, contains('Failed'));
      expect(state.items, isNotEmpty);
    });
  });
}

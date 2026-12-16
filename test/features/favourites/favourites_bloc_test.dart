import 'package:nectar/features/catalog/domain/entities/product.dart';
import 'package:nectar/features/favourites/presentation/bloc/favourites_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

const milk = Product(
  id: 'milk-1',
  name: 'Milk',
  price: 1.8,
  description: 'Whole milk',
  image: 'https://example.com/milk.png',
  rating: 4.0,
  reviewCount: 3,
  quantity: '1L',
);

void main() {
  group('FavouritesBloc', () {
    late FavouritesBloc bloc;

    setUp(() {
      bloc = FavouritesBloc();
      addTearDown(bloc.close);
    });

    test('toggle adds then removes the same product', () async {
      final added = bloc.stream.firstWhere((s) => s.isFavourite(milk.id));
      bloc.add(const FavouriteToggled(milk));
      var state = await added;
      expect(state.items, contains(milk));

      final removed = bloc.stream.firstWhere((s) => s.items.isEmpty);
      bloc.add(const FavouriteToggled(milk));
      state = await removed;
      expect(state.isFavourite(milk.id), isFalse);
    });

    test('clear empties the list', () async {
      final added = bloc.stream.firstWhere((s) => s.items.isNotEmpty);
      bloc.add(const FavouriteToggled(milk));
      await added;

      final cleared = bloc.stream.firstWhere((s) => s.items.isEmpty);
      bloc.add(const FavouritesCleared());
      final state = await cleared;
      expect(state.items, isEmpty);
    });
  });
}

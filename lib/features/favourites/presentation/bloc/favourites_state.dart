import 'package:equatable/equatable.dart';

import '../../../catalog/domain/entities/product.dart';

class FavouritesState extends Equatable {
  final List<Product> items;

  const FavouritesState([this.items = const []]);

  bool isFavourite(String productId) =>
      items.any((product) => product.id == productId);

  @override
  List<Object?> get props => [items];
}

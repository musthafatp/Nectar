import 'package:equatable/equatable.dart';

import '../../../catalog/domain/entities/product.dart';

sealed class BeveragesEvent extends Equatable {
  const BeveragesEvent();

  @override
  List<Object?> get props => [];
}

final class BeveragesStarted extends BeveragesEvent {
  const BeveragesStarted();
}

final class BeveragesProductsChanged extends BeveragesEvent {
  final List<Product> products;

  const BeveragesProductsChanged(this.products);

  @override
  List<Object?> get props => [products];
}

final class BeveragesSearchChanged extends BeveragesEvent {
  final String query;

  const BeveragesSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

final class BeveragesFailed extends BeveragesEvent {
  final String message;

  const BeveragesFailed(this.message);

  @override
  List<Object?> get props => [message];
}

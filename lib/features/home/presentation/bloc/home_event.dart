import 'package:equatable/equatable.dart';

import '../../../catalog/domain/entities/product.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

final class HomeExclusiveChanged extends HomeEvent {
  final List<Product> products;

  const HomeExclusiveChanged(this.products);

  @override
  List<Object?> get props => [products];
}

final class HomeBestSellingChanged extends HomeEvent {
  final List<Product> products;

  const HomeBestSellingChanged(this.products);

  @override
  List<Object?> get props => [products];
}

final class HomeGroceriesChanged extends HomeEvent {
  final List<Product> products;

  const HomeGroceriesChanged(this.products);

  @override
  List<Object?> get props => [products];
}

final class HomeSectionFailed extends HomeEvent {
  final String message;

  const HomeSectionFailed(this.message);

  @override
  List<Object?> get props => [message];
}

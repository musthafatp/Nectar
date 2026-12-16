import 'package:equatable/equatable.dart';

import '../../../catalog/domain/entities/product.dart';

enum HomeStatus { initial, loading, ready, failure }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<Product> exclusive;
  final List<Product> bestSelling;
  final List<Product> groceries;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.exclusive = const [],
    this.bestSelling = const [],
    this.groceries = const [],
    this.errorMessage,
  });

  bool get isLoading =>
      status == HomeStatus.initial || status == HomeStatus.loading;

  HomeState copyWith({
    HomeStatus? status,
    List<Product>? exclusive,
    List<Product>? bestSelling,
    List<Product>? groceries,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      exclusive: exclusive ?? this.exclusive,
      bestSelling: bestSelling ?? this.bestSelling,
      groceries: groceries ?? this.groceries,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        exclusive,
        bestSelling,
        groceries,
        errorMessage,
      ];
}

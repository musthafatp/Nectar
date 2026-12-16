import 'package:equatable/equatable.dart';

import '../../../catalog/domain/entities/product.dart';

enum BeveragesStatus { initial, loading, ready, failure }

class BeveragesState extends Equatable {
  final BeveragesStatus status;
  final List<Product> products;
  final String query;
  final String? errorMessage;

  const BeveragesState({
    this.status = BeveragesStatus.initial,
    this.products = const [],
    this.query = '',
    this.errorMessage,
  });

  bool get isLoading =>
      status == BeveragesStatus.initial || status == BeveragesStatus.loading;

  List<Product> get visibleProducts {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return products;
    return products
        .where((product) => product.name.toLowerCase().contains(q))
        .toList(growable: false);
  }

  BeveragesState copyWith({
    BeveragesStatus? status,
    List<Product>? products,
    String? query,
    String? errorMessage,
  }) {
    return BeveragesState(
      status: status ?? this.status,
      products: products ?? this.products,
      query: query ?? this.query,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, products, query, errorMessage];
}

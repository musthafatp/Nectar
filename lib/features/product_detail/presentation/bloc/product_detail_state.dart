import 'package:equatable/equatable.dart';

class ProductDetailState extends Equatable {
  final int quantity;
  final bool isDetailExpanded;

  const ProductDetailState({this.quantity = 1, this.isDetailExpanded = true});

  ProductDetailState copyWith({int? quantity, bool? isDetailExpanded}) {
    return ProductDetailState(
      quantity: quantity ?? this.quantity,
      isDetailExpanded: isDetailExpanded ?? this.isDetailExpanded,
    );
  }

  @override
  List<Object?> get props => [quantity, isDetailExpanded];
}

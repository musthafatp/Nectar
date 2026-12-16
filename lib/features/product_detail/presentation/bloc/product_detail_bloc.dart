import 'package:flutter_bloc/flutter_bloc.dart';

import 'product_detail_event.dart';
import 'product_detail_state.dart';

export 'product_detail_event.dart';
export 'product_detail_state.dart';

/// Local UI state for the detail page (quantity, expandable section).
/// Favourite state lives in `FavouritesBloc`, cart in `CartBloc`.
class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  ProductDetailBloc() : super(const ProductDetailState()) {
    on<ProductDetailQuantityIncremented>((event, emit) {
      emit(state.copyWith(quantity: state.quantity + 1));
    });

    on<ProductDetailQuantityDecremented>((event, emit) {
      if (state.quantity > 1) {
        emit(state.copyWith(quantity: state.quantity - 1));
      }
    });

    on<ProductDetailSectionToggled>((event, emit) {
      emit(state.copyWith(isDetailExpanded: !state.isDetailExpanded));
    });
  }
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../catalog/domain/repositories/product_repository.dart';
import 'beverages_event.dart';
import 'beverages_state.dart';

export 'beverages_event.dart';
export 'beverages_state.dart';

/// Drives the Beverages page (Firestore stream + client-side search),
/// replacing the old page's `StreamBuilder` + `setState` filtering.
class BeveragesBloc extends Bloc<BeveragesEvent, BeveragesState> {
  final ProductRepository _repository;
  StreamSubscription<dynamic>? _subscription;

  BeveragesBloc(this._repository) : super(const BeveragesState()) {
    on<BeveragesStarted>((event, emit) {
      emit(state.copyWith(status: BeveragesStatus.loading));
      _subscription?.cancel();
      _subscription = _repository.watchBeverages().listen(
            (products) => add(BeveragesProductsChanged(products)),
            onError: (Object e) => add(BeveragesFailed(e.toString())),
          );
    });

    on<BeveragesProductsChanged>((event, emit) {
      emit(state.copyWith(
          status: BeveragesStatus.ready, products: event.products));
    });

    on<BeveragesSearchChanged>((event, emit) {
      emit(state.copyWith(query: event.query));
    });

    on<BeveragesFailed>((event, emit) {
      emit(state.copyWith(
          status: BeveragesStatus.failure, errorMessage: event.message));
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}

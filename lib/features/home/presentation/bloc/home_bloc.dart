import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../catalog/domain/repositories/product_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

export 'home_event.dart';
export 'home_state.dart';

/// Subscribes to the three home Firestore collections and merges
/// them into one state. Replaces the three `StreamBuilder`s that
/// were hard-coded into the old `HomeScreen.build`.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final ProductRepository _repository;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  HomeBloc(this._repository) : super(const HomeState()) {
    on<HomeStarted>((event, emit) {
      emit(state.copyWith(status: HomeStatus.loading, clearErrorMessage: true));
      _cancelSubscriptions();
      _subscriptions.addAll([
        _repository.watchExclusive().listen(
              (products) => add(HomeExclusiveChanged(products)),
              onError: (Object e) => add(HomeSectionFailed(e.toString())),
            ),
        _repository.watchBestSelling().listen(
              (products) => add(HomeBestSellingChanged(products)),
              onError: (Object e) => add(HomeSectionFailed(e.toString())),
            ),
        _repository.watchGroceries().listen(
              (products) => add(HomeGroceriesChanged(products)),
              onError: (Object e) => add(HomeSectionFailed(e.toString())),
            ),
      ]);
    });

    on<HomeExclusiveChanged>((event, emit) {
      emit(state.copyWith(
          status: HomeStatus.ready,
          exclusive: event.products,
          clearErrorMessage: true));
    });

    on<HomeBestSellingChanged>((event, emit) {
      emit(state.copyWith(
          status: HomeStatus.ready,
          bestSelling: event.products,
          clearErrorMessage: true));
    });

    on<HomeGroceriesChanged>((event, emit) {
      emit(state.copyWith(
          status: HomeStatus.ready,
          groceries: event.products,
          clearErrorMessage: true));
    });

    on<HomeSectionFailed>((event, emit) {
      emit(state.copyWith(
          status: HomeStatus.failure, errorMessage: event.message));
    });
  }

  void _cancelSubscriptions() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  @override
  Future<void> close() async {
    _cancelSubscriptions();
    return super.close();
  }
}

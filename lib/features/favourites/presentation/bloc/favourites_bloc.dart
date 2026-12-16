import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/storage/local_user_store.dart';
import '../../../catalog/domain/entities/product.dart';
import 'favourites_event.dart';
import 'favourites_state.dart';

export 'favourites_event.dart';
export 'favourites_state.dart';

/// Persists favourites per signed-in user across app closes and reopens.
class FavouritesBloc extends Bloc<FavouritesEvent, FavouritesState> {
  final LocalUserStore? _localStore;
  String? _activeUserId;

  FavouritesBloc({
    LocalUserStore? localStore,
    String? initialUserId,
  })  : _localStore = localStore,
        _activeUserId = initialUserId,
        super(
          FavouritesState(
            (localStore != null && initialUserId != null)
                ? localStore.loadFavourites(userId: initialUserId)
                : const [],
          ),
        ) {
    on<FavouritesUserChanged>((event, emit) {
      if (_activeUserId == event.userId) return;
      _activeUserId = event.userId;
      final store = _localStore;
      final userId = event.userId;
      final restored = (store != null && userId != null)
          ? store.loadFavourites(userId: userId)
          : const <Product>[];
      emit(FavouritesState(restored));
    });

    on<FavouriteToggled>((event, emit) {
      final exists = state.items.any((item) => item.id == event.product.id);
      final nextItems = exists
          ? state.items
              .where((item) => item.id != event.product.id)
              .toList(growable: false)
          : [...state.items, event.product];
      _persist(nextItems);
      emit(FavouritesState(nextItems));
    });

    on<FavouritesCleared>((event, emit) {
      _persist(const []);
      emit(const FavouritesState());
    });
  }

  void _persist(List<Product> items) {
    final store = _localStore;
    final userId = _activeUserId;
    if (store == null || userId == null || userId.isEmpty) return;
    unawaited(store.saveFavourites(items, userId: userId));
  }
}

import 'package:equatable/equatable.dart';

import '../../../catalog/domain/entities/product.dart';

sealed class FavouritesEvent extends Equatable {
  const FavouritesEvent();

  @override
  List<Object?> get props => [];
}

/// Add if absent, remove if present.
final class FavouriteToggled extends FavouritesEvent {
  final Product product;

  const FavouriteToggled(this.product);

  @override
  List<Object?> get props => [product];
}

final class FavouritesCleared extends FavouritesEvent {
  const FavouritesCleared();
}

/// Reloads persisted favourites for the signed-in [userId], or clears
/// in-memory favourites on sign-out / account switch.
final class FavouritesUserChanged extends FavouritesEvent {
  final String? userId;

  const FavouritesUserChanged(this.userId);

  @override
  List<Object?> get props => [userId];
}

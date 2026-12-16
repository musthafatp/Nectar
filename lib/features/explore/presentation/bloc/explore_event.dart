import 'package:equatable/equatable.dart';

sealed class ExploreEvent extends Equatable {
  const ExploreEvent();

  @override
  List<Object?> get props => [];
}

final class ExploreSearchChanged extends ExploreEvent {
  final String query;

  const ExploreSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

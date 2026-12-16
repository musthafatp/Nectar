import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/category_data.dart';
import 'explore_event.dart';
import 'explore_state.dart';

export 'explore_event.dart';
export 'explore_state.dart';

/// Filters the static category catalogue by the search query —
/// the logic previously in `ExplorePageState.filterSearch`.
class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  ExploreBloc() : super(const ExploreState()) {
    on<ExploreSearchChanged>((event, emit) {
      final query = event.query.trim().toLowerCase();
      emit(
        state.copyWith(
          query: event.query,
          categories: query.isEmpty
              ? CategoryData.all
              : CategoryData.all
                  .where(
                    (category) => category.name.toLowerCase().contains(query),
                  )
                  .toList(growable: false),
        ),
      );
    });
  }
}

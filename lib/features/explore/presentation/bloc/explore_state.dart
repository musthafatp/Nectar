import 'package:equatable/equatable.dart';

import '../../data/category_data.dart';
import '../../domain/entities/category.dart';

class ExploreState extends Equatable {
  final String query;
  final List<Category> categories;

  const ExploreState({this.query = '', this.categories = CategoryData.all});

  ExploreState copyWith({String? query, List<Category>? categories}) {
    return ExploreState(
      query: query ?? this.query,
      categories: categories ?? this.categories,
    );
  }

  @override
  List<Object?> get props => [query, categories];
}

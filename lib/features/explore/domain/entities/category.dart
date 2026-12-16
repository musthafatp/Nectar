import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Explore category tile. [image] may be an asset path or a URL —
/// same data the old `ExplorePage` kept in `Map<String, dynamic>`s.
class Category extends Equatable {
  final String name;
  final String image;
  final Color color;
  final Color borderColor;
  final String route;

  const Category({
    required this.name,
    required this.image,
    required this.color,
    required this.borderColor,
    required this.route,
  });

  bool get isNetworkImage =>
      image.startsWith('http://') || image.startsWith('https://');

  @override
  List<Object?> get props => [name, image, color, borderColor, route];
}

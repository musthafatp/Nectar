import 'package:flutter/material.dart';

import '../domain/entities/category.dart';

/// Complete 8-category grocery catalogue with custom studio artwork.
abstract final class CategoryData {
  static const List<Category> all = [
    Category(
      name: 'Fresh Fruits\n& Vegetables',
      image: 'assets/images/categories/fruits_veg.jpg',
      color: Color(0x1A53B175),
      borderColor: Color(0xB353B175),
      route: '/fruits',
    ),
    Category(
      name: 'Cooking Oil\n& Spices',
      image: 'assets/images/categories/oils_spices.jpg',
      color: Color(0x1AF8A44C),
      borderColor: Color(0xB3F8A44C),
      route: '/oil',
    ),
    Category(
      name: 'Meat & Seafood',
      image: 'assets/images/categories/meat_fish.jpg',
      color: Color(0x40F7A593),
      borderColor: Color(0xFFF7A593),
      route: '/meat',
    ),
    Category(
      name: 'Bakery & Snacks',
      image: 'assets/images/categories/bakery_snacks.jpg',
      color: Color(0x40D3B0E0),
      borderColor: Color(0xFFD3B0E0),
      route: '/bakery',
    ),
    Category(
      name: 'Dairy & Eggs',
      image: 'assets/images/categories/dairy_eggs.jpg',
      color: Color(0x40FDE598),
      borderColor: Color(0xFFFDE598),
      route: '/dairy',
    ),
    Category(
      name: 'Beverages\n& Juices',
      image: 'assets/images/categories/beverages_juices.jpg',
      color: Color(0x40B7DFF5),
      borderColor: Color(0xFFB7DFF5),
      route: '/beverages',
    ),
    Category(
      name: 'Grains, Rice\n& Pulses',
      image: 'assets/images/categories/grains_pulses.jpg',
      color: Color(0x26E6B86A),
      borderColor: Color(0xFFE6B86A),
      route: '/grains',
    ),
    Category(
      name: 'Dry Fruits\n& Honey',
      image: 'assets/images/categories/dry_fruits.jpg',
      color: Color(0x26C98A4B),
      borderColor: Color(0xFFC98A4B),
      route: '/dryfruits',
    ),
  ];
}

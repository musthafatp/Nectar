import 'package:equatable/equatable.dart';

/// Domain entity for a grocery product.
///
/// Extracted from the old `widgets/product_detail.dart`, which mixed
/// this model, a Firestore service and the detail page in one file.
class Product extends Equatable {
  final String id;
  final String name;
  final double price;
  final String description;
  final double rating;
  final int reviewCount;
  final String image;
  final String quantity;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.image,
    required this.rating,
    required this.reviewCount,
    required this.quantity,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        description: json['description']?.toString() ?? '',
        image: json['image']?.toString() ?? '',
        rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
        reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
        quantity: json['quantity']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'description': description,
        'image': image,
        'rating': rating,
        'reviewCount': reviewCount,
        'quantity': quantity,
      };

  @override
  List<Object?> get props => [
        id,
        name,
        price,
        description,
        image,
        rating,
        reviewCount,
        quantity,
      ];
}

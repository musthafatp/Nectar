import '../../domain/entities/product.dart';

/// Supabase / Postgres (de)serialization for [Product].
///
/// Supports snake_case columns (`review_count`) as well as legacy
/// camelCase (`reviewCount`) and list/string image values.
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.price,
    required super.description,
    required super.image,
    required super.rating,
    required super.reviewCount,
    required super.quantity,
  });

  factory ProductModel.fromSupabase(Map<String, dynamic> row) {
    final id = row['id']?.toString() ?? '';
    return ProductModel.fromMap(id, row);
  }

  factory ProductModel.fromMap(String id, Map<String, dynamic> data) {
    return ProductModel(
      id: id,
      name: data['name']?.toString() ?? '',
      price: _toDouble(data['price']),
      description:
          data['description']?.toString() ?? 'No description available.',
      image: _resolveImage(data),
      rating: _toDouble(data['rating']),
      reviewCount: _toInt(data['review_count'] ?? data['reviewCount']),
      quantity: data['quantity']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'description': description,
      'rating': rating,
      'review_count': reviewCount,
      'image': image,
      'quantity': quantity,
    };
  }

  static String _resolveImage(Map<String, dynamic> data) {
    final image = data['image'];
    if (image is String && image.isNotEmpty) return image;
    final images = data['images'];
    if (images is List && images.isNotEmpty) {
      return images.first.toString();
    }
    return '';
  }

  static double _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static int _toInt(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

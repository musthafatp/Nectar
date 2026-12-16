import '../entities/product.dart';

/// Read access to the product collections.
///
/// Replaces the unused `ProductService` (`products` collection) that
/// lived inside the old `product_detail.dart`.
abstract interface class ProductRepository {
  Stream<List<Product>> watchExclusive();
  Stream<List<Product>> watchBestSelling();
  Stream<List<Product>> watchGroceries();
  Stream<List<Product>> watchBeverages();
}

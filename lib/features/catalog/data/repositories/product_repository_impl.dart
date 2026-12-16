import '../../../../core/constants/supabase_tables.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../catalog_seed.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _dataSource;

  const ProductRepositoryImpl(this._dataSource);

  Stream<List<Product>> _watchWithSeedFallback(String section) {
    return _dataSource.watchSection(section).map((rows) {
      if (rows.isEmpty) {
        return CatalogSeed.bySection(section);
      }
      // Prefer custom local assets when Postgres rows haven't been re-seeded
      // with the updated schema yet, so old external default links never stick.
      final hasOldRemoteDefaults = rows.every(
        (p) => p.image.contains('images.unsplash.com'),
      );
      if (hasOldRemoteDefaults) {
        return CatalogSeed.bySection(section);
      }
      return rows;
    }).handleError(
      (Object _) {},
    );
  }

  @override
  Stream<List<Product>> watchExclusive() =>
      _watchWithSeedFallback(ProductSections.exclusive);

  @override
  Stream<List<Product>> watchBestSelling() =>
      _watchWithSeedFallback(ProductSections.bestSelling);

  @override
  Stream<List<Product>> watchGroceries() =>
      _watchWithSeedFallback(ProductSections.groceries);

  @override
  Stream<List<Product>> watchBeverages() =>
      _watchWithSeedFallback(ProductSections.beverages);
}

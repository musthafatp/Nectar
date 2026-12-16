import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_tables.dart';
import '../../domain/entities/product.dart';
import '../models/product_model.dart';

/// Reads product catalog sections from Supabase Postgres via Realtime stream.
class ProductRemoteDataSource {
  final SupabaseClient _supabase;

  const ProductRemoteDataSource(this._supabase);

  Stream<List<Product>> watchSection(String section) {
    return _supabase
        .from(SupabaseTables.products)
        .stream(primaryKey: ['id'])
        .eq('section', section)
        .map(
          (rows) => rows.map(ProductModel.fromSupabase).toList(),
        );
  }
}

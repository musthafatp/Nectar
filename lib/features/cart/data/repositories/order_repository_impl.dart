import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_datasource.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource _dataSource;

  const OrderRepositoryImpl(this._dataSource);

  @override
  Future<void> placeOrder(List<CartItem> items) =>
      _dataSource.placeOrder(items);
}

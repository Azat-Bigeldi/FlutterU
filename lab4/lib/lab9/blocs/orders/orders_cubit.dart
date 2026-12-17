import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/shop_database.dart';
import '../../models/order.dart';
import '../../models/product.dart';

/// Скидка лояльности по сумме прошлых покупок.
int loyaltyPercent(double spent) {
  if (spent >= 1000) return 7;
  if (spent >= 200) return 5;
  return 3;
}

double totalSpent(List<Order> orders) =>
    orders.fold(0.0, (sum, o) => sum + o.total);

/// Состояние — список заказов, новые сверху.
class OrdersCubit extends Cubit<List<Order>> {
  final ShopDatabase? database;

  OrdersCubit({this.database, List<Order> initialOrders = const []})
    : super(List.unmodifiable(initialOrders));

  Future<void> place(List<Product> items) async {
    if (items.isEmpty) return;
    final now = DateTime.now();
    final order = Order(
      id: now.millisecondsSinceEpoch,
      createdAt: now,
      items: List.unmodifiable(items),
      discountPercent: loyaltyPercent(totalSpent(state)),
    );
    emit(List.unmodifiable([order, ...state]));
    await database?.addOrder(order);
  }
}

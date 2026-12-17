import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/orders/orders_cubit.dart';
import '../l10n.dart';
import '../models/order.dart';
import '../theme.dart';

String formatDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year} ${two(d.hour)}:${two(d.minute)}';
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersCubit>().state;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Мои заказы', 'My orders'))),
      body: orders.isEmpty
          ? Center(child: Text(context.tr('Заказов пока нет', 'No orders yet')))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [for (final order in orders) _OrderCard(order)],
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;

  const _OrderCard(this.order);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        title: Text('${context.tr('Заказ', 'Order')} №${order.id % 100000}'),
        subtitle: Text(formatDate(order.createdAt)),
        trailing: Text(
          formatPrice(order.total),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        children: [
          for (final p in order.items)
            ListTile(
              dense: true,
              title: Text(
                p.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Text(formatPrice(p.price)),
            ),
          ListTile(
            dense: true,
            title: Text(
              '${context.tr('Скидка', 'Discount')} ${order.discountPercent}%',
            ),
            trailing: Text('−${formatPrice(order.discount)}'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/orders/orders_cubit.dart';
import '../l10n.dart';
import '../models/order.dart';
import '../theme.dart';
import 'orders_screen.dart';

class PackagesScreen extends StatefulWidget {
  const PackagesScreen({super.key});

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersCubit>().state;
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Посылки', 'Packages'))),
      body: RefreshIndicator(
        // Статусы считаются от текущего времени: достаточно перерисовать.
        onRefresh: () async => setState(() {}),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (orders.isEmpty)
              Text(
                context.tr('Посылок пока нет', 'No packages yet'),
                textAlign: TextAlign.center,
              ),
            for (final order in orders) _packageCard(context, order, now),
          ],
        ),
      ),
    );
  }

  Widget _packageCard(BuildContext context, Order order, DateTime now) {
    final status = order.statusAt(now);
    final (icon, label) = switch (status) {
      PackageStatus.accepted => (
        Icons.receipt_long,
        context.tr('Принят', 'Accepted'),
      ),
      PackageStatus.onTheWay => (
        Icons.local_shipping,
        context.tr('В пути', 'On the way'),
      ),
      PackageStatus.delivered => (
        Icons.check_circle,
        context.tr('Доставлен', 'Delivered'),
      ),
    };

    return Card(
      child: ListTile(
        leading: Icon(icon, color: FlipColors.blue),
        title: Text('${context.tr('Заказ', 'Order')} №${order.id % 100000}'),
        subtitle: Text('$label · ${formatDate(order.createdAt)}'),
      ),
    );
  }
}

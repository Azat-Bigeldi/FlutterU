import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/orders/orders_cubit.dart';
import '../l10n.dart';
import '../theme.dart';

class LoyaltyScreen extends StatelessWidget {
  const LoyaltyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final spent = totalSpent(context.watch<OrdersCubit>().state);
    final levels = [(0.0, 3), (200.0, 5), (1000.0, 7)];

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Скидка лояльности', 'Loyalty discount')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Text(
              '${loyaltyPercent(spent)}%',
              style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w800),
            ),
          ),
          Center(
            child: Text(
              '${context.tr('Куплено на', 'Spent')} ${formatPrice(spent)}',
            ),
          ),
          const SizedBox(height: 16),
          for (final (from, percent) in levels)
            ListTile(
              leading: Icon(
                spent >= from ? Icons.check_circle : Icons.lock_outline,
                color: FlipColors.blue,
              ),
              title: Text('$percent%'),
              subtitle: Text(
                '${context.tr('от', 'from')} ${formatPrice(from)}',
              ),
            ),
        ],
      ),
    );
  }
}

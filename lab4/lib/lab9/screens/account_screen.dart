import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_cubit.dart';
import '../blocs/auth/auth_state.dart';
import '../blocs/orders/orders_cubit.dart';
import '../blocs/settings/settings_cubit.dart';
import '../l10n.dart';
import '../theme.dart';
import 'login_screen.dart';
import 'root_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _logout(BuildContext context) {
    context.read<AuthCubit>().logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => LoginScreen(catalogBuilder: (_) => const RootScreen()),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final name = context.watch<SettingsCubit>().state.displayName;
    final orders = context.watch<OrdersCubit>().state;
    final saved = orders.fold(0.0, (sum, o) => sum + o.discount);

    Widget row(String title, String value) =>
        ListTile(title: Text(title), trailing: Text(value));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Личный кабинет', 'Personal account')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(name),
            subtitle: Text(auth is AuthSuccess ? auth.email : ''),
          ),
          const Divider(),
          row(context.tr('Заказов', 'Orders'), '${orders.length}'),
          row(
            context.tr('Потрачено', 'Spent'),
            formatPrice(totalSpent(orders)),
          ),
          row(context.tr('Сэкономлено', 'Saved'), formatPrice(saved)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: Text(context.tr('Выйти', 'Log out')),
          ),
        ],
      ),
    );
  }
}

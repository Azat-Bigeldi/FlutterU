import '../blocs/settings/settings_cubit.dart';
import '../blocs/orders/orders_cubit.dart';
import '../l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../blocs/cart/cart_state.dart';
import '../models/product.dart';
import '../theme.dart';
import '../widgets/product_image.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(builder: _buildCart);
  }

  Widget _buildCart(BuildContext context, CartState cart) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              context.tr('Корзина', 'Cart'),
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              '${cart.count} ${context.tr('товаров', 'items')}',
              style: const TextStyle(fontSize: 12, color: FlipColors.grey),
            ),
          ],
        ),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: FlipColors.red),
              onPressed: () => _askClearCart(context),
              child: Text(context.tr('Очистить всё', 'Clear all')),
            ),
        ],
      ),
      body: cart.isEmpty
          ? const _NoItemsView()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cart.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _CartRow(product: cart.items[i]),
            ),
      bottomNavigationBar: cart.isEmpty ? null : _CartTotalBar(cart: cart),
    );
  }

  Future<void> _askClearCart(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Очистить корзину?', 'Clear the cart?')),
        content: Text(
          context.tr(
            'Все товары будут удалены из корзины.',
            'All items will be removed.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('Отмена', 'Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FlipColors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Очистить', 'Clear')),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<CartBloc>().add(const ClearCartEvent());
    }
  }
}

class _CartRow extends StatelessWidget {
  final Product product;
  const _CartRow({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            height: 70,
            child: ProductImage(url: product.imageUrl),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  product.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: FlipColors.grey),
                ),
                const SizedBox(height: 6),
                Text(
                  formatPrice(product.price),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.tr('Удалить', 'Remove'),
            icon: const Icon(Icons.close, color: FlipColors.grey),
            onPressed: () =>
                context.read<CartBloc>().add(RemoveProductEvent(product.id)),
          ),
        ],
      ),
    );
  }
}

class _CartTotalBar extends StatelessWidget {
  final CartState cart;
  const _CartTotalBar({required this.cart});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  context.tr('Итого', 'Total'),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text(
                  formatPrice(
                    cart.totalPrice *
                        (100 -
                            loyaltyPercent(
                              totalSpent(context.watch<OrdersCubit>().state),
                            )) /
                        100,
                  ),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 52,
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: FlipColors.yellow,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                onPressed: () {
                  final notify = context
                      .read<SettingsCubit>()
                      .state
                      .notifications;
                  final message = context.tr('Заказ оформлен', 'Order placed');
                  final messenger = ScaffoldMessenger.of(context);
                  context.read<OrdersCubit>().place(cart.items);
                  context.read<CartBloc>().add(const ClearCartEvent());
                  if (notify) {
                    messenger.showSnackBar(SnackBar(content: Text(message)));
                  }
                },
                child: Text(
                  context.tr('Оформить заказ', 'Checkout'),
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoItemsView extends StatelessWidget {
  const _NoItemsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 96,
              color: FlipColors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('Корзина пуста', 'Your cart is empty'),
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr(
                'Добавьте товары из каталога',
                'Add items from the catalog',
              ),
              style: TextStyle(color: FlipColors.grey, fontSize: 15),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: FlipColors.yellow,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: Text(
                  context.tr('В каталог', 'To catalog'),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

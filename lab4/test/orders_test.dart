import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab4/lab9/blocs/orders/orders_cubit.dart';
import 'package:lab4/lab9/data/shop_database.dart';
import 'package:lab4/lab9/models/product.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const product = Product(
  id: 1,
  title: 'Товар',
  price: 300,
  description: '',
  category: 'test',
  imageUrl: '',
  rating: 0,
  reviewCount: 0,
);

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('заказ сохраняется, а скидка растёт с суммой покупок', () async {
    final folder = await Directory.systemTemp.createTemp('flip_orders');
    final path = '${folder.path}/flip.db';

    var database = await ShopDatabase.open(path: path);
    final cubit = OrdersCubit(database: database);
    await cubit.place(const [product]);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await cubit.place(const [product]);
    await database.close();

    database = await ShopDatabase.open(path: path);
    final orders = await database.readOrders();
    expect(orders.map((o) => o.discountPercent), [5, 3]);
    expect(orders.last.total, 291);
    await database.close();
    await folder.delete(recursive: true);
  });

  test('база первой версии обновляется без потери корзины', () async {
    final folder = await Directory.systemTemp.createTemp('flip_upgrade');
    final path = '${folder.path}/flip.db';
    final old = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        for (final table in ['cart', 'favorites']) {
          await db.execute(
            'CREATE TABLE $table (position INTEGER PRIMARY KEY, data TEXT NOT NULL)',
          );
        }
      },
    );
    await old.insert('cart', {'position': 0, 'data': '{"id": 1, "price": 5}'});
    await old.close();

    final database = await ShopDatabase.open(path: path);
    expect(await database.readCart(), hasLength(1));
    expect(await database.readOrders(), isEmpty);
    await database.close();
    await folder.delete(recursive: true);
  });
}

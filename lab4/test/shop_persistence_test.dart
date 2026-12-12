import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab4/lab9/blocs/cart/cart_bloc.dart';
import 'package:lab4/lab9/blocs/cart/cart_event.dart';
import 'package:lab4/lab9/data/favorites_store.dart';
import 'package:lab4/lab9/data/shop_database.dart';
import 'package:lab4/lab9/models/product.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const product = Product(
  id: 7,
  title: 'Тестовый товар',
  price: 10.5,
  description: 'Описание',
  category: 'test',
  imageUrl: 'https://example.com/a.png',
  rating: 4.5,
  reviewCount: 3,
);

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('корзина и избранное переживают перезапуск', () async {
    final folder = await Directory.systemTemp.createTemp('flip_test');
    final path = '${folder.path}/flip.db';

    var database = await ShopDatabase.open(path: path);
    final cart = CartBloc(database: database)
      ..add(const AddProductEvent(product));
    await cart.stream.first;
    FavoritesStore(database: database).toggle(product);
    await cart.close();
    await database.close();

    database = await ShopDatabase.open(path: path);
    expect(await database.readCart(), [product]);
    expect(await database.readFavorites(), [product]);

    await database.saveCart([]);
    expect(await database.readCart(), isEmpty);
    await database.close();
    await folder.delete(recursive: true);
  });
}

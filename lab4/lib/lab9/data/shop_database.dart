import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/order.dart';
import '../models/product.dart';

/// SQLite-база на устройстве: корзина и избранное.
class ShopDatabase {
  static const String cartTable = 'cart';
  static const String favoritesTable = 'favorites';
  static const String ordersTable = 'orders';
  static const String _createOrders =
      'CREATE TABLE $ordersTable (id INTEGER PRIMARY KEY, data TEXT NOT NULL)';

  final Database _db;

  /// Очередь записей: они идут по порядку, а [close] ждёт последнюю.
  Future<void> _pending = Future.value();

  ShopDatabase._(this._db);

  static Future<ShopDatabase> open({String? path}) async {
    final db = await openDatabase(
      path ?? p.join(await getDatabasesPath(), 'flip.db'),
      version: 2,
      onUpgrade: (db, from, to) async {
        if (from < 2) await db.execute(_createOrders);
      },
      onCreate: (db, version) async {
        await db.execute(_createOrders);
        for (final table in [cartTable, favoritesTable]) {
          await db.execute(
            'CREATE TABLE $table ('
            'position INTEGER PRIMARY KEY, '
            'data TEXT NOT NULL)',
          );
        }
      },
    );
    return ShopDatabase._(db);
  }

  Future<List<Product>> readCart() => _read(cartTable);

  Future<List<Product>> readFavorites() => _read(favoritesTable);

  Future<void> saveCart(List<Product> items) => _save(cartTable, items);

  Future<void> saveFavorites(List<Product> items) =>
      _save(favoritesTable, items);

  Future<List<Order>> readOrders() async {
    final rows = await _db.query(ordersTable, orderBy: 'id DESC');
    return rows
        .map(
          (row) => Order.fromJson(
            jsonDecode(row['data'] as String) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<void> addOrder(Order order) => _pending = _pending.then(
    (_) => _db.insert(ordersTable, {
      'id': order.id,
      'data': jsonEncode(order.toJson()),
    }),
  );

  Future<void> close() async {
    await _pending;
    await _db.close();
  }

  Future<List<Product>> _read(String table) async {
    final rows = await _db.query(table, orderBy: 'position');
    return rows
        .map(
          (row) => Product.fromJson(
            jsonDecode(row['data'] as String) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  /// Переписывает таблицу целиком: списки маленькие, порядок сохраняется.
  Future<void> _save(String table, List<Product> items) {
    // Копия, чтобы список не изменился, пока транзакция ждёт очереди.
    final snapshot = List<Product>.of(items);
    return _pending = _pending.then(
      (_) => _db.transaction((txn) async {
        await txn.delete(table);
        for (var i = 0; i < snapshot.length; i++) {
          await txn.insert(table, {
            'position': i,
            'data': jsonEncode(snapshot[i].toJson()),
          });
        }
      }),
    );
  }
}

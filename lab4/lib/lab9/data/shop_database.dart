import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';

/// SQLite-база на устройстве: корзина и избранное.
class ShopDatabase {
  static const String cartTable = 'cart';
  static const String favoritesTable = 'favorites';

  final Database _db;

  /// Очередь записей: они идут по порядку, а [close] ждёт последнюю.
  Future<void> _pending = Future.value();

  ShopDatabase._(this._db);

  static Future<ShopDatabase> open({String? path}) async {
    final db = await openDatabase(
      path ?? p.join(await getDatabasesPath(), 'flip.db'),
      version: 1,
      onCreate: (db, version) async {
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

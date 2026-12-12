import 'package:flutter/foundation.dart';

import '../models/product.dart';
import 'shop_database.dart';

class FavoritesStore extends ChangeNotifier {
  final ShopDatabase? database;
  final List<Product> _items;

  FavoritesStore({this.database, List<Product> initialItems = const []})
    : _items = List.of(initialItems);

  List<Product> get items => List.unmodifiable(_items);

  bool contains(Product p) => _items.any((e) => e.id == p.id);

  void toggle(Product p) {
    if (contains(p)) {
      _items.removeWhere((e) => e.id == p.id);
    } else {
      _items.add(p);
    }
    database?.saveFavorites(_items);
    notifyListeners();
  }
}

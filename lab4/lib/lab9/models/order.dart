import 'package:equatable/equatable.dart';

import 'product.dart';

enum PackageStatus { accepted, onTheWay, delivered }

class Order extends Equatable {
  final int id;
  final DateTime createdAt;
  final List<Product> items;
  final int discountPercent;

  const Order({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.discountPercent,
  });

  double get subtotal => items.fold(0.0, (sum, p) => sum + p.price);
  double get discount => subtotal * discountPercent / 100;
  double get total => subtotal - discount;

  /// Учебная имитация доставки: статус зависит от возраста заказа.
  PackageStatus statusAt(DateTime now) {
    final age = now.difference(createdAt);
    if (age < const Duration(minutes: 1)) return PackageStatus.accepted;
    if (age < const Duration(minutes: 3)) return PackageStatus.onTheWay;
    return PackageStatus.delivered;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'items': items.map((p) => p.toJson()).toList(),
    'discountPercent': discountPercent,
  };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: (json['id'] as num).toInt(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    items: (json['items'] as List<dynamic>)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList(),
    discountPercent: (json['discountPercent'] as num).toInt(),
  );

  @override
  List<Object?> get props => [id, createdAt, items, discountPercent];
}

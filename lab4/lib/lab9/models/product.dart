import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String imageUrl;
  final double rating;
  final int reviewCount;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    price,
    description,
    category,
    imageUrl,
    rating,
    reviewCount,
  ];

  /// Тот же формат, что у API, поэтому читается через [Product.fromJson].
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'price': price,
    'description': description,
    'category': category,
    'image': imageUrl,
    'rating': {'rate': rating, 'count': reviewCount},
  };

  factory Product.fromJson(Map<String, dynamic> json) {
    final rating = json['rating'] as Map<String, dynamic>? ?? {};

    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'No title',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'other',
      imageUrl: json['image'] as String? ?? '',
      rating: (rating['rate'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (rating['count'] as num?)?.toInt() ?? 0,
    );
  }
}

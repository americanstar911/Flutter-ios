/// Товар из REST API dummyjson.com.
class Product {
  final int id;
  final String title;
  final String brand;
  final String category;
  final double price;
  final double rating;
  final String description;
  final String thumbnail;
  final List<String> images;
  final List<String> tags;

  const Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.price,
    required this.rating,
    required this.description,
    required this.thumbnail,
    required this.images,
    required this.tags,
  });

  /// Безопасный разбор JSON: числа приходят то как int, то как double,
  /// поэтому сначала `as num`, потом toDouble(). Для необязательных полей
  /// есть значения по умолчанию.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? 'No title',
      brand: json['brand'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      rating: (json['rating'] as num? ?? 0).toDouble(),
      description: json['description'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      images: List<String>.from(json['images'] as List<dynamic>? ?? const []),
      tags: List<String>.from(json['tags'] as List<dynamic>? ?? const []),
    );
  }

  /// Нужен, чтобы сохранять корзину и избранное на диск.
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'brand': brand,
    'category': category,
    'price': price,
    'rating': rating,
    'description': description,
    'thumbnail': thumbnail,
    'images': images,
    'tags': tags,
  };

  String get categoryLabel => category == 'womens-shoes' ? 'WOMEN' : 'MEN';

  /// Для карусели: все фото, а если их нет — хотя бы превью.
  List<String> get gallery => images.isEmpty ? [thumbnail] : images;
}

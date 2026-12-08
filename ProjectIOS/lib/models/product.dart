/// Товар каталога Maison Margiela. Приходит из REST API (api/products.json).
class Product {
  final String id;
  final String name;
  final String category;
  final String image;
  final double price;
  final double rating;
  final String description;
  final List<String> tags;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.image,
    required this.price,
    required this.rating,
    required this.description,
    required this.tags,
  });

  /// Безопасный разбор JSON: число может прийти как int (1050) или double
  /// (1050.5), поэтому сначала `as num`, потом toDouble(). Для необязательных
  /// полей есть значения по умолчанию.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'No name',
      category: json['category'] as String? ?? '',
      image: json['image'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      rating: (json['rating'] as num? ?? 0).toDouble(),
      description: json['description'] as String? ?? '',
      tags: List<String>.from(json['tags'] as List<dynamic>? ?? const []),
    );
  }

  /// Нужен, чтобы сохранять корзину и избранное на диск.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'image': image,
    'price': price,
    'rating': rating,
    'description': description,
    'tags': tags,
  };

  /// Фото лежат в приложении, из API приходит только имя файла.
  String get imagePath => 'assets/images/$image';
}

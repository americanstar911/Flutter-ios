/// Catalog product loaded from the REST API.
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

  /// Numbers may come as int or double, so cast to num first.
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

  /// Photos are bundled; the API sends only the file name.
  String get imagePath => 'assets/images/$image';
}

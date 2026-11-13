class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String imageUrl;
  final double rating;
  final int reviewCount;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final ratingMap = (json['rating'] as Map<String, dynamic>?) ?? {};

    return Product(
      id: ((json['id'] as num?) ?? 0).toInt(),
      title: (json['title'] as String?) ?? 'No title',
      price: ((json['price'] as num?) ?? 0).toDouble(),
      description: (json['description'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'unknown',
      imageUrl: (json['image'] as String?) ?? '',
      rating: ((ratingMap['rate'] as num?) ?? 0).toDouble(),
      reviewCount: ((ratingMap['count'] as num?) ?? 0).toInt(),
    );
  }
}

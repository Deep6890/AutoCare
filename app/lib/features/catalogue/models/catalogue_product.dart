/// Spare part / vehicle product retrieved from the DummyJSON REST API.
class CatalogueProduct {
  const CatalogueProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.rating,
    this.imageUrl,
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final double rating;
  final String? imageUrl;

  /// Parses a product JSON object safely.
  factory CatalogueProduct.fromJson(Map<String, dynamic> json) {
    final String? thumbnail = json['thumbnail'] as String?;
    final List<dynamic>? images = json['images'] as List<dynamic>?;
    String? resolvedImage;
    if (thumbnail != null && thumbnail.trim().isNotEmpty) {
      resolvedImage = thumbnail.trim();
    } else if (images != null && images.isNotEmpty) {
      final Object? first = images.first;
      if (first is String && first.trim().isNotEmpty) {
        resolvedImage = first.trim();
      }
    }

    return CatalogueProduct(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?)?.trim() ?? 'Unnamed Product',
      description:
          (json['description'] as String?)?.trim() ?? 'No description available.',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      imageUrl: resolvedImage,
    );
  }
}

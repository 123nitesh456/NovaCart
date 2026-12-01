import '../utils/formatters.dart';

/// A customer review attached to a product.
class Review {
  const Review({
    required this.reviewerName,
    required this.comment,
    required this.rating,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        reviewerName: json['reviewerName'] as String? ?? 'Anonymous',
        comment: json['comment'] as String? ?? '',
        rating: (json['rating'] as num?)?.toInt() ?? 0,
      );

  final String reviewerName;
  final String comment;
  final int rating;

  Map<String, dynamic> toJson() => {
        'reviewerName': reviewerName,
        'comment': comment,
        'rating': rating,
      };
}

/// A product returned by the DummyJSON `/products` endpoint.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    this.description = '',
    this.category = '',
    this.brand = '',
    this.rating = 0,
    this.stock = 0,
    this.availabilityStatus = '',
    this.thumbnail = '',
    this.images = const [],
    this.shippingInformation = '',
    this.warrantyInformation = '',
    this.returnPolicy = '',
    this.reviews = const [],
  });

  /// `id`, `title` and `price` are required. Other fields fall back to safe
  /// defaults because some products omit them (for example `brand`).
  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: (json['id'] as num).toInt(),
        title: json['title'] as String,
        price: (json['price'] as num).toDouble(),
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? '',
        brand: json['brand'] as String? ?? '',
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        stock: (json['stock'] as num?)?.toInt() ?? 0,
        availabilityStatus: json['availabilityStatus'] as String? ?? '',
        thumbnail: json['thumbnail'] as String? ?? '',
        images: (json['images'] as List<dynamic>?)
                ?.whereType<String>()
                .toList() ??
            const [],
        shippingInformation: json['shippingInformation'] as String? ?? '',
        warrantyInformation: json['warrantyInformation'] as String? ?? '',
        returnPolicy: json['returnPolicy'] as String? ?? '',
        reviews: (json['reviews'] as List<dynamic>?)
                ?.whereType<Map<String, dynamic>>()
                .map(Review.fromJson)
                .toList() ??
            const [],
      );

  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String brand;
  final double rating;
  final int stock;
  final String availabilityStatus;
  final String thumbnail;
  final List<String> images;
  final String shippingInformation;
  final String warrantyInformation;
  final String returnPolicy;
  final List<Review> reviews;

  int get priceCents => priceToCents(price);

  bool get inStock => stock > 0;

  String get categoryLabel => titleCaseSlug(category);

  String get availabilityLabel {
    if (!inStock) return 'Out of Stock';
    return availabilityStatus.isEmpty ? 'In Stock' : availabilityStatus;
  }

  /// Images for the details gallery, falling back to the thumbnail.
  List<String> get gallery => images.isEmpty ? [thumbnail] : images;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'price': price,
        'description': description,
        'category': category,
        'brand': brand,
        'rating': rating,
        'stock': stock,
        'availabilityStatus': availabilityStatus,
        'thumbnail': thumbnail,
        'images': images,
        'shippingInformation': shippingInformation,
        'warrantyInformation': warrantyInformation,
        'returnPolicy': returnPolicy,
        'reviews': reviews.map((review) => review.toJson()).toList(),
      };
}

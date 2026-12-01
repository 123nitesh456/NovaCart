import '../utils/formatters.dart';

class ProductCategory {
  const ProductCategory({required this.slug, required this.name});

  factory ProductCategory.fromSlug(String slug) =>
      ProductCategory(slug: slug, name: titleCaseSlug(slug));

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    final slug = json['slug'] as String;
    return ProductCategory(
      slug: slug,
      name: json['name'] as String? ?? titleCaseSlug(slug),
    );
  }

  final String slug;
  final String name;
}

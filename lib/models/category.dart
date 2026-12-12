/// One meal category, for example "Seafood" or "Dessert".
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.description,
  });

  final String id; // idCategory
  final String name; // strCategory
  final String thumbnail; // strCategoryThumb (image URL)
  final String description; // strCategoryDescription

  /// Builds a Category from one JSON object sent by the API.
  /// "as String? ?? ''" means: read it as text, and if it is missing use ''.
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['idCategory'] as String? ?? '',
      name: json['strCategory'] as String? ?? '',
      thumbnail: json['strCategoryThumb'] as String? ?? '',
      description: json['strCategoryDescription'] as String? ?? '',
    );
  }
}

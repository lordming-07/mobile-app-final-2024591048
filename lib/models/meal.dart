/// One meal. The meal list (filter.php) only has id, name and thumbnail.
/// The detail screen (lookup.php) also has category, area, ingredients
/// and instructions. Fields that are not in the response stay empty.
class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.ingredients = const [],
  });

  final String id; // idMeal
  final String name; // strMeal
  final String thumbnail; // strMealThumb (image URL)
  final String category; // strCategory
  final String area; // strArea (country)
  final String instructions; // strInstructions
  final List<String> ingredients; // for example "3/4 cup soy sauce"

  /// Builds a Meal from one JSON object sent by the API.
  factory Meal.fromJson(Map<String, dynamic> json) {
    // The API sends 20 separate ingredient fields, so we loop from 1 to 20
    // and keep only the ones that are not null and not empty.
    final ingredients = <String>[];
    for (int i = 1; i <= 20; i++) {
      final name = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (name != null && name.toString().trim().isNotEmpty) {
        ingredients.add('${measure ?? ''} $name'.trim());
      }
    }

    return Meal(
      id: json['idMeal'] as String? ?? '',
      name: json['strMeal'] as String? ?? '',
      thumbnail: json['strMealThumb'] as String? ?? '',
      category: json['strCategory'] as String? ?? '',
      area: json['strArea'] as String? ?? '',
      instructions: json['strInstructions'] as String? ?? '',
      ingredients: ingredients,
    );
  }

  /// Used when saving a favorite. It uses the same key names as the API,
  /// so Meal.fromJson can read the saved data back without extra code.
  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumbnail,
    };
  }
}

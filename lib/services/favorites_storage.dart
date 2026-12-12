import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Saves favorite meals on the device with shared_preferences,
/// so they are still there after the app is closed and opened again.
class FavoritesStorage {
  static const String _key = 'favorite_meals';

  /// Reads all saved favorites. Each one is saved as a JSON text.
  Future<List<Meal>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> saved = prefs.getStringList(_key) ?? [];

    final meals = <Meal>[];
    for (final String item in saved) {
      try {
        meals.add(Meal.fromJson(jsonDecode(item) as Map<String, dynamic>));
      } catch (_) {
        // Skip an entry that cannot be read instead of crashing.
      }
    }
    return meals;
  }

  Future<bool> isFavorite(String id) async {
    final meals = await loadFavorites();
    return meals.any((meal) => meal.id == id);
  }

  Future<void> addFavorite(Meal meal) async {
    final meals = await loadFavorites();
    if (meals.any((m) => m.id == meal.id)) return; // already saved
    meals.add(meal);
    await _save(meals);
  }

  Future<void> removeFavorite(String id) async {
    final meals = await loadFavorites();
    meals.removeWhere((meal) => meal.id == id);
    await _save(meals);
  }

  Future<void> _save(List<Meal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> encoded =
        meals.map((meal) => jsonEncode(meal.toJson())).toList();
    await prefs.setStringList(_key, encoded);
  }
}

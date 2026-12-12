import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

/// An error with a message that is safe to show to the user.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// All calls to TheMealDB live here, never inside widget code.
class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// All categories (Home screen).
  Future<List<Category>> fetchCategories() async {
    final data = await _getJson('categories.php');
    final List<dynamic> list = data['categories'] as List<dynamic>? ?? [];
    return list
        .map((json) => Category.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Meals in one category (Meal list screen). Only id, name and thumbnail.
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data =
        await _getJson('filter.php?c=${Uri.encodeQueryComponent(category)}');
    return _mealsFrom(data);
  }

  /// Full details of one meal (Meal detail screen).
  Future<Meal> fetchMealById(String id) async {
    final data = await _getJson('lookup.php?i=${Uri.encodeQueryComponent(id)}');
    final meals = _mealsFrom(data);
    if (meals.isEmpty) {
      throw const ApiException('This recipe could not be found.');
    }
    return meals.first;
  }

  /// Meals whose name matches the text (Search screen). Empty list if none.
  Future<List<Meal>> searchMeals(String query) async {
    final data =
        await _getJson('search.php?s=${Uri.encodeQueryComponent(query)}');
    return _mealsFrom(data);
  }

  /// Reads the "meals" list. When nothing is found the API sends
  /// {"meals": null}, so anything that is not a list becomes an empty list.
  List<Meal> _mealsFrom(Map<String, dynamic> data) {
    final value = data['meals'];
    if (value is! List) return [];
    return value
        .map((json) => Meal.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Sends one GET request and returns the decoded JSON.
  /// Every failure becomes an ApiException with a friendly message.
  Future<Map<String, dynamic>> _getJson(String path) async {
    final http.Response response;
    try {
      response = await http
          .get(Uri.parse('$baseUrl/$path'))
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ApiException('The server is too slow. Please try again.');
    } catch (_) {
      throw const ApiException(
        'No internet connection. Check your network and try again.',
      );
    }

    if (response.statusCode != 200) {
      throw ApiException('Server error (${response.statusCode}). Try again.');
    }

    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const ApiException('The server sent data the app cannot read.');
    }
  }
}

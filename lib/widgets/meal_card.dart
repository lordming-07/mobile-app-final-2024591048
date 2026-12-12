import 'package:flutter/material.dart';

import '../models/meal.dart';

/// One row with a thumbnail and the meal name.
/// Used by the meal list, the search results and the favorites list.
class MealCard extends StatelessWidget {
  const MealCard({super.key, required this.meal, required this.onTap});

  final Meal meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      child: ListTile(
        onTap: onTap,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8.0),
          child: Image.network(
            meal.thumbnail,
            width: 56.0,
            height: 56.0,
            fit: BoxFit.cover,
            // If the image cannot load, show an icon instead of an error.
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.restaurant, size: 40.0),
          ),
        ),
        title: Text(meal.name),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

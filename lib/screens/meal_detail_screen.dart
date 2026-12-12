import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';

/// Full recipe: image, name, category, area, ingredients and instructions,
/// plus a heart icon to add or remove the meal from favorites.
class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({super.key, required this.meal});

  /// The meal that was tapped. It may only have id, name and thumbnail,
  /// so this screen downloads the full details with lookup.php.
  final Meal meal;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _api = MealApi();
  final FavoritesStorage _storage = FavoritesStorage();

  Meal? _fullMeal; // null until the details are downloaded
  bool _isLoading = true;
  String? _errorMessage;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadMeal();
    _loadFavoriteStatus();
  }

  Future<void> _loadMeal() async {
    try {
      final meal = await _api.fetchMealById(widget.meal.id);
      if (!mounted) return;
      setState(() {
        _fullMeal = meal;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
        _isLoading = false;
      });
    }
  }

  /// Checks if this meal is already saved, so the heart starts correctly.
  Future<void> _loadFavoriteStatus() async {
    try {
      final bool favorite = await _storage.isFavorite(widget.meal.id);
      if (!mounted) return;
      setState(() => _isFavorite = favorite);
    } catch (e) {
      debugPrint('Could not read favorites: $e');
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    _loadMeal();
  }

  Future<void> _toggleFavorite() async {
    try {
      if (_isFavorite) {
        await _storage.removeFavorite(widget.meal.id);
      } else {
        await _storage.addFavorite(widget.meal);
      }
      if (!mounted) return;
      setState(() => _isFavorite = !_isFavorite);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite ? 'Added to favorites' : 'Removed from favorites',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update favorites.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meal.name),
        actions: [
          IconButton(
            tooltip:
                _isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red.shade700 : null,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final Meal? meal = _fullMeal;
    if (_errorMessage != null || meal == null) {
      return ErrorView(
        message: _errorMessage ?? 'This recipe is not available.',
        onRetry: _retry,
      );
    }

    final TextTheme textTheme = Theme.of(context).textTheme;

    return ListView(
      children: [
        Image.network(
          meal.thumbnail,
          height: 260.0,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            height: 260.0,
            color: Colors.black12,
            child: const Icon(Icons.restaurant, size: 64.0),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meal.name, style: textTheme.headlineSmall),
              const SizedBox(height: 8.0),
              Wrap(
                spacing: 8.0,
                children: [
                  if (meal.category.isNotEmpty)
                    Chip(
                      avatar: const Icon(Icons.category, size: 18.0),
                      label: Text(meal.category),
                    ),
                  if (meal.area.isNotEmpty)
                    Chip(
                      avatar: const Icon(Icons.public, size: 18.0),
                      label: Text(meal.area),
                    ),
                ],
              ),
              const SizedBox(height: 16.0),
              Text('Ingredients', style: textTheme.titleLarge),
              const SizedBox(height: 8.0),
              for (final String item in meal.ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Text('• $item', style: textTheme.bodyLarge),
                ),
              const SizedBox(height: 16.0),
              Text('Instructions', style: textTheme.titleLarge),
              const SizedBox(height: 8.0),
              Text(meal.instructions, style: textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

/// Tab 2: type a meal name and see the matching meals.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealApi _api = MealApi();
  final TextEditingController _controller = TextEditingController();

  List<Meal> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false; // false until the first search
  String? _errorMessage;
  String _lastQuery = '';

  @override
  void dispose() {
    _controller.dispose(); // controllers must be disposed to free memory
    super.dispose();
  }

  Future<void> _search(String text) async {
    final String query = text.trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus(); // close the keyboard
    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _errorMessage = null;
      _lastQuery = query;
    });

    try {
      final results = await _api.searchMeals(query);
      // Ignore this answer if the user left or already searched for
      // something else while we were waiting.
      if (!mounted || query != _lastQuery) return;
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || query != _lastQuery) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || query != _lastQuery) return;
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
        _isLoading = false;
      });
    }
  }

  void _openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MealDetailScreen(meal: meal)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Search meals, e.g. chicken',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () => _search(_controller.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                ),
              ),
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (!_hasSearched) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text(
            'Type a meal name and press search.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return ErrorView(
        message: _errorMessage!,
        onRetry: () => _search(_lastQuery),
      );
    }
    if (_results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            'No meals found for "$_lastQuery".\nTry a different name.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final Meal meal = _results[index];
        return MealCard(meal: meal, onTap: () => _openMeal(meal));
      },
    );
  }
}

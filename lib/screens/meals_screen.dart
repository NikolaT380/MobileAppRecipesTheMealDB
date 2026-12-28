import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../models/meal_category.dart';
import '../services/meal_db_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/recipe_search_field.dart';
import '../widgets/status_view.dart';
import 'recipe_screen.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({
    required this.service,
    required this.category,
    super.key,
  });

  final MealDbService service;
  final MealCategory category;

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _debounce = _SearchDebounce();
  List<Meal> _categoryMeals = const [];
  List<Meal>? _searchResults;
  String _query = '';
  String? _loadError;
  String? _searchError;
  bool _loading = true;
  bool _searching = false;
  int _searchRequest = 0;

  @override
  void initState() {
    super.initState();
    _loadCategoryMeals();
  }

  @override
  void dispose() {
    _debounce.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadCategoryMeals() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final meals = await widget.service.getMealsByCategory(
        widget.category.name,
      );
      if (!mounted) return;
      setState(() {
        _categoryMeals = meals;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce.cancel();
    final request = ++_searchRequest;
    final query = value.trim();
    setState(() {
      _query = query;
      _searchError = null;
      if (query.isEmpty) {
        _searchResults = null;
        _searching = false;
      } else {
        _searching = true;
      }
    });

    if (query.isEmpty) return;
    _debounce.start(
      const Duration(milliseconds: 350),
      () => _search(query, request),
    );
  }

  Future<void> _search(String query, int request) async {
    try {
      final meals = await widget.service.searchMeals(query);
      if (!mounted || request != _searchRequest) return;
      final categoryMeals = meals
          .where(
            (meal) =>
                meal.category.toLowerCase() ==
                widget.category.name.toLowerCase(),
          )
          .toList();
      setState(() {
        _searchResults = categoryMeals;
        _searching = false;
      });
    } catch (error) {
      if (!mounted || request != _searchRequest) return;
      setState(() {
        _searchError = error.toString();
        _searching = false;
      });
    }
  }

  Future<void> _retrySearch() async {
    final request = ++_searchRequest;
    setState(() {
      _searching = true;
      _searchError = null;
    });
    await _search(_query, request);
  }

  @override
  Widget build(BuildContext context) {
    final meals = _searchResults ?? _categoryMeals;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        actions: [RandomRecipeButton(service: widget.service)],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              RecipeSearchField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                hintText: 'Пребарај јадење',
                onChanged: _onSearchChanged,
              ),
              const SizedBox(height: 12),
              Expanded(child: _buildContent(meals)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(List<Meal> meals) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) {
      return StatusView(
        message: 'Јадењата не можеа да се вчитаат.\n$_loadError',
        icon: Icons.wifi_off_rounded,
        onRetry: _loadCategoryMeals,
      );
    }
    if (_searchError != null) {
      return StatusView(
        message: 'Пребарувањето не успеа.\n$_searchError',
        icon: Icons.wifi_off_rounded,
        onRetry: _retrySearch,
      );
    }
    if (_searching) return const Center(child: CircularProgressIndicator());
    if (meals.isEmpty) {
      return StatusView(
        message: _query.isEmpty
            ? 'Нема јадења во оваа категорија.'
            : 'Не се пронајдени јадења во оваа категорија.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1000
            ? 5
            : constraints.maxWidth >= 700
            ? 4
            : constraints.maxWidth >= 450
            ? 3
            : 2;
        return GridView.builder(
          itemCount: meals.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 205,
          ),
          itemBuilder: (context, index) {
            final meal = meals[index];
            return MealCard(
              meal: meal,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => RecipeScreen(
                      service: widget.service,
                      mealId: meal.id,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _SearchDebounce {
  Timer? _timer;

  void start(Duration duration, VoidCallback callback) {
    _timer = Timer(duration, callback);
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}

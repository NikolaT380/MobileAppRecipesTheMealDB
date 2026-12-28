import 'package:material_ui/material_ui.dart';

import '../models/meal_category.dart';
import '../services/meal_db_service.dart';
import '../widgets/category_card.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/recipe_search_field.dart';
import '../widgets/status_view.dart';
import 'meals_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({required this.service, super.key});

  final MealDbService service;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final _searchController = TextEditingController();
  late Future<List<MealCategory>> _categoriesFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _categoriesFuture = widget.service.getCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() {
      _categoriesFuture = widget.service.getCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Рецепти',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [RandomRecipeButton(service: widget.service)],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Што ќе готвиме денес?',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Избери категорија и пронајди го следниот омилен рецепт.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              RecipeSearchField(
                controller: _searchController,
                hintText: 'Пребарај категории',
                onChanged: (value) => setState(() => _query = value.trim()),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: FutureBuilder<List<MealCategory>>(
                  future: _categoriesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return StatusView(
                        message: 'Категориите не можеа да се вчитаат.\n'
                            '${snapshot.error}',
                        icon: Icons.wifi_off_rounded,
                        onRetry: _retry,
                      );
                    }

                    final categories = (snapshot.data ?? const <MealCategory>[])
                        .where(
                          (category) => category.name.toLowerCase().contains(
                            _query.toLowerCase(),
                          ),
                        )
                        .toList();
                    if (categories.isEmpty) {
                      return const StatusView(
                        message: 'Не се пронајдени категории.',
                      );
                    }

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 1000
                            ? 4
                            : constraints.maxWidth >= 650
                            ? 3
                            : 2;
                        return GridView.builder(
                          itemCount: categories.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: 270,
                              ),
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            return CategoryCard(
                              category: category,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => MealsScreen(
                                      service: widget.service,
                                      category: category,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

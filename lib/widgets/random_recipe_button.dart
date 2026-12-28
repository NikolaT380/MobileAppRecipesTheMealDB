import 'package:material_ui/material_ui.dart';

import '../screens/recipe_screen.dart';
import '../services/meal_db_service.dart';

class RandomRecipeButton extends StatefulWidget {
  const RandomRecipeButton({required this.service, super.key});

  final MealDbService service;

  @override
  State<RandomRecipeButton> createState() => _RandomRecipeButtonState();
}

class _RandomRecipeButtonState extends State<RandomRecipeButton> {
  bool _loading = false;

  Future<void> _openRandomRecipe() async {
    setState(() => _loading = true);
    try {
      final meal = await widget.service.getRandomMeal();
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => RecipeScreen(
            service: widget.service,
            mealId: meal.id,
            initialMeal: meal,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не може да се вчита случаен рецепт: $error')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Случаен рецепт',
      onPressed: _loading ? null : _openRandomRecipe,
      icon: _loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.casino_outlined),
    );
  }
}

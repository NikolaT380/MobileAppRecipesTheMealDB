import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/meal_db_service.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/recipe_image.dart';
import '../widgets/status_view.dart';

class RecipeScreen extends StatefulWidget {
  const RecipeScreen({
    required this.service,
    required this.mealId,
    this.initialMeal,
    super.key,
  });

  final MealDbService service;
  final String mealId;
  final Meal? initialMeal;

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  Meal? _meal;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _meal = widget.initialMeal;
    if (_meal == null) _loadMeal();
  }

  Future<void> _loadMeal() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final meal = await widget.service.getMealById(widget.mealId);
      if (!mounted) return;
      setState(() {
        _meal = meal;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openYoutube() async {
    final url = Uri.tryParse(_meal?.youtubeUrl ?? '');
    try {
      if (url != null && await launchUrl(url)) return;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('YouTube линкот не може да се отвори.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Грешка при отворање на YouTube линкот: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_meal?.name ?? 'Детали за рецептот'),
        actions: [RandomRecipeButton(service: widget.service)],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return StatusView(
        message: 'Рецептот не може да се вчита.\n$_error',
        icon: Icons.wifi_off_rounded,
        onRetry: _loadMeal,
      );
    }
    final meal = _meal;
    if (meal == null) {
      return const StatusView(message: 'Рецептот не е достапен.');
    }

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: RecipeImage(imageUrl: meal.imageUrl),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  meal.name,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (meal.category.isNotEmpty || meal.area.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    [meal.category, meal.area]
                        .where((value) => value.isNotEmpty)
                        .join(' · '),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  'Состојки',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (meal.ingredients.isEmpty)
                  const Text('Нема наведени состојки.')
                else
                  ...meal.ingredients.map(
                    (ingredient) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 20,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              ingredient.measure.isEmpty
                                  ? ingredient.name
                                  : '${ingredient.name} — ${ingredient.measure}',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                Text(
                  'Начин на подготовка',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  meal.instructions.isEmpty
                      ? 'Нема наведени инструкции.'
                      : meal.instructions,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.6),
                ),
                if (meal.youtubeUrl.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: _openYoutube,
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text('Погледни го видеото на YouTube'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

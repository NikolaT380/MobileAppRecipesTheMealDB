class MealIngredient {
  const MealIngredient({required this.name, required this.measure});

  final String name;
  final String measure;
}

class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.youtubeUrl = '',
    this.ingredients = const [],
  });

  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String area;
  final String instructions;
  final String youtubeUrl;
  final List<MealIngredient> ingredients;

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <MealIngredient>[];
    for (var index = 1; index <= 20; index++) {
      final name = (json['strIngredient$index'] as String? ?? '').trim();
      if (name.isEmpty) continue;

      final measure = (json['strMeasure$index'] as String? ?? '').trim();
      ingredients.add(MealIngredient(name: name, measure: measure));
    }

    return Meal(
      id: json['idMeal'] as String? ?? '',
      name: json['strMeal'] as String? ?? '',
      imageUrl: json['strMealThumb'] as String? ?? '',
      category: json['strCategory'] as String? ?? '',
      area: json['strArea'] as String? ?? '',
      instructions: json['strInstructions'] as String? ?? '',
      youtubeUrl: json['strYoutube'] as String? ?? '',
      ingredients: ingredients,
    );
  }
}

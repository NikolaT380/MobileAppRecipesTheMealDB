import 'package:material_ui/material_ui.dart';

import 'screens/category_screen.dart';
import 'services/meal_db_service.dart';

void main() {
  runApp(const RecipeApp());
}

class RecipeApp extends StatefulWidget {
  const RecipeApp({super.key});

  @override
  State<RecipeApp> createState() => _RecipeAppState();
}

class _RecipeAppState extends State<RecipeApp> {
  late final MealDbService _service = MealDbService();

  @override
  void dispose() {
    _service.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF2F6848);

    return MaterialApp(
      title: 'Рецепти',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          primary: green,
          surface: const Color(0xFFF8F7F2),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F7F2),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F7F2),
          foregroundColor: Color(0xFF203329),
          elevation: 0,
          centerTitle: false,
        ),
        useMaterial3: true,
      ),
      home: CategoryScreen(service: _service),
    );
  }
}

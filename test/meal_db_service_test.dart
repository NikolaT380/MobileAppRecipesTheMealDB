import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab2/services/meal_db_service.dart';

void main() {
  group('MealDbService', () {
    test('loads categories from the categories endpoint', () async {
      final service = MealDbService(
        client: MockClient((request) async {
          expect(request.url.path, '/api/json/v1/1/categories.php');
          return http.Response(
            jsonEncode({
              'categories': [
                {
                  'strCategory': 'Seafood',
                  'strCategoryThumb': 'https://example.com/seafood.png',
                  'strCategoryDescription': 'Fish and shellfish',
                },
              ],
            }),
            200,
          );
        }),
      );
      addTearDown(service.close);

      final categories = await service.getCategories();

      expect(categories, hasLength(1));
      expect(categories.single.name, 'Seafood');
      expect(categories.single.imageUrl, 'https://example.com/seafood.png');
      expect(categories.single.description, 'Fish and shellfish');
    });

    test('loads meals for the selected category', () async {
      final service = MealDbService(
        client: MockClient((request) async {
          expect(request.url.path, '/api/json/v1/1/filter.php');
          expect(request.url.queryParameters, {'c': 'Seafood & Fish'});
          return http.Response(
            jsonEncode({
              'meals': [
                {
                  'idMeal': '52772',
                  'strMeal': 'Teriyaki Chicken',
                  'strMealThumb': 'https://example.com/meal.png',
                },
              ],
            }),
            200,
          );
        }),
      );
      addTearDown(service.close);

      final meals = await service.getMealsByCategory('Seafood & Fish');

      expect(meals.single.id, '52772');
      expect(meals.single.name, 'Teriyaki Chicken');
    });

    test('searches meals and handles an empty API result', () async {
      final service = MealDbService(
        client: MockClient((request) async {
          expect(request.url.path, '/api/json/v1/1/search.php');
          expect(request.url.queryParameters, {'s': 'chicken soup'});
          return http.Response(jsonEncode({'meals': null}), 200);
        }),
      );
      addTearDown(service.close);

      expect(await service.searchMeals('chicken soup'), isEmpty);
    });

    test('loads a full recipe including its ingredients and video', () async {
      final service = MealDbService(
        client: MockClient((request) async {
          expect(request.url.path, '/api/json/v1/1/lookup.php');
          expect(request.url.queryParameters, {'i': '52772'});
          return http.Response(
            jsonEncode({
              'meals': [
                {
                  'idMeal': '52772',
                  'strMeal': 'Teriyaki Chicken',
                  'strMealThumb': 'https://example.com/meal.png',
                  'strCategory': 'Chicken',
                  'strArea': 'Japanese',
                  'strInstructions': 'Cook the chicken.',
                  'strYoutube': 'https://youtube.com/watch?v=example',
                  'strIngredient1': ' Chicken ',
                  'strMeasure1': ' 2 pieces ',
                  'strIngredient2': ' ',
                  'strMeasure2': 'a pinch',
                },
              ],
            }),
            200,
          );
        }),
      );
      addTearDown(service.close);

      final meal = await service.getMealById('52772');

      expect(meal.category, 'Chicken');
      expect(meal.area, 'Japanese');
      expect(meal.instructions, 'Cook the chicken.');
      expect(meal.youtubeUrl, 'https://youtube.com/watch?v=example');
      expect(meal.ingredients, hasLength(1));
      expect(meal.ingredients.single.name, 'Chicken');
      expect(meal.ingredients.single.measure, '2 pieces');
    });

    test('loads a random recipe from the random endpoint', () async {
      final service = MealDbService(
        client: MockClient((request) async {
          expect(request.url.path, '/api/json/v1/1/random.php');
          return http.Response(
            jsonEncode({
              'meals': [
                {
                  'idMeal': '52800',
                  'strMeal': 'A random dish',
                  'strMealThumb': 'https://example.com/random.png',
                },
              ],
            }),
            200,
          );
        }),
      );
      addTearDown(service.close);

      expect((await service.getRandomMeal()).id, '52800');
    });
  });
}

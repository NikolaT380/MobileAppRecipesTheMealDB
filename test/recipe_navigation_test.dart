import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab2/screens/category_screen.dart';
import 'package:lab2/services/meal_db_service.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('retries loading categories after a request failure', (
    tester,
  ) async {
    var requestCount = 0;
    final service = MealDbService(
      client: MockClient((request) async {
        requestCount++;
        if (requestCount == 1) return http.Response('Unavailable', 503);
        return http.Response(
          jsonEncode({
            'categories': [
              {
                'strCategory': 'Beef',
                'strCategoryThumb': '',
                'strCategoryDescription': 'Beef dishes',
              },
            ],
          }),
          200,
        );
      }),
    );
    addTearDown(service.close);

    await tester.pumpWidget(
      MaterialApp(home: CategoryScreen(service: service)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Обиди се повторно'), findsOneWidget);

    await tester.tap(find.text('Обиди се повторно'));
    await tester.pumpAndSettle();

    expect(find.text('Beef'), findsOneWidget);
    expect(requestCount, 2);
  });

  testWidgets('searches categories and limits meal results to that category', (
    tester,
  ) async {
    final service = MealDbService(
      client: MockClient((request) async {
        switch (request.url.pathSegments.last) {
          case 'categories.php':
            return http.Response(
              jsonEncode({
                'categories': [
                  {
                    'strCategory': 'Beef',
                    'strCategoryThumb': '',
                    'strCategoryDescription': 'Beef dishes',
                  },
                  {
                    'strCategory': 'Seafood',
                    'strCategoryThumb': '',
                    'strCategoryDescription': 'Fish dishes',
                  },
                ],
              }),
              200,
            );
          case 'filter.php':
            expect(request.url.queryParameters, {'c': 'Seafood'});
            return http.Response(
              jsonEncode({
                'meals': [
                  {'idMeal': '1', 'strMeal': 'Seafood Soup', 'strMealThumb': ''},
                ],
              }),
              200,
            );
          case 'search.php':
            expect(request.url.queryParameters, {'s': 'soup'});
            return http.Response(
              jsonEncode({
                'meals': [
                  {
                    'idMeal': '1',
                    'strMeal': 'Seafood Soup',
                    'strMealThumb': '',
                    'strCategory': 'Seafood',
                  },
                  {
                    'idMeal': '2',
                    'strMeal': 'Beef Soup',
                    'strMealThumb': '',
                    'strCategory': 'Beef',
                  },
                ],
              }),
              200,
            );
          case 'lookup.php':
            expect(request.url.queryParameters, {'i': '1'});
            return http.Response(
              jsonEncode({
                'meals': [
                  {
                    'idMeal': '1',
                    'strMeal': 'Seafood Soup',
                    'strMealThumb': '',
                    'strCategory': 'Seafood',
                    'strInstructions': 'Simmer the soup.',
                    'strYoutube': 'https://youtube.com/watch?v=example',
                    'strIngredient1': 'Salt',
                    'strMeasure1': '1 tsp',
                  },
                ],
              }),
              200,
            );
          case 'random.php':
            return http.Response(
              jsonEncode({
                'meals': [
                  {
                    'idMeal': '3',
                    'strMeal': 'Random Curry',
                    'strMealThumb': '',
                    'strInstructions': 'Cook the curry.',
                    'strIngredient1': 'Curry powder',
                    'strMeasure1': '2 tsp',
                  },
                ],
              }),
              200,
            );
          default:
            throw StateError('Unexpected API request: ${request.url}');
        }
      }),
    );
    addTearDown(service.close);

    await tester.pumpWidget(
      MaterialApp(
        home: CategoryScreen(service: service),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Beef'), findsOneWidget);
    expect(find.text('Seafood'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'sea');
    await tester.pumpAndSettle();
    expect(find.text('Seafood'), findsOneWidget);
    expect(find.text('Beef'), findsNothing);

    await tester.tap(find.text('Seafood'));
    await tester.pumpAndSettle();
    expect(find.text('Seafood Soup'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'soup');
    await tester.pump(const Duration(milliseconds: 351));
    await tester.pumpAndSettle();
    expect(find.text('Seafood Soup'), findsOneWidget);
    expect(find.text('Beef Soup'), findsNothing);

    await tester.tap(find.text('Seafood Soup'));
    await tester.pumpAndSettle();
    expect(find.text('Simmer the soup.'), findsOneWidget);
    expect(find.text('Salt — 1 tsp'), findsOneWidget);
    expect(find.text('Погледни го видеото на YouTube'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Случаен рецепт'));
    await tester.pumpAndSettle();
    expect(find.text('Random Curry'), findsNWidgets(2));
    expect(find.text('Cook the curry.'), findsOneWidget);
    expect(find.text('Curry powder — 2 tsp'), findsOneWidget);
  });
}

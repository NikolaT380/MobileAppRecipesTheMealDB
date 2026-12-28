import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/meal.dart';
import '../models/meal_category.dart';

class MealDbService {
  MealDbService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'https://www.themealdb.com/api/json/v1/1/';
  final http.Client _client;

  Future<List<MealCategory>> getCategories() async {
    final data = await _getJson(Uri.parse('${_baseUrl}categories.php'));
    final categories = data['categories'];
    if (categories is! List) {
      throw const FormatException('The categories response is invalid.');
    }

    return categories
        .map((item) => MealCategory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) {
    return _getMeals(_uri('filter.php', {'c': category}));
  }

  Future<List<Meal>> searchMeals(String query) {
    return _getMeals(_uri('search.php', {'s': query}));
  }

  Future<Meal> getMealById(String id) async {
    final data = await _getJson(_uri('lookup.php', {'i': id}));
    final meals = data['meals'];
    if (meals is! List || meals.isEmpty) {
      throw const FormatException('The requested recipe was not found.');
    }

    return Meal.fromJson(meals.first as Map<String, dynamic>);
  }

  Future<Meal> getRandomMeal() async {
    final data = await _getJson(Uri.parse('${_baseUrl}random.php'));
    final meals = data['meals'];
    if (meals is! List || meals.isEmpty) {
      throw const FormatException('No random recipe was returned.');
    }

    return Meal.fromJson(meals.first as Map<String, dynamic>);
  }

  Future<List<Meal>> _getMeals(Uri uri) async {
    final data = await _getJson(uri);
    final meals = data['meals'];
    if (meals == null) return const [];
    if (meals is! List) {
      throw const FormatException('The meals response is invalid.');
    }

    return meals
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Uri _uri(String endpoint, [Map<String, String>? queryParameters]) {
    return Uri.parse('$_baseUrl$endpoint').replace(
      queryParameters: queryParameters,
    );
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'TheMealDB request failed (${response.statusCode}).',
        uri,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('The API returned an invalid response.');
    }
    return decoded;
  }

  void close() => _client.close();
}

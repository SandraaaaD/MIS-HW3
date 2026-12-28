import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';
import '../models/meal_category.dart';
import '../models/recipe.dart';

class ApiService {
  Future<Map<String, dynamic>> _get(String endpoint, [Map<String, String>? params]) async {
    final url = Uri.https('www.themealdb.com', '/api/json/v1/1/$endpoint', params);
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување: ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }

  Future<List<MealCategory>> getCategories() async {
    final data = await _get('categories.php');
    List categories = data['categories'] ?? [];
    return categories.map((json) => MealCategory.fromJson(json)).toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final data = await _get('filter.php', {'c': category});
    List meals = data['meals'] ?? [];
    return meals.map((json) => Meal.fromJson(json)).toList();
  }

  // search.php пребарува низ сите јадења, па ги оставаме само тие од категоријата
  Future<List<Meal>> searchMeals(String query, String category) async {
    final data = await _get('search.php', {'s': query});
    List meals = data['meals'] ?? [];
    return meals
        .where((json) => json['strCategory'] == category)
        .map((json) => Meal.fromJson(json))
        .toList();
  }

  Future<Recipe> getRecipe(String id) async {
    final data = await _get('lookup.php', {'i': id});
    return Recipe.fromJson(data['meals'][0]);
  }

  Future<Recipe> getRandomRecipe() async {
    final data = await _get('random.php');
    return Recipe.fromJson(data['meals'][0]);
  }
}

class Recipe {
  final String id;
  final String name;
  final String image;
  final String category;
  final String area;
  final String instructions;
  final String youtube;
  final List<String> ingredients;

  Recipe({
    required this.id,
    required this.name,
    required this.image,
    required this.category,
    required this.area,
    required this.instructions,
    required this.youtube,
    required this.ingredients,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    // API-то ги враќа состојките како strIngredient1 ... strIngredient20
    List<String> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      String ingredient = (json['strIngredient$i'] ?? '').trim();
      String measure = (json['strMeasure$i'] ?? '').trim();
      if (ingredient.isNotEmpty) {
        ingredients.add(measure.isEmpty ? ingredient : '$ingredient - $measure');
      }
    }

    return Recipe(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      image: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? '',
      area: json['strArea'] ?? '',
      instructions: json['strInstructions'] ?? '',
      youtube: json['strYoutube'] ?? '',
      ingredients: ingredients,
    );
  }
}

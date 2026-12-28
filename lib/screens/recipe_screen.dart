import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';
import '../widgets/error_message.dart';
import '../widgets/favorite_button.dart';

class RecipeScreen extends StatefulWidget {
  // ако нема id, се прикажува рандом рецепт
  final String? mealId;

  const RecipeScreen({super.key, this.mealId});

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  final ApiService api = ApiService();
  late Future<Recipe> recipe;

  @override
  void initState() {
    super.initState();
    recipe = loadRecipe();
  }

  Future<Recipe> loadRecipe() {
    if (widget.mealId == null) {
      return api.getRandomRecipe();
    }
    return api.getRecipe(widget.mealId!);
  }

  Widget buildRecipe(Recipe recipe) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                recipe.image,
                height: 280,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    height: 280,
                    child: Icon(Icons.restaurant, size: 70, color: Colors.grey),
                  );
                },
              ),
            ),
            const SizedBox(height: 15),
            Text(
              recipe.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              '${recipe.category} • ${recipe.area}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Center(
              child: FavoriteButton(
                meal: Meal(id: recipe.id, name: recipe.name, image: recipe.image),
              ),
            ),
            const SizedBox(height: 15),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Состојки',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                    const SizedBox(height: 8),
                    for (String ingredient in recipe.ingredients)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, size: 18, color: Colors.orange),
                            const SizedBox(width: 8),
                            Expanded(child: Text(ingredient)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Инструкции',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                    const SizedBox(height: 8),
                    Text(recipe.instructions),
                  ],
                ),
              ),
            ),
            if (recipe.youtube.isNotEmpty)
              Card(
                color: Colors.red[50],
                child: ListTile(
                  leading: const Icon(Icons.play_circle_fill, color: Colors.red),
                  title: const Text('Погледни на YouTube'),
                  subtitle: Text(recipe.youtube),
                  onTap: () {
                    launchUrl(Uri.parse(recipe.youtube), mode: LaunchMode.externalApplication);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal[50],
      appBar: AppBar(
        title: Text(widget.mealId == null ? 'Рандом рецепт на денот' : 'Рецепт'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Recipe>(
        future: recipe,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorMessage(
              onRetry: () => setState(() {
                recipe = loadRecipe();
              }),
            );
          }
          return buildRecipe(snapshot.data!);
        },
      ),
    );
  }
}

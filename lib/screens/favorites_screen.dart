import 'package:material_ui/material_ui.dart';
import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../widgets/error_message.dart';
import '../widgets/meal_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesService favoritesService = FavoritesService();
  late Stream<List<Meal>> favorites;

  @override
  void initState() {
    super.initState();
    favorites = favoritesService.getFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal[50],
      appBar: AppBar(
        title: const Text('Омилени рецепти'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: StreamBuilder<List<Meal>>(
        stream: favorites,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorMessage(
              onRetry: () => setState(() {
                favorites = favoritesService.getFavorites();
              }),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          List<Meal> meals = snapshot.data!;
          if (meals.isEmpty) {
            return const Center(child: Text('Немате омилени рецепти'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 250,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.9,
            ),
            itemCount: meals.length,
            itemBuilder: (context, index) {
              return MealCard(key: ValueKey(meals[index].id), meal: meals[index]);
            },
          );
        },
      ),
    );
  }
}

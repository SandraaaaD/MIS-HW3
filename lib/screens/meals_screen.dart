import 'package:material_ui/material_ui.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/error_message.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_field.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService api = ApiService();

  List<Meal> meals = [];
  String query = '';
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    loadMeals('');
  }

  Future<void> loadMeals(String value) async {
    String newQuery = value.trim();
    setState(() {
      query = newQuery;
      isLoading = true;
      hasError = false;
    });

    List<Meal> result = [];
    bool failed = false;
    try {
      if (newQuery.isEmpty) {
        result = await api.getMealsByCategory(widget.category);
      } else {
        result = await api.searchMeals(newQuery, widget.category);
      }
    } catch (e) {
      failed = true;
    }

    // ако во меѓувреме е внесен друг текст, овој резултат е застарен
    if (!mounted || newQuery != query) return;
    setState(() {
      meals = result;
      hasError = failed;
      isLoading = false;
    });
  }

  Widget buildGrid() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (hasError) {
      return ErrorMessage(onRetry: () => loadMeals(query));
    }
    if (meals.isEmpty) {
      return const Center(child: Text('Нема такви јадења во оваа категорија'));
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal[50],
      appBar: AppBar(
        title: Text(widget.category),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Column(
        children: [
          SearchField(hint: 'Пребарај јадење', onChanged: loadMeals),
          Expanded(child: buildGrid()),
        ],
      ),
    );
  }
}

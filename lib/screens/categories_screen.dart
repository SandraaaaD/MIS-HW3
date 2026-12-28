import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import '../models/meal_category.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../widgets/category_card.dart';
import '../widgets/error_message.dart';
import '../widgets/search_field.dart';
import 'favorites_screen.dart';
import 'recipe_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ApiService api = ApiService();

  List<MealCategory> categories = [];
  String query = '';
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    loadCategories();
    NotificationService().start(onMessage: showReminder);

    // при клик на нотификација апликацијата се отвора со ?random=1
    if (Uri.base.queryParameters['random'] == '1') {
      WidgetsBinding.instance.addPostFrameCallback((_) => openRandomRecipe());
    }
  }

  void openRandomRecipe() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RecipeScreen()),
    );
  }

  void showReminder(RemoteMessage message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 10),
        content: Text(message.notification?.body ?? 'Погледни го рандом рецептот на денот'),
        action: SnackBarAction(label: 'Отвори', onPressed: openRandomRecipe),
      ),
    );
  }

  Future<void> loadCategories() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      categories = await api.getCategories();
    } catch (e) {
      hasError = true;
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  Widget buildList() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (hasError) {
      return ErrorMessage(onRetry: loadCategories);
    }

    List<MealCategory> filtered = categories
        .where((category) => category.name.toLowerCase().contains(query.trim().toLowerCase()))
        .toList();

    if (filtered.isEmpty) {
      return const Center(child: Text('Нема такви категории'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        return CategoryCard(category: filtered[index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal[50],
      appBar: AppBar(
        title: const Text('Категории на јадења'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Рандом рецепт на денот',
            onPressed: openRandomRecipe,
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Омилени рецепти',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FavoritesScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Пребарај категорија',
            onChanged: (value) => setState(() => query = value),
          ),
          Expanded(child: buildList()),
        ],
      ),
    );
  }
}

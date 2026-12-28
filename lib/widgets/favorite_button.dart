import 'package:material_ui/material_ui.dart';
import '../models/meal.dart';
import '../services/favorites_service.dart';

class FavoriteButton extends StatefulWidget {
  final Meal meal;

  const FavoriteButton({super.key, required this.meal});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  final FavoritesService favoritesService = FavoritesService();
  late Stream<bool> isFavoriteStream;

  @override
  void initState() {
    super.initState();
    isFavoriteStream = favoritesService.isFavorite(widget.meal.id);
  }

  Future<void> toggleFavorite(bool isFavorite) async {
    try {
      if (isFavorite) {
        await favoritesService.removeFavorite(widget.meal.id);
      } else {
        await favoritesService.addFavorite(widget.meal);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Промената не е зачувана')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: isFavoriteStream,
      builder: (context, snapshot) {
        bool isFavorite = snapshot.data ?? false;

        return IconButton(
          style: IconButton.styleFrom(backgroundColor: Colors.white),
          icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red),
          tooltip: isFavorite ? 'Отстрани од омилени' : 'Додај во омилени',
          onPressed: () => toggleFavorite(isFavorite),
        );
      },
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meal.dart';

class FavoritesService {
  final CollectionReference<Map<String, dynamic>> favorites =
      FirebaseFirestore.instance.collection('favorites');

  Stream<List<Meal>> getFavorites() {
    return favorites.snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => Meal.fromJson(doc.data())).toList(),
        );
  }

  Stream<bool> isFavorite(String mealId) {
    return favorites.doc(mealId).snapshots().map((doc) => doc.exists);
  }

  Future<void> addFavorite(Meal meal) {
    return favorites.doc(meal.id).set(meal.toJson());
  }

  Future<void> removeFavorite(String mealId) {
    return favorites.doc(mealId).delete();
  }
}

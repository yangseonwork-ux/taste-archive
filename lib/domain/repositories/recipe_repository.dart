import '../models/recipe.dart';

abstract interface class RecipeRepository {
  Future<List<Recipe>> loadAll();
}

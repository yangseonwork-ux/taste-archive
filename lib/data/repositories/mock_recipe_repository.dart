import '../../domain/models/recipe.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../mock/mock_data.dart';

class MockRecipeRepository implements RecipeRepository {
  const MockRecipeRepository();

  @override
  Future<List<Recipe>> loadAll() async => List.unmodifiable(MockData.recipes);
}

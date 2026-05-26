import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';

abstract interface class IRecipeRepository {
  Future<List<Recipe>> getAll();
  Future<void> save(Recipe recipe);
  Future<void> delete(String id);
  Future<Recipe?> getById(String id);
}

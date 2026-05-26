import 'package:elementary/elementary.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/domain/usecases/delete_recipe_usecase.dart';
import 'package:recipe_book/features/recipes/domain/usecases/get_recipes_usecase.dart';
import 'package:recipe_book/features/recipes/domain/usecases/toggle_favorite_usecase.dart';

class RecipeListModel extends ElementaryModel {
  final GetRecipesUseCase _getRecipes;
  final DeleteRecipeUseCase _deleteRecipe;
  final ToggleFavoriteUseCase _toggleFavorite;

  RecipeListModel(
    this._getRecipes,
    this._deleteRecipe,
    this._toggleFavorite,
  );

  Future<List<Recipe>> loadRecipes() => _getRecipes();

  Future<void> deleteRecipe(String id) => _deleteRecipe(id);

  Future<void> toggleFavorite(Recipe recipe) => _toggleFavorite(recipe);
}

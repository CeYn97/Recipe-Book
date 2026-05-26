import 'package:elementary/elementary.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/domain/repositories/i_recipe_repository.dart';
import 'package:recipe_book/features/recipes/domain/usecases/delete_recipe_usecase.dart';
import 'package:recipe_book/features/recipes/domain/usecases/toggle_favorite_usecase.dart';

class RecipeDetailModel extends ElementaryModel {
  final IRecipeRepository _repository;
  final DeleteRecipeUseCase _deleteRecipe;
  final ToggleFavoriteUseCase _toggleFavorite;

  RecipeDetailModel(
    this._repository,
    this._deleteRecipe,
    this._toggleFavorite,
  );

  Future<Recipe?> loadRecipe(String id) => _repository.getById(id);

  Future<void> deleteRecipe(String id) => _deleteRecipe(id);

  Future<void> toggleFavorite(Recipe recipe) => _toggleFavorite(recipe);
}

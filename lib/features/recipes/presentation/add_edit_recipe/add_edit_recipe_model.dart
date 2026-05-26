import 'package:elementary/elementary.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/domain/usecases/save_recipe_usecase.dart';

class AddEditRecipeModel extends ElementaryModel {
  final SaveRecipeUseCase _saveRecipe;

  AddEditRecipeModel(this._saveRecipe);

  Future<void> saveRecipe(Recipe recipe) => _saveRecipe(recipe);
}

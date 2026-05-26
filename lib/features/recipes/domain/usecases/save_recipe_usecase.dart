import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/domain/repositories/i_recipe_repository.dart';

class SaveRecipeUseCase {
  final IRecipeRepository _repository;

  const SaveRecipeUseCase(this._repository);

  Future<void> call(Recipe recipe) => _repository.save(recipe);
}

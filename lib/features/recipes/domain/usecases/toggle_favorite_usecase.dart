import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/domain/repositories/i_recipe_repository.dart';

class ToggleFavoriteUseCase {
  final IRecipeRepository _repository;

  const ToggleFavoriteUseCase(this._repository);

  Future<void> call(Recipe recipe) =>
      _repository.save(recipe.copyWith(isFavorite: !recipe.isFavorite));
}

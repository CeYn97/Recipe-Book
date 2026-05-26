import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/domain/repositories/i_recipe_repository.dart';

class GetRecipesUseCase {
  final IRecipeRepository _repository;

  const GetRecipesUseCase(this._repository);

  Future<List<Recipe>> call() => _repository.getAll();
}

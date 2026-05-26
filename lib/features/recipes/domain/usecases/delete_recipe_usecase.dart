import 'package:recipe_book/features/recipes/domain/repositories/i_recipe_repository.dart';

class DeleteRecipeUseCase {
  final IRecipeRepository _repository;

  const DeleteRecipeUseCase(this._repository);

  Future<void> call(String id) => _repository.delete(id);
}

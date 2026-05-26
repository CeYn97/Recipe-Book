import 'package:recipe_book/features/recipes/data/datasources/recipe_local_datasource.dart';
import 'package:recipe_book/features/recipes/data/models/recipe_dto.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/domain/repositories/i_recipe_repository.dart';

class RecipeRepositoryImpl implements IRecipeRepository {
  final RecipeLocalDataSource _dataSource;

  RecipeRepositoryImpl(this._dataSource);

  @override
  Future<List<Recipe>> getAll() async =>
      _dataSource.getAll().map(_toEntity).toList();

  @override
  Future<void> save(Recipe recipe) async =>
      _dataSource.save(_toDto(recipe));

  @override
  Future<void> delete(String id) => _dataSource.delete(id);

  @override
  Future<Recipe?> getById(String id) async {
    final dto = _dataSource.getById(id);
    return dto != null ? _toEntity(dto) : null;
  }

  Recipe _toEntity(RecipeDto dto) => Recipe(
        id: dto.id,
        title: dto.title,
        description: dto.description,
        category: RecipeCategory.values[dto.categoryIndex],
        ingredients: List<String>.from(dto.ingredients),
        steps: List<String>.from(dto.steps),
        isFavorite: dto.isFavorite,
        createdAt: DateTime.fromMillisecondsSinceEpoch(dto.createdAtMs),
      );

  RecipeDto _toDto(Recipe recipe) => RecipeDto()
    ..id = recipe.id
    ..title = recipe.title
    ..description = recipe.description
    ..categoryIndex = recipe.category.index
    ..ingredients = List<String>.from(recipe.ingredients)
    ..steps = List<String>.from(recipe.steps)
    ..isFavorite = recipe.isFavorite
    ..createdAtMs = recipe.createdAt.millisecondsSinceEpoch;
}

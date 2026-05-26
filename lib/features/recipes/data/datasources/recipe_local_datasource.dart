import 'package:hive_flutter/hive_flutter.dart';
import 'package:recipe_book/features/recipes/data/models/recipe_dto.dart';

class RecipeLocalDataSource {
  final Box<RecipeDto> _box;

  RecipeLocalDataSource(this._box);

  List<RecipeDto> getAll() => _box.values.toList();

  Future<void> save(RecipeDto dto) => _box.put(dto.id, dto);

  Future<void> delete(String id) => _box.delete(id);

  RecipeDto? getById(String id) => _box.get(id);
}

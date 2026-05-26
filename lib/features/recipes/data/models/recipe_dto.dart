import 'package:hive_flutter/hive_flutter.dart';

part 'recipe_dto.g.dart';

@HiveType(typeId: 0)
class RecipeDto extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late String description;

  @HiveField(3)
  late int categoryIndex;

  @HiveField(4)
  late List<String> ingredients;

  @HiveField(5)
  late List<String> steps;

  @HiveField(6)
  late bool isFavorite;

  @HiveField(7)
  late int createdAtMs;
}

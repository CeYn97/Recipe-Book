import 'package:equatable/equatable.dart';

enum RecipeCategory { breakfast, lunch, dinner, snack, dessert }

extension RecipeCategoryX on RecipeCategory {
  String get displayName => switch (this) {
        RecipeCategory.breakfast => 'Breakfast',
        RecipeCategory.lunch => 'Lunch',
        RecipeCategory.dinner => 'Dinner',
        RecipeCategory.snack => 'Snack',
        RecipeCategory.dessert => 'Dessert',
      };
}

class Recipe extends Equatable {
  final String id;
  final String title;
  final String description;
  final RecipeCategory category;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;
  final DateTime createdAt;

  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.ingredients,
    required this.steps,
    required this.isFavorite,
    required this.createdAt,
  });

  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    RecipeCategory? category,
    List<String>? ingredients,
    List<String>? steps,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        ingredients,
        steps,
        isFavorite,
        createdAt,
      ];
}

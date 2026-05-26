import 'package:elementary/elementary.dart';
import 'package:elementary_helper/elementary_helper.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_book/core/di/di_container.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/domain/usecases/delete_recipe_usecase.dart';
import 'package:recipe_book/features/recipes/domain/usecases/get_recipes_usecase.dart';
import 'package:recipe_book/features/recipes/domain/usecases/toggle_favorite_usecase.dart';
import 'package:recipe_book/features/recipes/presentation/recipe_list/recipe_list_model.dart';
import 'package:recipe_book/features/recipes/presentation/recipe_list/recipe_list_widget.dart';

abstract interface class IRecipeListWidgetModel implements IWidgetModel {
  EntityValueListenable<List<Recipe>> get recipesState;
  ListenableState<RecipeCategory?> get selectedCategory;
  ListenableState<bool> get showFavoritesOnly;

  void loadRecipes();
  Future<void> deleteRecipe(String id);
  Future<void> toggleFavorite(Recipe recipe);
  void selectCategory(RecipeCategory? category);
  void toggleFavoritesFilter();
  Future<void> navigateToDetail(String id);
  Future<void> navigateToAdd();
  Future<void> navigateToEdit(Recipe recipe);
}

RecipeListWidgetModel createRecipeListWM(BuildContext context) =>
    RecipeListWidgetModel(
      RecipeListModel(
        getIt<GetRecipesUseCase>(),
        getIt<DeleteRecipeUseCase>(),
        getIt<ToggleFavoriteUseCase>(),
      ),
    );

class RecipeListWidgetModel
    extends WidgetModel<RecipeListWidget, RecipeListModel>
    implements IRecipeListWidgetModel {
  List<Recipe> _allRecipes = [];

  final _recipesState = EntityStateNotifier<List<Recipe>>();
  final _selectedCategory = StateNotifier<RecipeCategory?>();
  final _showFavoritesOnly = StateNotifier<bool>(initValue: false);

  @override
  EntityValueListenable<List<Recipe>> get recipesState => _recipesState;

  @override
  ListenableState<RecipeCategory?> get selectedCategory => _selectedCategory;

  @override
  ListenableState<bool> get showFavoritesOnly => _showFavoritesOnly;

  RecipeListWidgetModel(super.model);

  @override
  void initWidgetModel() {
    super.initWidgetModel();
    loadRecipes();
  }

  @override
  void loadRecipes() async {
    _recipesState.loading(_allRecipes.isEmpty ? null : _allRecipes);
    try {
      _allRecipes = await model.loadRecipes();
      _applyFilters();
    } catch (e) {
      _recipesState.error(e is Exception ? e : Exception(e.toString()));
    }
  }

  @override
  Future<void> deleteRecipe(String id) async {
    await model.deleteRecipe(id);
    _allRecipes = _allRecipes.where((r) => r.id != id).toList();
    _applyFilters();
  }

  @override
  Future<void> toggleFavorite(Recipe recipe) async {
    await model.toggleFavorite(recipe);
    final index = _allRecipes.indexWhere((r) => r.id == recipe.id);
    if (index != -1) {
      _allRecipes = List.from(_allRecipes)
        ..[index] = recipe.copyWith(isFavorite: !recipe.isFavorite);
    }
    _applyFilters();
  }

  @override
  void selectCategory(RecipeCategory? category) {
    _selectedCategory.accept(category);
    _applyFilters();
  }

  @override
  void toggleFavoritesFilter() {
    _showFavoritesOnly.accept(!(_showFavoritesOnly.value ?? false));
    _applyFilters();
  }

  @override
  Future<void> navigateToDetail(String id) async {
    await context.push('/recipe/$id');
    loadRecipes();
  }

  @override
  Future<void> navigateToAdd() async {
    await context.push('/add');
    loadRecipes();
  }

  @override
  Future<void> navigateToEdit(Recipe recipe) async {
    await context.push('/edit', extra: recipe);
    loadRecipes();
  }

  void _applyFilters() {
    var filtered = List<Recipe>.from(_allRecipes);
    final category = _selectedCategory.value;
    final favOnly = _showFavoritesOnly.value ?? false;

    if (category != null) {
      filtered = filtered.where((r) => r.category == category).toList();
    }
    if (favOnly) {
      filtered = filtered.where((r) => r.isFavorite).toList();
    }

    _recipesState.content(filtered);
  }

  @override
  void dispose() {
    _recipesState.dispose();
    _selectedCategory.dispose();
    _showFavoritesOnly.dispose();
    super.dispose();
  }
}

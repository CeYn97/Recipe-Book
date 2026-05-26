import 'package:elementary/elementary.dart';
import 'package:elementary_helper/elementary_helper.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_book/core/di/di_container.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/domain/repositories/i_recipe_repository.dart';
import 'package:recipe_book/features/recipes/domain/usecases/delete_recipe_usecase.dart';
import 'package:recipe_book/features/recipes/domain/usecases/toggle_favorite_usecase.dart';
import 'package:recipe_book/features/recipes/presentation/recipe_detail/recipe_detail_model.dart';
import 'package:recipe_book/features/recipes/presentation/recipe_detail/recipe_detail_widget.dart';

abstract interface class IRecipeDetailWidgetModel implements IWidgetModel {
  EntityValueListenable<Recipe> get recipeState;

  Future<void> toggleFavorite();
  Future<void> deleteRecipe();
  Future<void> navigateToEdit();
}

RecipeDetailWidgetModel createRecipeDetailWM(BuildContext context) =>
    RecipeDetailWidgetModel(
      RecipeDetailModel(
        getIt<IRecipeRepository>(),
        getIt<DeleteRecipeUseCase>(),
        getIt<ToggleFavoriteUseCase>(),
      ),
    );

class RecipeDetailWidgetModel
    extends WidgetModel<RecipeDetailWidget, RecipeDetailModel>
    implements IRecipeDetailWidgetModel {
  final _recipeState = EntityStateNotifier<Recipe>();

  @override
  EntityValueListenable<Recipe> get recipeState => _recipeState;

  RecipeDetailWidgetModel(super.model);

  @override
  void initWidgetModel() {
    super.initWidgetModel();
    _loadRecipe();
  }

  Future<void> _loadRecipe() async {
    _recipeState.loading();
    try {
      final recipe = await model.loadRecipe(widget.recipeId);
      if (recipe != null) {
        _recipeState.content(recipe);
      } else {
        _recipeState.error(Exception('Recipe not found'));
      }
    } catch (e) {
      _recipeState.error(e is Exception ? e : Exception(e.toString()));
    }
  }

  @override
  Future<void> toggleFavorite() async {
    final current = _recipeState.value.data;
    if (current == null) return;
    await model.toggleFavorite(current);
    if (!isMounted) return;
    _recipeState.content(current.copyWith(isFavorite: !current.isFavorite));
  }

  @override
  Future<void> deleteRecipe() async {
    final current = _recipeState.value.data;
    if (current == null) return;
    final router = GoRouter.of(context);
    final confirmed = await _showDeleteConfirmation();
    if (!isMounted) return;
    if (!confirmed) return;
    await model.deleteRecipe(current.id);
    if (!isMounted) return;
    if (router.canPop()) router.pop();
  }

  @override
  Future<void> navigateToEdit() async {
    final current = _recipeState.value.data;
    if (current == null) return;
    await context.push('/edit', extra: current);
    if (!isMounted) return;
    _loadRecipe();
  }

  Future<bool> _showDeleteConfirmation() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Recipe'),
        content:
            const Text('Are you sure you want to delete this recipe?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  void dispose() {
    _recipeState.dispose();
    super.dispose();
  }
}

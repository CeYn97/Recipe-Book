import 'package:elementary/elementary.dart';
import 'package:elementary_helper/elementary_helper.dart';
import 'package:flutter/material.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/presentation/recipe_list/recipe_list_wm.dart';

class RecipeListWidget extends ElementaryWidget<IRecipeListWidgetModel> {
  const RecipeListWidget({
    super.key,
    WidgetModelFactory wmFactory = createRecipeListWM,
  }) : super(wmFactory);

  @override
  Widget build(IRecipeListWidgetModel wm) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Book'),
        actions: [
          StateNotifierBuilder<bool>(
            listenableState: wm.showFavoritesOnly,
            builder: (_, showFav) => IconButton(
              icon: Icon(
                (showFav ?? false) ? Icons.favorite : Icons.favorite_border,
                color: (showFav ?? false) ? Colors.red : null,
              ),
              tooltip: 'Show favorites',
              onPressed: wm.toggleFavoritesFilter,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _CategoryFilterBar(wm: wm),
          Expanded(
            child: EntityStateNotifierBuilder<List<Recipe>>(
              listenableEntityState: wm.recipesState,
              loadingBuilder: (_, recipes) {
                if (recipes != null && recipes.isNotEmpty) {
                  return _RecipeList(recipes: recipes, wm: wm);
                }
                return const Center(child: CircularProgressIndicator());
              },
              errorBuilder: (_, e, recipes) {
                if (recipes != null && recipes.isNotEmpty) {
                  return _RecipeList(recipes: recipes, wm: wm);
                }
                return _ErrorView(
                  message: e?.toString() ?? 'Something went wrong',
                  onRetry: wm.loadRecipes,
                );
              },
              builder: (_, recipes) {
                if (recipes == null || recipes.isEmpty) {
                  return const _EmptyView();
                }
                return _RecipeList(recipes: recipes, wm: wm);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: wm.navigateToAdd,
        icon: const Icon(Icons.add),
        label: const Text('New Recipe'),
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  final IRecipeListWidgetModel wm;

  const _CategoryFilterBar({required this.wm});

  @override
  Widget build(BuildContext context) {
    return StateNotifierBuilder<RecipeCategory?>(
      listenableState: wm.selectedCategory,
      builder: (_, selectedCategory) {
        return SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              _CategoryChip(
                label: 'All',
                isSelected: selectedCategory == null,
                onTap: () => wm.selectCategory(null),
              ),
              ...RecipeCategory.values.map(
                (cat) => _CategoryChip(
                  label: cat.displayName,
                  isSelected: selectedCategory == cat,
                  onTap: () =>
                      wm.selectCategory(selectedCategory == cat ? null : cat),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: colorScheme.primaryContainer,
        labelStyle: TextStyle(
          color: isSelected ? colorScheme.onPrimaryContainer : null,
          fontWeight: isSelected ? FontWeight.w600 : null,
        ),
      ),
    );
  }
}

class _RecipeList extends StatelessWidget {
  final List<Recipe> recipes;
  final IRecipeListWidgetModel wm;

  const _RecipeList({required this.recipes, required this.wm});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: recipes.length,
      itemBuilder: (_, index) {
        final recipe = recipes[index];
        return _RecipeCard(
          recipe: recipe,
          onTap: () => wm.navigateToDetail(recipe.id),
          onFavorite: () => wm.toggleFavorite(recipe),
          onEdit: () => wm.navigateToEdit(recipe),
          onDelete: () => wm.deleteRecipe(recipe.id),
        );
      },
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _RecipeCard({
    required this.recipe,
    required this.onTap,
    required this.onFavorite,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      recipe.title,
                      style: textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      recipe.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: recipe.isFavorite ? Colors.red : null,
                    ),
                    onPressed: onFavorite,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 4),
                  PopupMenuButton<_CardAction>(
                    onSelected: (action) {
                      if (action == _CardAction.edit) onEdit();
                      if (action == _CardAction.delete) onDelete();
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: _CardAction.edit,
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: _CardAction.delete,
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline,
                                color: colorScheme.error),
                            const SizedBox(width: 8),
                            Text(
                              'Delete',
                              style: TextStyle(color: colorScheme.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    iconSize: 20,
                  ),
                ],
              ),
              if (recipe.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  recipe.description,
                  style: textTheme.bodySmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _InfoChip(
                    icon: Icons.category_outlined,
                    label: recipe.category.displayName,
                  ),
                  _InfoChip(
                    icon: Icons.shopping_basket_outlined,
                    label: '${recipe.ingredients.length} ingredients',
                  ),
                  _InfoChip(
                    icon: Icons.format_list_numbered,
                    label: '${recipe.steps.length} steps',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colorScheme.outline),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: colorScheme.outline),
        ),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.restaurant_menu,
            size: 72,
            color: colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No recipes yet',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap "New Recipe" to get started',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: colorScheme.outline),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: colorScheme.error),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

enum _CardAction { edit, delete }

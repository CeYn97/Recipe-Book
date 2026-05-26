import 'package:elementary/elementary.dart';
import 'package:elementary_helper/elementary_helper.dart';
import 'package:flutter/material.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/presentation/recipe_detail/recipe_detail_wm.dart';

class RecipeDetailWidget extends ElementaryWidget<IRecipeDetailWidgetModel> {
  final String recipeId;

  const RecipeDetailWidget({
    super.key,
    required this.recipeId,
    WidgetModelFactory wmFactory = createRecipeDetailWM,
  }) : super(wmFactory);

  @override
  Widget build(IRecipeDetailWidgetModel wm) {
    return Scaffold(
      body: EntityStateNotifierBuilder<Recipe>(
        listenableEntityState: wm.recipeState,
        loadingBuilder: (context, data) => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        errorBuilder: (context, e, data) => Scaffold(
          appBar: AppBar(),
          body: Center(
            child: Text(e?.toString() ?? 'Failed to load recipe'),
          ),
        ),
        builder: (_, recipe) {
          if (recipe == null) return const SizedBox.shrink();
          return _RecipeDetailView(recipe: recipe, wm: wm);
        },
      ),
    );
  }
}

class _RecipeDetailView extends StatelessWidget {
  final Recipe recipe;
  final IRecipeDetailWidgetModel wm;

  const _RecipeDetailView({required this.recipe, required this.wm});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 180,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
              recipe.title,
              style: const TextStyle(shadows: [
                Shadow(blurRadius: 4, color: Colors.black45),
              ]),
            ),
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary,
                    colorScheme.tertiary,
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.restaurant,
                  size: 64,
                  color: colorScheme.onPrimary.withValues(alpha: 0.3),
                ),
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: recipe.isFavorite ? Colors.red[300] : null,
              ),
              onPressed: wm.toggleFavorite,
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: wm.navigateToEdit,
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: colorScheme.error),
              onPressed: wm.deleteRecipe,
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _CategoryBadge(category: recipe.category),
              if (recipe.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(recipe.description, style: textTheme.bodyMedium),
              ],
              const SizedBox(height: 24),
              _SectionHeader(
                icon: Icons.shopping_basket_outlined,
                title: 'Ingredients',
                count: recipe.ingredients.length,
              ),
              const SizedBox(height: 12),
              ...recipe.ingredients.map(
                (ingredient) => _IngredientItem(text: ingredient),
              ),
              const SizedBox(height: 24),
              _SectionHeader(
                icon: Icons.format_list_numbered,
                title: 'Steps',
                count: recipe.steps.length,
              ),
              const SizedBox(height: 12),
              ...recipe.steps.asMap().entries.map(
                    (entry) =>
                        _StepItem(index: entry.key + 1, text: entry.value),
                  ),
              const SizedBox(height: 32),
            ]),
          ),
        ),
      ],
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final RecipeCategory category;

  const _CategoryBadge({required this.category});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.category_outlined,
            size: 16,
            color: colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 6),
          Text(
            category.displayName,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, color: colorScheme.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style:
              textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$count',
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}

class _IngredientItem extends StatelessWidget {
  final String text;

  const _IngredientItem({required this.text});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6, right: 12),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final int index;
  final String text;

  const _StepItem({required this.index, required this.text});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$index',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(text, style: textTheme.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}

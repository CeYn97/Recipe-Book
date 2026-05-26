import 'package:go_router/go_router.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/presentation/add_edit_recipe/add_edit_recipe_widget.dart';
import 'package:recipe_book/features/recipes/presentation/recipe_detail/recipe_detail_widget.dart';
import 'package:recipe_book/features/recipes/presentation/recipe_list/recipe_list_widget.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, _) => const RecipeListWidget(),
    ),
    GoRoute(
      path: '/recipe/:id',
      builder: (_, state) => RecipeDetailWidget(
        recipeId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/add',
      builder: (context, _) => const AddEditRecipeWidget(),
    ),
    GoRoute(
      path: '/edit',
      builder: (_, state) => AddEditRecipeWidget(
        recipe: state.extra as Recipe,
      ),
    ),
  ],
);

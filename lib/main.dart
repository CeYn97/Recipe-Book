import 'package:flutter/material.dart';
import 'package:recipe_book/app/app.dart';
import 'package:recipe_book/core/di/di_container.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/domain/repositories/i_recipe_repository.dart';
import 'package:recipe_book/features/recipes/domain/usecases/save_recipe_usecase.dart';
import 'package:uuid/uuid.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDI();
  await _seedIfNeeded();
  runApp(const App());
}

Future<void> _seedIfNeeded() async {
  final repo = getIt<IRecipeRepository>();
  final existing = await repo.getAll();
  if (existing.isNotEmpty) return;

  final save = getIt<SaveRecipeUseCase>();
  for (final recipe in _seedRecipes) {
    await save(recipe);
  }
}

final _uuid = const Uuid();

final List<Recipe> _seedRecipes = [
  Recipe(
    id: _uuid.v4(),
    title: 'Spaghetti Carbonara',
    description:
        'A classic Italian pasta dish made with eggs, cheese, pancetta, and black pepper.',
    category: RecipeCategory.dinner,
    ingredients: const [
      '400g spaghetti',
      '200g pancetta or guanciale',
      '4 large eggs',
      '100g Pecorino Romano',
      '50g Parmesan',
      'Black pepper to taste',
      'Salt for pasta water',
    ],
    steps: const [
      'Cook spaghetti in salted boiling water until al dente.',
      'Fry pancetta in a large pan until crispy. Remove from heat.',
      'Whisk eggs with grated cheese and plenty of black pepper.',
      'Drain pasta, reserving 1 cup of pasta water.',
      'Add hot pasta to the pancetta pan off heat. Mix well.',
      'Pour egg mixture over pasta, tossing quickly and adding pasta water to create a creamy sauce.',
      'Serve immediately with extra cheese and pepper.',
    ],
    isFavorite: false,
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
  ),
  Recipe(
    id: _uuid.v4(),
    title: 'Classic Pancakes',
    description:
        'Fluffy and golden breakfast pancakes perfect for a lazy weekend morning.',
    category: RecipeCategory.breakfast,
    ingredients: const [
      '1 cup all-purpose flour',
      '2 tablespoons sugar',
      '1 teaspoon baking powder',
      '1/2 teaspoon baking soda',
      '1/4 teaspoon salt',
      '3/4 cup buttermilk',
      '1 large egg',
      '2 tablespoons melted butter',
    ],
    steps: const [
      'Mix flour, sugar, baking powder, baking soda, and salt in a bowl.',
      'In another bowl, whisk together buttermilk, egg, and melted butter.',
      'Pour wet ingredients into dry and stir until just combined (lumps are fine).',
      'Heat a non-stick pan over medium heat and lightly grease it.',
      'Pour 1/4 cup batter per pancake. Cook until bubbles form, then flip.',
      'Cook for 1–2 more minutes until golden. Serve with maple syrup.',
    ],
    isFavorite: true,
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
  ),
  Recipe(
    id: _uuid.v4(),
    title: 'Caesar Salad',
    description:
        'A crisp romaine salad with a tangy Caesar dressing, croutons, and Parmesan.',
    category: RecipeCategory.lunch,
    ingredients: const [
      '2 romaine lettuce heads',
      '1/2 cup Parmesan, shaved',
      '1 cup croutons',
      '3 tablespoons Caesar dressing',
      'Lemon juice to taste',
      'Black pepper to taste',
    ],
    steps: const [
      'Wash and chop romaine lettuce into bite-sized pieces.',
      'Add Caesar dressing and toss to coat evenly.',
      'Top with croutons and shaved Parmesan.',
      'Finish with a squeeze of lemon juice and black pepper.',
    ],
    isFavorite: false,
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
  Recipe(
    id: _uuid.v4(),
    title: 'Chocolate Lava Cake',
    description:
        'Decadent individual chocolate cakes with a warm, gooey molten center.',
    category: RecipeCategory.dessert,
    ingredients: const [
      '115g dark chocolate (70% cacao)',
      '115g unsalted butter',
      '2 whole eggs',
      '2 egg yolks',
      '60g powdered sugar',
      '2 tablespoons all-purpose flour',
      'Pinch of salt',
      'Butter and cocoa powder for ramekins',
    ],
    steps: const [
      'Preheat oven to 220°C. Butter and dust 4 ramekins with cocoa powder.',
      'Melt chocolate and butter together over a double boiler. Let cool slightly.',
      'Whisk eggs, yolks, and sugar until pale and slightly thickened.',
      'Fold chocolate mixture into the egg mixture.',
      'Sift in flour and salt, fold gently until just combined.',
      'Divide batter among ramekins. Bake for 12 minutes.',
      'Run a knife around edges, invert onto plates. Serve immediately.',
    ],
    isFavorite: true,
    createdAt: DateTime.now(),
  ),
];

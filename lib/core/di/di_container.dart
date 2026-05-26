import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:recipe_book/features/recipes/data/datasources/recipe_local_datasource.dart';
import 'package:recipe_book/features/recipes/data/models/recipe_dto.dart';
import 'package:recipe_book/features/recipes/data/repositories/recipe_repository_impl.dart';
import 'package:recipe_book/features/recipes/domain/repositories/i_recipe_repository.dart';
import 'package:recipe_book/features/recipes/domain/usecases/delete_recipe_usecase.dart';
import 'package:recipe_book/features/recipes/domain/usecases/get_recipes_usecase.dart';
import 'package:recipe_book/features/recipes/domain/usecases/save_recipe_usecase.dart';
import 'package:recipe_book/features/recipes/domain/usecases/toggle_favorite_usecase.dart';

final getIt = GetIt.instance;

Future<void> setupDI() async {
  await Hive.initFlutter();
  Hive.registerAdapter(RecipeDtoAdapter());
  final box = await Hive.openBox<RecipeDto>('recipes');

  getIt.registerSingleton<RecipeLocalDataSource>(RecipeLocalDataSource(box));
  getIt.registerSingleton<IRecipeRepository>(
    RecipeRepositoryImpl(getIt<RecipeLocalDataSource>()),
  );
  getIt.registerSingleton<GetRecipesUseCase>(
    GetRecipesUseCase(getIt<IRecipeRepository>()),
  );
  getIt.registerSingleton<SaveRecipeUseCase>(
    SaveRecipeUseCase(getIt<IRecipeRepository>()),
  );
  getIt.registerSingleton<DeleteRecipeUseCase>(
    DeleteRecipeUseCase(getIt<IRecipeRepository>()),
  );
  getIt.registerSingleton<ToggleFavoriteUseCase>(
    ToggleFavoriteUseCase(getIt<IRecipeRepository>()),
  );
}

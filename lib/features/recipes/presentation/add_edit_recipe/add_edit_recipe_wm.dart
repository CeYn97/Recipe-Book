import 'package:elementary/elementary.dart';
import 'package:elementary_helper/elementary_helper.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:recipe_book/core/di/di_container.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/domain/usecases/save_recipe_usecase.dart';
import 'package:recipe_book/features/recipes/presentation/add_edit_recipe/add_edit_recipe_model.dart';
import 'package:recipe_book/features/recipes/presentation/add_edit_recipe/add_edit_recipe_widget.dart';
import 'package:uuid/uuid.dart';

abstract interface class IAddEditRecipeWidgetModel implements IWidgetModel {
  TextEditingController get titleController;
  TextEditingController get descriptionController;
  ListenableState<RecipeCategory> get selectedCategory;
  ListenableState<List<String>> get ingredients;
  ListenableState<List<String>> get steps;
  ListenableState<bool> get isSaving;

  bool get isEditMode;

  void selectCategory(RecipeCategory category);
  void addIngredient();
  void removeIngredient(int index);
  void updateIngredient(int index, String value);
  void addStep();
  void removeStep(int index);
  void updateStep(int index, String value);
  Future<void> save();
}

AddEditRecipeWidgetModel createAddEditRecipeWM(BuildContext context) =>
    AddEditRecipeWidgetModel(
      AddEditRecipeModel(getIt<SaveRecipeUseCase>()),
    );

class AddEditRecipeWidgetModel
    extends WidgetModel<AddEditRecipeWidget, AddEditRecipeModel>
    implements IAddEditRecipeWidgetModel {
  @override
  late final TextEditingController titleController;

  @override
  late final TextEditingController descriptionController;

  final List<TextEditingController> _ingredientControllers = [];
  final List<TextEditingController> _stepControllers = [];

  final _selectedCategory =
      StateNotifier<RecipeCategory>(initValue: RecipeCategory.lunch);
  final _ingredients = StateNotifier<List<String>>(initValue: []);
  final _steps = StateNotifier<List<String>>(initValue: []);
  final _isSaving = StateNotifier<bool>(initValue: false);

  @override
  ListenableState<RecipeCategory> get selectedCategory => _selectedCategory;

  @override
  ListenableState<List<String>> get ingredients => _ingredients;

  @override
  ListenableState<List<String>> get steps => _steps;

  @override
  ListenableState<bool> get isSaving => _isSaving;

  @override
  bool get isEditMode => widget.recipe != null;

  AddEditRecipeWidgetModel(super.model);

  @override
  void initWidgetModel() {
    super.initWidgetModel();
    final recipe = widget.recipe;
    titleController = TextEditingController(text: recipe?.title ?? '');
    descriptionController =
        TextEditingController(text: recipe?.description ?? '');

    if (recipe != null) {
      _selectedCategory.accept(recipe.category);
      _ingredients.accept(List.from(recipe.ingredients));
      _steps.accept(List.from(recipe.steps));
      for (final ing in recipe.ingredients) {
        _ingredientControllers.add(TextEditingController(text: ing));
      }
      for (final step in recipe.steps) {
        _stepControllers.add(TextEditingController(text: step));
      }
    }
  }

  @override
  void selectCategory(RecipeCategory category) {
    _selectedCategory.accept(category);
  }

  @override
  void addIngredient() {
    final controller = TextEditingController();
    _ingredientControllers.add(controller);
    final updated = List<String>.from(_ingredients.value ?? [])..add('');
    _ingredients.accept(updated);
  }

  @override
  void removeIngredient(int index) {
    _ingredientControllers[index].dispose();
    _ingredientControllers.removeAt(index);
    final updated = List<String>.from(_ingredients.value ?? [])
      ..removeAt(index);
    _ingredients.accept(updated);
  }

  @override
  void updateIngredient(int index, String value) {
    final updated = List<String>.from(_ingredients.value ?? []);
    if (index < updated.length) updated[index] = value;
    _ingredients.accept(updated);
  }

  @override
  void addStep() {
    final controller = TextEditingController();
    _stepControllers.add(controller);
    final updated = List<String>.from(_steps.value ?? [])..add('');
    _steps.accept(updated);
  }

  @override
  void removeStep(int index) {
    _stepControllers[index].dispose();
    _stepControllers.removeAt(index);
    final updated = List<String>.from(_steps.value ?? [])..removeAt(index);
    _steps.accept(updated);
  }

  @override
  void updateStep(int index, String value) {
    final updated = List<String>.from(_steps.value ?? []);
    if (index < updated.length) updated[index] = value;
    _steps.accept(updated);
  }

  List<TextEditingController> get ingredientControllers =>
      _ingredientControllers;

  List<TextEditingController> get stepControllers => _stepControllers;

  @override
  Future<void> save() async {
    final title = titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a recipe title')),
      );
      return;
    }

    final ingredients = _ingredientControllers
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final steps = _stepControllers
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    _isSaving.accept(true);
    try {
      final existing = widget.recipe;
      final recipe = Recipe(
        id: existing?.id ?? const Uuid().v4(),
        title: title,
        description: descriptionController.text.trim(),
        category: _selectedCategory.value ?? RecipeCategory.lunch,
        ingredients: ingredients,
        steps: steps,
        isFavorite: existing?.isFavorite ?? false,
        createdAt: existing?.createdAt ?? DateTime.now(),
      );
      await model.saveRecipe(recipe);
      if (!isMounted) return;
      if (router.canPop()) router.pop();
    } catch (e) {
      if (!isMounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Failed to save: ${e.toString()}')),
      );
    } finally {
      _isSaving.accept(false);
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    for (final c in _ingredientControllers) {
      c.dispose();
    }
    for (final c in _stepControllers) {
      c.dispose();
    }
    _selectedCategory.dispose();
    _ingredients.dispose();
    _steps.dispose();
    _isSaving.dispose();
    super.dispose();
  }
}

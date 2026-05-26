import 'package:elementary/elementary.dart';
import 'package:elementary_helper/elementary_helper.dart';
import 'package:flutter/material.dart';
import 'package:recipe_book/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_book/features/recipes/presentation/add_edit_recipe/add_edit_recipe_wm.dart';

class AddEditRecipeWidget extends ElementaryWidget<IAddEditRecipeWidgetModel> {
  final Recipe? recipe;

  const AddEditRecipeWidget({
    super.key,
    this.recipe,
    WidgetModelFactory wmFactory = createAddEditRecipeWM,
  }) : super(wmFactory);

  @override
  Widget build(IAddEditRecipeWidgetModel wm) {
    return Scaffold(
      appBar: AppBar(
        title: Text(wm.isEditMode ? 'Edit Recipe' : 'New Recipe'),
        actions: [
          StateNotifierBuilder<bool>(
            listenableState: wm.isSaving,
            builder: (_, saving) => saving ?? false
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : TextButton(
                    onPressed: wm.save,
                    child: const Text('Save'),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionLabel(text: 'Title *'),
            const SizedBox(height: 8),
            TextField(
              controller: wm.titleController,
              decoration: const InputDecoration(
                hintText: 'E.g. Spaghetti Carbonara',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),
            _SectionLabel(text: 'Description'),
            const SizedBox(height: 8),
            TextField(
              controller: wm.descriptionController,
              decoration: const InputDecoration(
                hintText: 'Brief description of the dish...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),
            _SectionLabel(text: 'Category'),
            const SizedBox(height: 8),
            StateNotifierBuilder<RecipeCategory>(
              listenableState: wm.selectedCategory,
              builder: (_, selected) => _CategorySelector(
                selected: selected ?? RecipeCategory.lunch,
                onSelect: wm.selectCategory,
              ),
            ),
            const SizedBox(height: 24),
            _DynamicListSection(
              title: 'Ingredients',
              icon: Icons.shopping_basket_outlined,
              listenableState: wm.ingredients,
              getControllers: () =>
                  (wm as AddEditRecipeWidgetModel).ingredientControllers,
              onAdd: wm.addIngredient,
              onRemove: wm.removeIngredient,
              onChanged: wm.updateIngredient,
              hintText: 'E.g. 200g pasta',
            ),
            const SizedBox(height: 24),
            _DynamicListSection(
              title: 'Steps',
              icon: Icons.format_list_numbered,
              listenableState: wm.steps,
              getControllers: () =>
                  (wm as AddEditRecipeWidgetModel).stepControllers,
              onAdd: wm.addStep,
              onRemove: wm.removeStep,
              onChanged: wm.updateStep,
              hintText: 'Describe this step...',
              numbered: true,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context)
          .textTheme
          .labelLarge
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _CategorySelector extends StatelessWidget {
  final RecipeCategory selected;
  final ValueChanged<RecipeCategory> onSelect;

  const _CategorySelector({
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: RecipeCategory.values.map((cat) {
        final isSelected = cat == selected;
        return ChoiceChip(
          label: Text(cat.displayName),
          selected: isSelected,
          onSelected: (_) => onSelect(cat),
          selectedColor: colorScheme.primaryContainer,
          labelStyle: TextStyle(
            color: isSelected ? colorScheme.onPrimaryContainer : null,
            fontWeight: isSelected ? FontWeight.w600 : null,
          ),
        );
      }).toList(),
    );
  }
}

class _DynamicListSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final ListenableState<List<String>> listenableState;
  final List<TextEditingController> Function() getControllers;
  final VoidCallback onAdd;
  final void Function(int) onRemove;
  final void Function(int, String) onChanged;
  final String hintText;
  final bool numbered;

  const _DynamicListSection({
    required this.title,
    required this.icon,
    required this.listenableState,
    required this.getControllers,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    required this.hintText,
    this.numbered = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return StateNotifierBuilder<List<String>>(
      listenableState: listenableState,
      builder: (_, items) {
        final list = items ?? [];
        final controllers = getControllers();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No $title added yet',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                        fontStyle: FontStyle.italic,
                      ),
                ),
              )
            else
              ...list.asMap().entries.map((entry) {
                final index = entry.key;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (numbered)
                        Container(
                          width: 28,
                          height: 28,
                          margin: const EdgeInsets.only(top: 10, right: 8),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        )
                      else
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(top: 20, right: 12),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Expanded(
                        child: TextField(
                          controller: index < controllers.length
                              ? controllers[index]
                              : null,
                          onChanged: (v) => onChanged(index, v),
                          decoration: InputDecoration(
                            hintText: hintText,
                            border: const OutlineInputBorder(),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          maxLines: numbered ? 3 : 1,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close,
                            size: 18, color: colorScheme.error),
                        onPressed: () => onRemove(index),
                        padding: const EdgeInsets.only(left: 4),
                        constraints: const BoxConstraints(),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

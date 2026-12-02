import 'package:flutter/material.dart';

import 'data/gather_data_store.dart';
import 'RecipeCRUD/add_recipe_ingredients.dart';
import 'RecipeCRUD/delete_recipe.dart';
import 'RecipeCRUD/edit_recipe.dart';

export 'data/gather_data_store.dart' show RecipeData;

// Collects the details needed to create a recipe.
class NewRecipePage extends StatefulWidget {
  const NewRecipePage({super.key, this.initialRecipe});

  final RecipeData? initialRecipe;

  @override
  State<NewRecipePage> createState() => _NewRecipePageState();
}

class _NewRecipePageState extends State<NewRecipePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _preparationController = TextEditingController();

  bool get _isEditing => widget.initialRecipe != null;

  @override
  void initState() {
    super.initState();
    final RecipeData? recipe = widget.initialRecipe;
    if (recipe != null) {
      _nameController.text = recipe.name;
      _ingredientsController.text = recipe.ingredients.join('\n');
      _preparationController.text = recipe.preparation;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ingredientsController.dispose();
    _preparationController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final List<String> ingredients = _ingredientsController.text
        .split('\n')
        .map((String ingredient) => ingredient.trim())
        .where((String ingredient) => ingredient.isNotEmpty)
        .toList();

    final RecipeData? initialRecipe = widget.initialRecipe;
    Navigator.of(context).pop(
      RecipeData(
        id: initialRecipe?.id ?? '',
        name: _nameController.text.trim(),
        ingredients: ingredients,
        checkedIngredients: List<bool>.generate(ingredients.length, (
          int index,
        ) {
          final int previousIndex =
              initialRecipe?.ingredients.indexOf(ingredients[index]) ?? -1;
          return previousIndex >= 0 &&
                  previousIndex < initialRecipe!.checkedIngredients.length
              ? initialRecipe.checkedIngredients[previousIndex]
              : false;
        }),
        preparation: _preparationController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Recipe' : 'New Recipe')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              TextFormField(
                key: const ValueKey<String>('recipe-name'),
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Recipe name'),
                textCapitalization: TextCapitalization.sentences,
                validator: (String? value) =>
                    value == null || value.trim().isEmpty
                    ? 'Enter a recipe name'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey<String>('recipe-ingredients'),
                controller: _ingredientsController,
                decoration: const InputDecoration(
                  labelText: 'Ingredients',
                  hintText: 'Enter one ingredient per line',
                  alignLabelWithHint: true,
                ),
                minLines: 4,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                validator: (String? value) =>
                    value == null ||
                        value
                            .split('\n')
                            .every((String line) => line.trim().isEmpty)
                    ? 'Enter at least one ingredient'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey<String>('recipe-preparation'),
                controller: _preparationController,
                decoration: const InputDecoration(
                  labelText: 'How to prepare',
                  alignLabelWithHint: true,
                ),
                minLines: 5,
                maxLines: 10,
                textCapitalization: TextCapitalization.sentences,
                validator: (String? value) =>
                    value == null || value.trim().isEmpty
                    ? 'Enter preparation instructions'
                    : null,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const ValueKey<String>('save-recipe'),
                onPressed: _submit,
                icon: const Icon(Icons.save_outlined),
                label: Text(_isEditing ? 'Save Changes' : 'Save Recipe'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Shows the selected recipe's ingredients and preparation instructions.
class RecipeDetailPage extends StatefulWidget {
  const RecipeDetailPage({
    super.key,
    required this.recipe,
    this.onRecipeChanged,
  });

  final RecipeData recipe;
  final ValueChanged<RecipeData>? onRecipeChanged;

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  final TextEditingController _ingredientController = TextEditingController();
  late List<String> _ingredients;
  late List<bool> _checkedIngredients;

  @override
  void initState() {
    super.initState();
    _ingredients = List<String>.of(widget.recipe.ingredients);
    _checkedIngredients = List<bool>.generate(
      _ingredients.length,
      (int index) => index < widget.recipe.checkedIngredients.length
          ? widget.recipe.checkedIngredients[index]
          : false,
      growable: true,
    );
  }

  @override
  void dispose() {
    _ingredientController.dispose();
    super.dispose();
  }

  void _notifyRecipeChanged() {
    widget.onRecipeChanged?.call(
      RecipeData(
        id: widget.recipe.id,
        name: widget.recipe.name,
        ingredients: List<String>.of(_ingredients),
        checkedIngredients: List<bool>.of(_checkedIngredients),
        preparation: widget.recipe.preparation,
      ),
    );
  }

  Future<void> _editIngredient(int index) async {
    final String? updatedIngredient = await editRecipeIngredient(
      context,
      ingredient: _ingredients[index],
      index: index,
    );

    if (updatedIngredient == null || !mounted) {
      return;
    }

    setState(() {
      _ingredients[index] = updatedIngredient;
    });
    _notifyRecipeChanged();
  }

  Future<void> _deleteIngredient(int index) async {
    final bool shouldDelete = await confirmDeleteRecipeIngredient(
      context,
      ingredient: _ingredients[index],
      index: index,
    );

    if (!shouldDelete || !mounted) {
      return;
    }

    setState(() {
      _ingredients.removeAt(index);
      _checkedIngredients.removeAt(index);
    });
    _notifyRecipeChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.recipe.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (_ingredients.isEmpty)
            const Text('Recipe details coming soon')
          else
            ...List<Widget>.generate(_ingredients.length, (int index) {
              final String ingredient = _ingredients[index];
              final bool isChecked = _checkedIngredients[index];
              return ListTile(
                key: ValueKey<String>('recipe-ingredient-$index'),
                contentPadding: EdgeInsets.zero,
                leading: Checkbox(
                  key: ValueKey<String>('recipe-ingredient-checkbox-$index'),
                  value: isChecked,
                  onChanged: (bool? value) {
                    setState(() {
                      _checkedIngredients[index] = value ?? false;
                    });
                    _notifyRecipeChanged();
                  },
                ),
                title: Text(
                  ingredient,
                  style: isChecked
                      ? const TextStyle(decoration: TextDecoration.lineThrough)
                      : null,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    IconButton(
                      key: ValueKey<String>('edit-recipe-ingredient-$index'),
                      tooltip: 'Edit ingredient',
                      onPressed: () => _editIngredient(index),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      key: ValueKey<String>('delete-recipe-ingredient-$index'),
                      tooltip: 'Delete ingredient',
                      onPressed: () => _deleteIngredient(index),
                      color: Theme.of(context).colorScheme.error,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  key: const ValueKey<String>('recipe-ingredient-input'),
                  controller: _ingredientController,
                  decoration: const InputDecoration(
                    hintText: 'Add an ingredient',
                    border: OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => addRecipeIngredient(
                    controller: _ingredientController,
                    ingredients: _ingredients,
                    checkedIngredients: _checkedIngredients,
                    onChanged: () {
                      setState(() {});
                      _notifyRecipeChanged();
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                key: const ValueKey<String>('add-recipe-ingredient'),
                onPressed: () => addRecipeIngredient(
                  controller: _ingredientController,
                  ingredients: _ingredients,
                  checkedIngredients: _checkedIngredients,
                  onChanged: () {
                    setState(() {});
                    _notifyRecipeChanged();
                  },
                ),
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Preparation', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(widget.recipe.preparation),
        ],
      ),
    );
  }
}

// Displays a recipe in a card and opens its detail page when selected.
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.index,
    required this.onEdit,
    required this.onDelete,
    required this.onRecipeChanged,
  });

  final RecipeData recipe;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<RecipeData> onRecipeChanged;

  @override
  Widget build(BuildContext context) {
    final String subtitle = recipe.ingredients.isEmpty
        ? 'No ingredients yet'
        : '${recipe.ingredients.length} ingredient${recipe.ingredients.length == 1 ? '' : 's'}';

    return Center(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => RecipeDetailPage(
                  recipe: recipe,
                  onRecipeChanged: onRecipeChanged,
                ),
              ),
            );
          },
          child: ListTile(
            leading: const Icon(Icons.restaurant_outlined),
            title: Text(recipe.name),
            subtitle: Text(subtitle),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  key: ValueKey<String>('edit-recipe-$index'),
                  tooltip: 'Edit recipe',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  key: ValueKey<String>('delete-recipe-$index'),
                  tooltip: 'Delete recipe',
                  onPressed: onDelete,
                  color: Theme.of(context).colorScheme.error,
                  icon: const Icon(Icons.delete_outline),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../recipes.dart';

Future<RecipeData?> openRecipeEditor(BuildContext context, RecipeData recipe) {
  return Navigator.of(context).push<RecipeData>(
    MaterialPageRoute<RecipeData>(
      builder: (BuildContext context) => NewRecipePage(initialRecipe: recipe),
    ),
  );
}

Future<String?> editRecipeIngredient(
  BuildContext context, {
  required String ingredient,
  required int index,
}) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) =>
        _EditRecipeIngredientDialog(ingredient: ingredient, index: index),
  );
}

class _EditRecipeIngredientDialog extends StatefulWidget {
  const _EditRecipeIngredientDialog({
    required this.ingredient,
    required this.index,
  });

  final String ingredient;
  final int index;

  @override
  State<_EditRecipeIngredientDialog> createState() =>
      _EditRecipeIngredientDialogState();
}

class _EditRecipeIngredientDialogState
    extends State<_EditRecipeIngredientDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.ingredient);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final String value = _controller.text.trim();
    if (value.isNotEmpty) {
      Navigator.of(context).pop(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit ingredient'),
      content: TextField(
        key: const ValueKey<String>('recipe-ingredient-edit-field'),
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Ingredient'),
        onSubmitted: (_) => _save(),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: ValueKey<String>('save-recipe-ingredient-${widget.index}'),
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

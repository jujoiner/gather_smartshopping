import 'package:flutter/material.dart';

import '../recipes.dart';

Future<void> confirmDeleteRecipe(
  BuildContext context, {
  required RecipeData recipe,
  required int index,
  required VoidCallback onDelete,
}) async {
  final bool? shouldDelete = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: const Text('Delete recipe?'),
      content: Text('Delete "${recipe.name}"?'),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: ValueKey<String>('confirm-delete-recipe-$index'),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (shouldDelete == true) {
    onDelete();
  }
}

Future<bool> confirmDeleteRecipeIngredient(
  BuildContext context, {
  required String ingredient,
  required int index,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: const Text('Delete ingredient?'),
          content: Text('Delete "$ingredient"?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              key: ValueKey<String>('confirm-delete-ingredient-$index'),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;
}

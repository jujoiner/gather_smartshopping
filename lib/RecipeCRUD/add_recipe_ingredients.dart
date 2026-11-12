import 'package:flutter/material.dart';

void addRecipeIngredient({
  required TextEditingController controller,
  required List<String> ingredients,
  required List<bool> checkedIngredients,
  required VoidCallback onChanged,
}) {
  final String ingredient = controller.text.trim();
  if (ingredient.isEmpty) {
    return;
  }

  ingredients.add(ingredient);
  checkedIngredients.add(false);
  controller.clear();
  onChanged();
}

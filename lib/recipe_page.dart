import 'package:flutter/material.dart';

import 'recipes.dart';

Future<RecipeData?> openRecipeEditor(BuildContext context, RecipeData recipe) {
  return Navigator.of(context).push<RecipeData>(
    MaterialPageRoute<RecipeData>(
      builder: (BuildContext context) => NewRecipePage(initialRecipe: recipe),
    ),
  );
}

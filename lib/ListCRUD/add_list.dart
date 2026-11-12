import 'package:flutter/material.dart';

import 'list_item.dart';

void addListItem({
  required TextEditingController itemController,
  required List<ShoppingListItem> items,
  required VoidCallback onChanged,
}) {
  final String name = itemController.text.trim();
  if (name.isEmpty) {
    return;
  }

  items.add(ShoppingListItem(name));
  itemController.clear();
  onChanged();
}

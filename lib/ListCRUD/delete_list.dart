import 'package:flutter/material.dart';

import 'list_item.dart';

Future<void> deleteListItem(
  BuildContext context, {
  required ShoppingListItem item,
  required int index,
  required VoidCallback onDelete,
}) async {
  final bool? shouldDelete = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: const Text('Delete item?'),
      content: Text('Delete "${item.name}"?'),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: ValueKey<String>('confirm-delete-item-$index'),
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

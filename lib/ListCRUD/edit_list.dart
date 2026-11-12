import 'package:flutter/material.dart';

import 'list_item.dart';

Future<void> editListItem(
  BuildContext context, {
  required ShoppingListItem item,
  required int index,
  required ValueChanged<String> onSave,
}) async {
  final String? updatedName = await showDialog<String>(
    context: context,
    builder: (BuildContext context) =>
        _EditListItemDialog(name: item.name, index: index),
  );

  if (updatedName != null) {
    onSave(updatedName);
  }
}

class _EditListItemDialog extends StatefulWidget {
  const _EditListItemDialog({required this.name, required this.index});

  final String name;
  final int index;

  @override
  State<_EditListItemDialog> createState() => _EditListItemDialogState();
}

class _EditListItemDialogState extends State<_EditListItemDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.name);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String value = _controller.text.trim();
    if (value.isNotEmpty) {
      Navigator.of(context).pop(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit item'),
      content: TextField(
        key: const ValueKey<String>('edit-item-field'),
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Item name'),
        onSubmitted: (_) => _submit(),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: ValueKey<String>('save-item-${widget.index}'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

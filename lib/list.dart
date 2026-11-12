import 'package:flutter/material.dart';

import 'ListCRUD/add_list.dart';
import 'ListCRUD/delete_list.dart';
import 'ListCRUD/edit_list.dart';
import 'ListCRUD/list_item.dart';

// A detail page that shows the items inside a shopping list and lets the user add, edit, or remove them.
class ShoppingListDetailPage extends StatefulWidget {
  const ShoppingListDetailPage({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  State<ShoppingListDetailPage> createState() => _ShoppingListDetailPageState();
}

class _ShoppingListDetailPageState extends State<ShoppingListDetailPage> {
  final TextEditingController _itemController = TextEditingController();
  final List<ShoppingListItem> _items = <ShoppingListItem>[];

  // Releases the text entry controller when the detail page is dismissed.
  @override
  void dispose() {
    _itemController.dispose();
    super.dispose();
  }

  // Builds the shopping list detail screen, including the header, item list, and add-item input row.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              widget.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: _items.isEmpty
                ? const Center(child: Text('No items yet'))
                : ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (BuildContext context, int index) {
                      final ShoppingListItem item = _items[index];
                      return ListTile(
                        key: ValueKey<ShoppingListItem>(item),
                        leading: Checkbox(
                          value: item.isChecked,
                          onChanged: (bool? value) {
                            setState(() {
                              item.isChecked = value ?? false;
                            });
                          },
                        ),
                        title: Text(
                          item.name,
                          style: item.isChecked
                              ? const TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                )
                              : null,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            IconButton(
                              key: ValueKey<String>('edit-item-$index'),
                              tooltip: 'Edit item',
                              onPressed: () => editListItem(
                                context,
                                item: item,
                                index: index,
                                onSave: (String updatedName) {
                                  if (!mounted) {
                                    return;
                                  }
                                  setState(() {
                                    item.name = updatedName;
                                  });
                                },
                              ),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              key: ValueKey<String>('delete-item-$index'),
                              tooltip: 'Delete item',
                              onPressed: () => deleteListItem(
                                context,
                                item: item,
                                index: index,
                                onDelete: () {
                                  if (!mounted) {
                                    return;
                                  }
                                  setState(() {
                                    _items.remove(item);
                                  });
                                },
                              ),
                              color: Theme.of(context).colorScheme.error,
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      key: const ValueKey<String>('list-item-input'),
                      controller: _itemController,
                      decoration: const InputDecoration(
                        hintText: 'Add an item',
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => addListItem(
                        itemController: _itemController,
                        items: _items,
                        onChanged: () => setState(() {}),
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    key: const ValueKey<String>('add-list-item'),
                    onPressed: () => addListItem(
                      itemController: _itemController,
                      items: _items,
                      onChanged: () => setState(() {}),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Add item'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

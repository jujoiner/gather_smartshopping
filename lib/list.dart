import 'package:flutter/material.dart';

import 'ListCRUD/delete_list.dart';
import 'ListCRUD/edit_list.dart';
import 'ListCRUD/list_item.dart';
import 'data/gather_data_store.dart';

class ShoppingListDetailPage extends StatefulWidget {
  const ShoppingListDetailPage({
    super.key,
    required this.shoppingList,
    required this.userId,
    required this.dataStore,
  });

  final ShoppingListData shoppingList;
  final String userId;
  final GatherDataStore dataStore;

  @override
  State<ShoppingListDetailPage> createState() => _ShoppingListDetailPageState();
}

class _ShoppingListDetailPageState extends State<ShoppingListDetailPage> {
  final TextEditingController _itemController = TextEditingController();

  @override
  void dispose() {
    _itemController.dispose();
    super.dispose();
  }

  void _showError(Object error) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not save your changes: $error')),
    );
  }

  Future<void> _addItem() async {
    try {
      final String name = _itemController.text.trim();
      if (name.isEmpty) {
        return;
      }
      await widget.dataStore.addListItem(
        widget.userId,
        widget.shoppingList.id,
        name,
      );
      _itemController.clear();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _updateItem(ShoppingListItem item, String name) async {
    try {
      await widget.dataStore.updateListItem(
        widget.userId,
        widget.shoppingList.id,
        ShoppingListItemData(
          id: item.id,
          name: name,
          isChecked: item.isChecked,
        ),
      );
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _setItemChecked(ShoppingListItem item, bool? checked) async {
    try {
      await widget.dataStore.updateListItem(
        widget.userId,
        widget.shoppingList.id,
        ShoppingListItemData(
          id: item.id,
          name: item.name,
          isChecked: checked ?? false,
        ),
      );
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _deleteItem(ShoppingListItem item, int index) async {
    final bool shouldDelete = await confirmDeleteListItem(
      context,
      item: item,
      index: index,
    );
    if (!shouldDelete || !mounted) {
      return;
    }
    try {
      await widget.dataStore.deleteListItem(
        widget.userId,
        widget.shoppingList.id,
        item.id,
      );
    } catch (error) {
      _showError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              widget.shoppingList.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              widget.shoppingList.subtitle,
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
            child: StreamBuilder<List<ShoppingListItemData>>(
              stream: widget.dataStore.watchListItems(
                widget.userId,
                widget.shoppingList.id,
              ),
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<List<ShoppingListItemData>> snapshot,
                  ) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text('Could not load items for this list.'),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final List<ShoppingListItemData> items =
                        snapshot.data ?? <ShoppingListItemData>[];
                    if (items.isEmpty) {
                      return const Center(child: Text('No items yet'));
                    }
                    return ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (BuildContext context, int index) {
                        final ShoppingListItemData storedItem = items[index];
                        final ShoppingListItem item = ShoppingListItem(
                          storedItem.name,
                          id: storedItem.id,
                          isChecked: storedItem.isChecked,
                        );
                        return ListTile(
                          key: ValueKey<String>(item.id),
                          leading: Checkbox(
                            value: item.isChecked,
                            onChanged: (bool? value) =>
                                _setItemChecked(item, value),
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
                                  onSave: (String updatedName) =>
                                      _updateItem(item, updatedName),
                                ),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                key: ValueKey<String>('delete-item-$index'),
                                tooltip: 'Delete item',
                                onPressed: () => _deleteItem(item, index),
                                color: Theme.of(context).colorScheme.error,
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        );
                      },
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
                      onSubmitted: (_) => _addItem(),
                    ),
                  ),
                  FilledButton.icon(
                    key: const ValueKey<String>('add-list-item'),
                    onPressed: _addItem,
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

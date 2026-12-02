import 'package:flutter/material.dart';

import 'data/gather_data_store.dart';
import 'list.dart';

class ListsPage extends StatefulWidget {
  const ListsPage({super.key, required this.userId, required this.dataStore});

  final String userId;
  final GatherDataStore dataStore;

  @override
  ListsPageState createState() => ListsPageState();
}

class ListsPageState extends State<ListsPage>
    with AutomaticKeepAliveClientMixin<ListsPage> {
  @override
  bool get wantKeepAlive => true;

  void _showError(Object error) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not save your changes: $error')),
    );
  }

  Future<void> newList() async {
    final ShoppingListData? shoppingList = await Navigator.of(context)
        .push<ShoppingListData>(
          MaterialPageRoute<ShoppingListData>(
            builder: (BuildContext context) => const NewShoppingListPage(),
          ),
        );

    if (shoppingList == null || !mounted || widget.userId.isEmpty) {
      return;
    }

    try {
      await widget.dataStore.createList(widget.userId, shoppingList);
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> editList(ShoppingListData list) async {
    final ShoppingListData? updatedList = await Navigator.of(context)
        .push<ShoppingListData>(
          MaterialPageRoute<ShoppingListData>(
            builder: (BuildContext context) =>
                NewShoppingListPage(initialList: list),
          ),
        );

    if (updatedList == null || !mounted || widget.userId.isEmpty) {
      return;
    }

    try {
      await widget.dataStore.updateList(
        widget.userId,
        updatedList.copyWith(id: list.id, items: list.items),
      );
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> deleteList(ShoppingListData list, int index) async {
    if (widget.userId.isEmpty) {
      return;
    }

    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Delete list?'),
        content: Text('Delete "${list.title}"?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: ValueKey<String>('confirm-delete-list-$index'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) {
      return;
    }

    try {
      await widget.dataStore.deleteList(widget.userId, list.id);
    } catch (error) {
      _showError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.userId.isEmpty) {
      return const SizedBox.shrink();
    }
    return StreamBuilder<List<ShoppingListData>>(
      key: ValueKey<String>(widget.userId),
      stream: widget.dataStore.watchLists(widget.userId),
      builder:
          (
            BuildContext context,
            AsyncSnapshot<List<ShoppingListData>> snapshot,
          ) {
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text('Could not load your shopping lists.'),
                    TextButton(
                      onPressed: () => setState(() {}),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final List<ShoppingListData> lists =
                snapshot.data ?? <ShoppingListData>[];
            return ListView.builder(
              itemCount: lists.length,
              itemBuilder: (BuildContext context, int index) {
                final ShoppingListData list = lists[index];
                return GatherShoppingList(
                  key: ValueKey<String>(list.id),
                  index: index,
                  shoppingList: list,
                  onEdit: () => editList(list),
                  onDelete: () => deleteList(list, index),
                  userId: widget.userId,
                  dataStore: widget.dataStore,
                );
              },
            );
          },
    );
  }
}

class NewShoppingListPage extends StatefulWidget {
  const NewShoppingListPage({super.key, this.initialList});

  final ShoppingListData? initialList;

  @override
  State<NewShoppingListPage> createState() => _NewShoppingListPageState();
}

class _NewShoppingListPageState extends State<NewShoppingListPage> {
  static const List<_ListIconOption> _iconOptions = <_ListIconOption>[
    _ListIconOption('grocery', 'Groceries', Icons.shopping_cart_outlined),
    _ListIconOption('dining', 'Dining', Icons.restaurant_outlined),
    _ListIconOption('home', 'Home', Icons.home_outlined),
    _ListIconOption('pets', 'Pets', Icons.pets_outlined),
    _ListIconOption('health', 'Health', Icons.medication_outlined),
    _ListIconOption('school', 'School', Icons.school_outlined),
    _ListIconOption('work', 'Work', Icons.work_outline),
    _ListIconOption('travel', 'Travel', Icons.flight_outlined),
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();
  late IconData _selectedIcon;

  bool get _isEditing => widget.initialList != null;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.initialList?.title ?? '';
    _subtitleController.text = widget.initialList?.subtitle ?? '';
    _selectedIcon = widget.initialList?.icon ?? Icons.shopping_cart_outlined;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      ShoppingListData(
        title: _titleController.text.trim(),
        subtitle: _subtitleController.text.trim(),
        icon: _selectedIcon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit List' : 'New List')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              TextFormField(
                key: const ValueKey<String>('list-title'),
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                textCapitalization: TextCapitalization.sentences,
                validator: (String? value) =>
                    value == null || value.trim().isEmpty
                    ? 'Enter a title'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey<String>('list-subtitle'),
                controller: _subtitleController,
                decoration: const InputDecoration(
                  labelText: 'Subtitle (optional)',
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 24),
              Text(
                'Choose an icon',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _iconOptions.map((_ListIconOption option) {
                  return ChoiceChip(
                    key: ValueKey<String>('list-icon-${option.key}'),
                    avatar: Icon(option.icon),
                    label: Text(option.label),
                    selected: _selectedIcon == option.icon,
                    onSelected: (bool selected) {
                      if (selected) {
                        setState(() {
                          _selectedIcon = option.icon;
                        });
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _submit,
                icon: Icon(_isEditing ? Icons.save : Icons.add),
                label: Text(_isEditing ? 'Save Changes' : 'Add List'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListIconOption {
  const _ListIconOption(this.key, this.label, this.icon);

  final String key;
  final String label;
  final IconData icon;
}

class GatherShoppingList extends StatelessWidget {
  const GatherShoppingList({
    super.key,
    required this.index,
    required this.shoppingList,
    required this.onEdit,
    required this.onDelete,
    required this.userId,
    required this.dataStore,
  });

  final int index;
  final ShoppingListData shoppingList;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String userId;
  final GatherDataStore dataStore;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => ShoppingListDetailPage(
                  shoppingList: shoppingList,
                  userId: userId,
                  dataStore: dataStore,
                ),
              ),
            );
          },
          child: ListTile(
            leading: Icon(shoppingList.icon),
            title: Text(shoppingList.title),
            subtitle: Text(shoppingList.subtitle),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  key: ValueKey<String>('edit-list-$index'),
                  tooltip: 'Edit list',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  key: ValueKey<String>('delete-list-$index'),
                  tooltip: 'Delete list',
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

import 'package:flutter/material.dart';

import 'list.dart';

class ShoppingListData {
  const ShoppingListData({
    required this.title,
    required this.subtitle,
    this.icon = Icons.shopping_cart_outlined,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}

class ListsPage extends StatefulWidget {
  const ListsPage({super.key});

  @override
  ListsPageState createState() => ListsPageState();
}

class ListsPageState extends State<ListsPage> {
  final List<ShoppingListData> _shoppingLists = <ShoppingListData>[];

  Future<void> newList() async {
    final ShoppingListData? shoppingList = await Navigator.of(context)
        .push<ShoppingListData>(
          MaterialPageRoute<ShoppingListData>(
            builder: (BuildContext context) => const NewShoppingListPage(),
          ),
        );

    if (shoppingList == null || !mounted) {
      return;
    }

    setState(() {
      _shoppingLists.add(shoppingList);
    });
  }

  Future<void> editList(int index) async {
    if (index < 0 || index >= _shoppingLists.length) {
      return;
    }

    final ShoppingListData? updatedList = await Navigator.of(context)
        .push<ShoppingListData>(
          MaterialPageRoute<ShoppingListData>(
            builder: (BuildContext context) =>
                NewShoppingListPage(initialList: _shoppingLists[index]),
          ),
        );

    if (updatedList == null || !mounted || index >= _shoppingLists.length) {
      return;
    }

    setState(() {
      _shoppingLists[index] = updatedList;
    });
  }

  Future<void> deleteList(int index) async {
    if (index < 0 || index >= _shoppingLists.length) {
      return;
    }

    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Delete list?'),
        content: Text('Delete "${_shoppingLists[index].title}"?'),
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

    if (shouldDelete != true || !mounted || index >= _shoppingLists.length) {
      return;
    }

    setState(() {
      _shoppingLists.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _shoppingLists.length,
      itemBuilder: (BuildContext context, int index) {
        return GatherShoppingList(
          key: ValueKey<int>(index),
          index: index,
          shoppingList: _shoppingLists[index],
          onEdit: () => editList(index),
          onDelete: () => deleteList(index),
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
                decoration: const InputDecoration(labelText: 'Subtitle'),
                textCapitalization: TextCapitalization.sentences,
                validator: (String? value) =>
                    value == null || value.trim().isEmpty
                    ? 'Enter a subtitle'
                    : null,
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
  });

  final int index;
  final ShoppingListData shoppingList;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            InkWell(
              onTap: () {
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => ShoppingListDetailPage(
                      title: shoppingList.title,
                      subtitle: shoppingList.subtitle,
                    ),
                  ),
                );
              },
              child: ListTile(
                leading: Icon(shoppingList.icon),
                title: Text(shoppingList.title),
                subtitle: Text(shoppingList.subtitle),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 8, bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton.icon(
                    key: ValueKey<String>('edit-list-$index'),
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                  TextButton.icon(
                    key: ValueKey<String>('delete-list-$index'),
                    onPressed: onDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

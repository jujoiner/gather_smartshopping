import 'package:flutter/material.dart';

import 'RecipeCRUD/delete_recipe.dart';
import 'list_page.dart';
import 'recipe_page.dart';
import 'recipes.dart';

export 'list_page.dart' show GatherShoppingList;

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(colorSchemeSeed: const Color.fromARGB(255, 95, 255, 0)),
      home: const GatherAppBar(),
    );
  }
}

class GatherAppBar extends StatefulWidget {
  const GatherAppBar({super.key});

  @override
  State<GatherAppBar> createState() => _GatherAppBarState();
}

class _GatherAppBarState extends State<GatherAppBar>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final GlobalKey<ListsPageState> _listsPageKey = GlobalKey<ListsPageState>();
  final List<RecipeData> _recipes = <RecipeData>[
    const RecipeData(
      name: 'Recipe 1',
      ingredients: <String>[],
      preparation: '',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_handleTabChange);
  }

  void _handleTabChange() {
    setState(() {});
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_handleTabChange)
      ..dispose();
    super.dispose();
  }

  Future<void> newRecipe() async {
    final RecipeData? recipe = await Navigator.of(context).push<RecipeData>(
      MaterialPageRoute<RecipeData>(
        builder: (BuildContext context) => const NewRecipePage(),
      ),
    );

    if (recipe == null || !mounted) {
      return;
    }

    setState(() {
      _recipes.add(recipe);
    });
  }

  Future<void> editRecipe(int index) async {
    if (index < 0 || index >= _recipes.length) {
      return;
    }

    final RecipeData? updatedRecipe = await openRecipeEditor(
      context,
      _recipes[index],
    );

    if (updatedRecipe == null || !mounted || index >= _recipes.length) {
      return;
    }

    setState(() {
      _recipes[index] = updatedRecipe;
    });
  }

  Future<void> deleteRecipe(int index) async {
    if (index < 0 || index >= _recipes.length) {
      return;
    }

    final RecipeData recipe = _recipes[index];
    await confirmDeleteRecipe(
      context,
      recipe: recipe,
      index: index,
      onDelete: () {
        if (!mounted || index >= _recipes.length) {
          return;
        }
        setState(() {
          _recipes.removeAt(index);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final Color oddItemColor = colorScheme.primary.withValues(alpha: 0.05);
    final Color evenItemColor = colorScheme.primary.withValues(alpha: 0.15);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gather'),
        actions: <Widget>[
          if (_tabController.index == 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ElevatedButton(
                onPressed: () => _listsPageKey.currentState?.newList(),
                child: const Text('New List'),
              ),
            ),
          if (_tabController.index == 1)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ElevatedButton(
                onPressed: newRecipe,
                child: const Text('New Recipe'),
              ),
            ),
        ],
        notificationPredicate: (ScrollNotification notification) {
          return notification.depth == 1;
        },
        scrolledUnderElevation: 4.0,
        shadowColor: Theme.of(context).shadowColor,
        bottom: TabBar(
          controller: _tabController,
          tabs: <Widget>[
            Tab(icon: const Icon(Icons.shopping_cart), text: 'Lists'),
            Tab(icon: const Icon(Icons.restaurant), text: 'Recipes'),
            Tab(icon: const Icon(Icons.settings), text: 'Settings'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: <Widget>[
          ListsPage(key: _listsPageKey),
          ListView.builder(
            itemCount: _recipes.length,
            itemBuilder: (BuildContext context, int index) {
              return RecipeCard(
                recipe: _recipes[index],
                index: index,
                onEdit: () => editRecipe(index),
                onDelete: () => deleteRecipe(index),
                onRecipeChanged: (RecipeData updatedRecipe) {
                  if (index >= _recipes.length) {
                    return;
                  }
                  setState(() {
                    _recipes[index] = updatedRecipe;
                  });
                },
              );
            },
          ),
          ListView.builder(
            itemCount: 5,
            itemBuilder: (BuildContext context, int index) {
              return ListTile(
                tileColor: index.isOdd ? oddItemColor : evenItemColor,
                title: Text('titles[2] $index'),
              );
            },
          ),
        ],
      ),
    );
  }
}

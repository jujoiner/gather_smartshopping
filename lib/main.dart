import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'AuthCRUD/auth_service.dart';
import 'RecipeCRUD/delete_recipe.dart';
import 'list_page.dart';
import 'profile_page.dart';
import 'recipe_page.dart';
import 'recipes.dart';

export 'list_page.dart' show GatherShoppingList;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.authService});

  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(colorSchemeSeed: const Color.fromARGB(255, 95, 255, 0)),
      home: GatherAppBar(authService: authService),
    );
  }
}

class GatherAppBar extends StatefulWidget {
  const GatherAppBar({super.key, this.authService});

  final AuthService? authService;

  @override
  State<GatherAppBar> createState() => _GatherAppBarState();
}

class _GatherAppBarState extends State<GatherAppBar>
    with SingleTickerProviderStateMixin {
  static const int _profileTabIndex = 2;

  late final TabController _tabController;
  late final AuthService _authService;
  late final StreamSubscription<AuthUser?> _authSubscription;
  final GlobalKey<ListsPageState> _listsPageKey = GlobalKey<ListsPageState>();
  bool _isSignedIn = false;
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
    _authService = widget.authService ?? FirebaseAuthService();
    _tabController = TabController(
      length: 3,
      initialIndex: _profileTabIndex,
      vsync: this,
    )..addListener(_handleTabChange);
    _authSubscription = _authService.authStateChanges.listen(
      _handleAuthStateChange,
      onError: _handleAuthStateError,
    );
  }

  void _handleAuthStateChange(AuthUser? user) {
    if (!mounted) {
      return;
    }

    final bool isSignedIn = user != null;
    if (!isSignedIn && _tabController.index != _profileTabIndex) {
      _tabController.animateTo(_profileTabIndex);
    }
    if (_isSignedIn != isSignedIn) {
      setState(() {
        _isSignedIn = isSignedIn;
      });
    }
  }

  void _handleAuthStateError(Object error, StackTrace stackTrace) {
    if (!mounted) {
      return;
    }

    if (_tabController.index != _profileTabIndex) {
      _tabController.animateTo(_profileTabIndex);
    }
    if (_isSignedIn) {
      setState(() {
        _isSignedIn = false;
      });
    }
  }

  void _handleTabChange() {
    setState(() {});
  }

  @override
  void dispose() {
    unawaited(_authSubscription.cancel());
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gather'),
        actions: <Widget>[
          if (_isSignedIn && _tabController.index == 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ElevatedButton(
                onPressed: () => _listsPageKey.currentState?.newList(),
                child: const Text('New List'),
              ),
            ),
          if (_isSignedIn && _tabController.index == 1)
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
          onTap: (int index) {
            if (!_isSignedIn && index != _profileTabIndex) {
              _tabController.animateTo(_profileTabIndex);
            }
          },
          tabs: <Widget>[
            Tab(
              icon: Icon(
                _isSignedIn ? Icons.shopping_cart : Icons.lock_outline,
              ),
              text: 'Lists',
            ),
            Tab(
              icon: Icon(_isSignedIn ? Icons.restaurant : Icons.lock_outline),
              text: 'Recipes',
            ),
            Tab(icon: const Icon(Icons.person_outline), text: 'Profile'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: _isSignedIn ? null : const NeverScrollableScrollPhysics(),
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
          ProfilePage(authService: _authService),
        ],
      ),
    );
  }
}
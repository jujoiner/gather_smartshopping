import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'AuthCRUD/auth_service.dart';
import 'RecipeCRUD/delete_recipe.dart';
import 'data/gather_data_store.dart';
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
  const MainApp({super.key, this.authService, this.dataStore});

  final AuthService? authService;
  final GatherDataStore? dataStore;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(colorSchemeSeed: const Color.fromARGB(255, 95, 255, 0)),
      home: GatherAppBar(authService: authService, dataStore: dataStore),
    );
  }
}

class GatherAppBar extends StatefulWidget {
  const GatherAppBar({super.key, this.authService, this.dataStore});

  final AuthService? authService;
  final GatherDataStore? dataStore;

  @override
  State<GatherAppBar> createState() => _GatherAppBarState();
}

class _GatherAppBarState extends State<GatherAppBar>
    with SingleTickerProviderStateMixin {
  static const int _profileTabIndex = 2;

  late final TabController _tabController;
  late final AuthService _authService;
  late final GatherDataStore _dataStore;
  late final StreamSubscription<AuthUser?> _authSubscription;
  final GlobalKey<ListsPageState> _listsPageKey = GlobalKey<ListsPageState>();
  bool _isSignedIn = false;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? FirebaseAuthService();
    _dataStore = widget.dataStore ?? FirestoreGatherDataStore();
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
    if (_isSignedIn != isSignedIn || _userId != user?.uid) {
      setState(() {
        _isSignedIn = isSignedIn;
        _userId = user?.uid;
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
        _userId = null;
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
    if (_userId == null) {
      return;
    }
    final RecipeData? recipe = await Navigator.of(context).push<RecipeData>(
      MaterialPageRoute<RecipeData>(
        builder: (BuildContext context) => const NewRecipePage(),
      ),
    );

    if (recipe == null || !mounted) {
      return;
    }

    try {
      await _dataStore.createRecipe(_userId!, recipe);
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> editRecipe(RecipeData recipe) async {
    final RecipeData? updatedRecipe = await openRecipeEditor(context, recipe);

    if (updatedRecipe == null || !mounted || _userId == null) {
      return;
    }

    try {
      await _dataStore.updateRecipe(
        _userId!,
        updatedRecipe.copyWith(id: recipe.id),
      );
    } catch (error) {
      _showError(error);
    }
  }

  void _showError(Object error) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not save your changes: $error')),
    );
  }

  Future<void> deleteRecipe(RecipeData recipe, int index) async {
    if (_userId == null) {
      return;
    }
    await confirmDeleteRecipe(
      context,
      recipe: recipe,
      index: index,
      onDelete: () {
        if (!mounted || _userId == null) {
          return;
        }
        _dataStore.deleteRecipe(_userId!, recipe.id).catchError(_showError);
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
          ListsPage(
            key: _listsPageKey,
            userId: _userId ?? '',
            dataStore: _dataStore,
          ),
          _userId == null
              ? const SizedBox.shrink()
              : StreamBuilder<List<RecipeData>>(
                  key: ValueKey<String>(_userId!),
                  stream: _dataStore.watchRecipes(_userId!),
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<List<RecipeData>> snapshot,
                      ) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Text('Could not load your recipes.'),
                                TextButton(
                                  onPressed: () => setState(() {}),
                                  child: const Text('Try again'),
                                ),
                              ],
                            ),
                          );
                        }
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final List<RecipeData> recipes =
                            snapshot.data ?? <RecipeData>[];
                        return ListView.builder(
                          itemCount: recipes.length,
                          itemBuilder: (BuildContext context, int index) {
                            final RecipeData recipe = recipes[index];
                            return RecipeCard(
                              key: ValueKey<String>(recipe.id),
                              recipe: recipe,
                              index: index,
                              onEdit: () => editRecipe(recipe),
                              onDelete: () => deleteRecipe(recipe, index),
                              onRecipeChanged: (RecipeData updatedRecipe) {
                                if (_userId == null) {
                                  return;
                                }
                                _dataStore
                                    .updateRecipe(
                                      _userId!,
                                      updatedRecipe.copyWith(id: recipe.id),
                                    )
                                    .catchError(_showError);
                              },
                            );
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

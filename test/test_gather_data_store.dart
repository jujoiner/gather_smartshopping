import 'dart:async';

import 'package:gather_smartshopping/data/gather_data_store.dart';

class TestGatherDataStore implements GatherDataStore {
  TestGatherDataStore() {
    _lists['test-user'] = <ShoppingListData>[
      const ShoppingListData(
        id: 'list-1',
        title: 'The Enchanted Nightingale',
        subtitle: 'Music by Julie Gable. Lyrics by Sidney Stein.',
      ),
    ];
    _recipes['test-user'] = <RecipeData>[
      const RecipeData(
        id: 'recipe-1',
        name: 'Recipe 1',
        ingredients: <String>[],
        preparation: '',
      ),
    ];
  }

  final Map<String, List<ShoppingListData>> _lists =
      <String, List<ShoppingListData>>{};
  final Map<String, List<RecipeData>> _recipes = <String, List<RecipeData>>{};
  final Map<String, StreamController<List<ShoppingListData>>> _listStreams =
      <String, StreamController<List<ShoppingListData>>>{};
  final Map<String, StreamController<List<RecipeData>>> _recipeStreams =
      <String, StreamController<List<RecipeData>>>{};
  int _nextId = 0;

  StreamController<List<ShoppingListData>> _listController(String userId) =>
      _listStreams.putIfAbsent(
        userId,
        () => StreamController<List<ShoppingListData>>.broadcast(),
      );

  StreamController<List<RecipeData>> _recipeController(String userId) =>
      _recipeStreams.putIfAbsent(
        userId,
        () => StreamController<List<RecipeData>>.broadcast(),
      );

  void _emitLists(String userId) =>
      _listController(userId).add(List<ShoppingListData>.of(_lists[userId]!));

  void _emitRecipes(String userId) =>
      _recipeController(userId).add(List<RecipeData>.of(_recipes[userId]!));

  @override
  Stream<List<ShoppingListData>> watchLists(String userId) async* {
    _lists.putIfAbsent(userId, () => <ShoppingListData>[]);
    yield List<ShoppingListData>.of(_lists[userId]!);
    yield* _listController(userId).stream;
  }

  @override
  Future<String> createList(String userId, ShoppingListData list) async {
    final String id = 'list-${_nextId++}';
    _lists.putIfAbsent(userId, () => <ShoppingListData>[]);
    _lists[userId]!.add(list.copyWith(id: id));
    _emitLists(userId);
    return id;
  }

  @override
  Future<void> updateList(String userId, ShoppingListData list) async {
    final List<ShoppingListData> lists = _lists[userId]!;
    final int index = lists.indexWhere(
      (ShoppingListData item) => item.id == list.id,
    );
    lists[index] = list;
    _emitLists(userId);
  }

  @override
  Future<void> deleteList(String userId, String listId) async {
    _lists[userId]!.removeWhere((ShoppingListData list) => list.id == listId);
    _emitLists(userId);
  }

  @override
  Stream<List<ShoppingListItemData>> watchListItems(
    String userId,
    String listId,
  ) => watchLists(userId).map((List<ShoppingListData> lists) {
    return lists.firstWhere((ShoppingListData list) => list.id == listId).items;
  });

  @override
  Future<String> addListItem(String userId, String listId, String name) async {
    final List<ShoppingListData> lists = _lists[userId]!;
    final int index = lists.indexWhere(
      (ShoppingListData list) => list.id == listId,
    );
    final ShoppingListData list = lists[index];
    final String itemId = 'item-${_nextId++}';
    lists[index] = list.copyWith(
      items: <ShoppingListItemData>[
        ...list.items,
        ShoppingListItemData(id: itemId, name: name),
      ],
    );
    _emitLists(userId);
    return itemId;
  }

  @override
  Future<void> updateListItem(
    String userId,
    String listId,
    ShoppingListItemData item,
  ) async {
    final List<ShoppingListData> lists = _lists[userId]!;
    final int index = lists.indexWhere(
      (ShoppingListData list) => list.id == listId,
    );
    final ShoppingListData list = lists[index];
    lists[index] = list.copyWith(
      items: list.items
          .map(
            (ShoppingListItemData current) =>
                current.id == item.id ? item : current,
          )
          .toList(),
    );
    _emitLists(userId);
  }

  @override
  Future<void> deleteListItem(
    String userId,
    String listId,
    String itemId,
  ) async {
    final List<ShoppingListData> lists = _lists[userId]!;
    final int index = lists.indexWhere(
      (ShoppingListData list) => list.id == listId,
    );
    final ShoppingListData list = lists[index];
    lists[index] = list.copyWith(
      items: list.items
          .where((ShoppingListItemData item) => item.id != itemId)
          .toList(),
    );
    _emitLists(userId);
  }

  @override
  Stream<List<RecipeData>> watchRecipes(String userId) async* {
    _recipes.putIfAbsent(userId, () => <RecipeData>[]);
    yield List<RecipeData>.of(_recipes[userId]!);
    yield* _recipeController(userId).stream;
  }

  @override
  Future<String> createRecipe(String userId, RecipeData recipe) async {
    final String id = 'recipe-${_nextId++}';
    _recipes.putIfAbsent(userId, () => <RecipeData>[]);
    _recipes[userId]!.add(recipe.copyWith(id: id));
    _emitRecipes(userId);
    return id;
  }

  @override
  Future<void> updateRecipe(String userId, RecipeData recipe) async {
    final List<RecipeData> recipes = _recipes[userId]!;
    final int index = recipes.indexWhere(
      (RecipeData item) => item.id == recipe.id,
    );
    recipes[index] = recipe;
    _emitRecipes(userId);
  }

  @override
  Future<void> deleteRecipe(String userId, String recipeId) async {
    _recipes[userId]!.removeWhere((RecipeData recipe) => recipe.id == recipeId);
    _emitRecipes(userId);
  }
}

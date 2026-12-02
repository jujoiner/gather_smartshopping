import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ShoppingListItemData {
  const ShoppingListItemData({
    required this.id,
    required this.name,
    this.isChecked = false,
  });

  final String id;
  final String name;
  final bool isChecked;
}

class ShoppingListData {
  const ShoppingListData({
    this.id = '',
    required this.title,
    required this.subtitle,
    this.icon = Icons.shopping_cart_outlined,
    this.items = const <ShoppingListItemData>[],
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<ShoppingListItemData> items;

  ShoppingListData copyWith({
    String? id,
    String? title,
    String? subtitle,
    IconData? icon,
    List<ShoppingListItemData>? items,
  }) {
    return ShoppingListData(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      icon: icon ?? this.icon,
      items: items ?? this.items,
    );
  }
}

class RecipeData {
  const RecipeData({
    this.id = '',
    required this.name,
    required this.ingredients,
    required this.preparation,
    this.checkedIngredients = const <bool>[],
  });

  final String id;
  final String name;
  final List<String> ingredients;
  final String preparation;
  final List<bool> checkedIngredients;

  RecipeData copyWith({
    String? id,
    String? name,
    List<String>? ingredients,
    String? preparation,
    List<bool>? checkedIngredients,
  }) {
    return RecipeData(
      id: id ?? this.id,
      name: name ?? this.name,
      ingredients: ingredients ?? this.ingredients,
      preparation: preparation ?? this.preparation,
      checkedIngredients: checkedIngredients ?? this.checkedIngredients,
    );
  }
}

abstract interface class GatherDataStore {
  Stream<List<ShoppingListData>> watchLists(String userId);
  Future<String> createList(String userId, ShoppingListData list);
  Future<void> updateList(String userId, ShoppingListData list);
  Future<void> deleteList(String userId, String listId);
  Stream<List<ShoppingListItemData>> watchListItems(
    String userId,
    String listId,
  );
  Future<String> addListItem(String userId, String listId, String name);
  Future<void> updateListItem(
    String userId,
    String listId,
    ShoppingListItemData item,
  );
  Future<void> deleteListItem(String userId, String listId, String itemId);
  Stream<List<RecipeData>> watchRecipes(String userId);
  Future<String> createRecipe(String userId, RecipeData recipe);
  Future<void> updateRecipe(String userId, RecipeData recipe);
  Future<void> deleteRecipe(String userId, String recipeId);
}

class FirestoreGatherDataStore implements GatherDataStore {
  FirestoreGatherDataStore({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _lists(String userId) =>
      _firestore.collection('users').doc(userId).collection('lists');

  CollectionReference<Map<String, dynamic>> _recipes(String userId) =>
      _firestore.collection('users').doc(userId).collection('recipes');

  @override
  Stream<List<ShoppingListData>> watchLists(String userId) => _lists(userId)
      .orderBy('createdAt')
      .snapshots()
      .map(
        (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> document) =>
                  _listFromDocument(document),
            )
            .toList(),
      );

  @override
  Future<String> createList(String userId, ShoppingListData list) async {
    final DocumentReference<Map<String, dynamic>> reference = _lists(
      userId,
    ).doc();
    await reference.set(<String, dynamic>{
      ..._listToMap(list),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return reference.id;
  }

  @override
  Future<void> updateList(String userId, ShoppingListData list) =>
      _lists(userId).doc(list.id).update(<String, dynamic>{
        'title': list.title,
        'subtitle': list.subtitle,
        'iconCodePoint': list.icon.codePoint,
      });

  @override
  Future<void> deleteList(String userId, String listId) =>
      _lists(userId).doc(listId).delete();

  @override
  Stream<List<ShoppingListItemData>> watchListItems(
    String userId,
    String listId,
  ) => _lists(userId)
      .doc(listId)
      .snapshots()
      .map(
        (DocumentSnapshot<Map<String, dynamic>> snapshot) =>
            _itemsFromValue(snapshot.data()?['items']),
      );

  @override
  Future<String> addListItem(String userId, String listId, String name) async {
    final DocumentReference<Map<String, dynamic>> reference = _lists(
      userId,
    ).doc(listId);
    final String itemId = reference.collection('itemIds').doc().id;
    await _firestore.runTransaction<void>((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await transaction
          .get(reference);
      final List<ShoppingListItemData> items = _itemsFromValue(
        snapshot.data()?['items'],
      );
      transaction.update(reference, <String, dynamic>{
        'items': <Map<String, dynamic>>[
          ...items.map(_itemToMap),
          _itemToMap(
            ShoppingListItemData(id: itemId, name: name, isChecked: false),
          ),
        ],
      });
    });
    return itemId;
  }

  @override
  Future<void> updateListItem(
    String userId,
    String listId,
    ShoppingListItemData item,
  ) {
    final DocumentReference<Map<String, dynamic>> reference = _lists(
      userId,
    ).doc(listId);
    return _firestore.runTransaction<void>((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await transaction
          .get(reference);
      final List<ShoppingListItemData> items = _itemsFromValue(
        snapshot.data()?['items'],
      );
      final int index = items.indexWhere(
        (ShoppingListItemData current) => current.id == item.id,
      );
      if (index < 0) {
        throw StateError('Shopping list item no longer exists.');
      }
      items[index] = item;
      transaction.update(reference, <String, dynamic>{
        'items': items.map(_itemToMap).toList(),
      });
    });
  }

  @override
  Future<void> deleteListItem(String userId, String listId, String itemId) {
    final DocumentReference<Map<String, dynamic>> reference = _lists(
      userId,
    ).doc(listId);
    return _firestore.runTransaction<void>((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await transaction
          .get(reference);
      final List<ShoppingListItemData> items = _itemsFromValue(
        snapshot.data()?['items'],
      );
      items.removeWhere((ShoppingListItemData item) => item.id == itemId);
      transaction.update(reference, <String, dynamic>{
        'items': items.map(_itemToMap).toList(),
      });
    });
  }

  @override
  Stream<List<RecipeData>> watchRecipes(String userId) => _recipes(userId)
      .orderBy('createdAt')
      .snapshots()
      .map(
        (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> document) =>
                  _recipeFromDocument(document),
            )
            .toList(),
      );

  @override
  Future<String> createRecipe(String userId, RecipeData recipe) async {
    final DocumentReference<Map<String, dynamic>> reference = _recipes(
      userId,
    ).doc();
    await reference.set(<String, dynamic>{
      ..._recipeToMap(recipe),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return reference.id;
  }

  @override
  Future<void> updateRecipe(String userId, RecipeData recipe) =>
      _recipes(userId).doc(recipe.id).update(_recipeToMap(recipe));

  @override
  Future<void> deleteRecipe(String userId, String recipeId) =>
      _recipes(userId).doc(recipeId).delete();

  ShoppingListData _listFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final Map<String, dynamic> data = document.data();
    return ShoppingListData(
      id: document.id,
      title: data['title'] as String? ?? '',
      subtitle: data['subtitle'] as String? ?? '',
      icon: IconData(
        data['iconCodePoint'] as int? ?? Icons.shopping_cart_outlined.codePoint,
        fontFamily: 'MaterialIcons',
      ),
      items: _itemsFromValue(data['items']),
    );
  }

  Map<String, dynamic> _listToMap(ShoppingListData list) => <String, dynamic>{
    'title': list.title,
    'subtitle': list.subtitle,
    'iconCodePoint': list.icon.codePoint,
    'items': list.items.map(_itemToMap).toList(),
  };

  List<ShoppingListItemData> _itemsFromValue(Object? value) {
    if (value is! List) {
      return <ShoppingListItemData>[];
    }
    return value
        .whereType<Map>()
        .map(
          (Map<dynamic, dynamic> item) => ShoppingListItemData(
            id: item['id'] as String? ?? '',
            name: item['name'] as String? ?? '',
            isChecked: item['isChecked'] as bool? ?? false,
          ),
        )
        .toList();
  }

  Map<String, dynamic> _itemToMap(ShoppingListItemData item) =>
      <String, dynamic>{
        'id': item.id,
        'name': item.name,
        'isChecked': item.isChecked,
      };

  RecipeData _recipeFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final Map<String, dynamic> data = document.data();
    final List<dynamic> rawIngredients =
        data['ingredients'] as List<dynamic>? ?? <dynamic>[];
    final List<Map<String, dynamic>> ingredients = rawIngredients
        .whereType<Map>()
        .map((Map<dynamic, dynamic> item) => Map<String, dynamic>.from(item))
        .toList();
    return RecipeData(
      id: document.id,
      name: data['name'] as String? ?? '',
      ingredients: ingredients
          .map((Map<String, dynamic> item) => item['name'] as String? ?? '')
          .toList(),
      checkedIngredients: ingredients
          .map(
            (Map<String, dynamic> item) => item['isChecked'] as bool? ?? false,
          )
          .toList(),
      preparation: data['preparation'] as String? ?? '',
    );
  }

  Map<String, dynamic> _recipeToMap(RecipeData recipe) => <String, dynamic>{
    'name': recipe.name,
    'ingredients': <Map<String, dynamic>>[
      for (int index = 0; index < recipe.ingredients.length; index++)
        <String, dynamic>{
          'name': recipe.ingredients[index],
          'isChecked':
              index < recipe.checkedIngredients.length &&
              recipe.checkedIngredients[index],
        },
    ],
    'preparation': recipe.preparation,
  };
}

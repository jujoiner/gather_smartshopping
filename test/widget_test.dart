// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gather_smartshopping/AuthCRUD/auth_service.dart';
import 'package:gather_smartshopping/main.dart';
import 'package:gather_smartshopping/recipes.dart';

import 'test_gather_data_store.dart';

class _SignedInAuthService implements AuthService {
  @override
  Stream<AuthUser?> get authStateChanges => Stream<AuthUser?>.value(
    const AuthUser(email: 'test@example.com', uid: 'test-user'),
  );

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signUp({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}
}

Future<void> pumpSignedInApp(WidgetTester tester) async {
  await tester.pumpWidget(
    MainApp(
      authService: _SignedInAuthService(),
      dataStore: TestGatherDataStore(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Lists'));
  await tester.pumpAndSettle();
}

Future<void> addShoppingList(
  WidgetTester tester, {
  required String title,
  required String subtitle,
}) async {
  await tester.tap(find.text('New List'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const ValueKey<String>('list-title')),
    title,
  );
  await tester.enterText(
    find.byKey(const ValueKey<String>('list-subtitle')),
    subtitle,
  );
  await tester.tap(find.text('Add List'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('New List creates a card from the entered details', (
    WidgetTester tester,
  ) async {
    await pumpSignedInApp(tester);

    expect(find.byType(GatherShoppingList), findsOneWidget);
    expect(find.text('New List'), findsOneWidget);

    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    expect(find.text('New Recipe'), findsOneWidget);

    await tester.tap(find.text('Lists'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New List'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('list-title')),
      'Groceries',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('list-subtitle')),
      'Weekly essentials',
    );
    await tester.tap(find.byKey(const ValueKey<String>('list-icon-dining')));
    await tester.tap(find.text('Add List'));
    await tester.pumpAndSettle();

    expect(find.byType(GatherShoppingList), findsNWidgets(2));
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Weekly essentials'), findsOneWidget);
    expect(find.byIcon(Icons.restaurant_outlined), findsOneWidget);
  });

  testWidgets('New List can be created without a subtitle', (
    WidgetTester tester,
  ) async {
    await pumpSignedInApp(tester);
    await tester.tap(find.text('New List'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('list-title')),
      'Quick list',
    );
    await tester.tap(find.text('Add List'));
    await tester.pumpAndSettle();

    expect(find.text('Quick list'), findsOneWidget);
    expect(find.text('Enter a subtitle'), findsNothing);
  });

  testWidgets('Shopping lists remain after switching tabs', (
    WidgetTester tester,
  ) async {
    await pumpSignedInApp(tester);
    await addShoppingList(
      tester,
      title: 'Groceries',
      subtitle: 'Weekly essentials',
    );

    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lists'));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Weekly essentials'), findsOneWidget);
  });

  testWidgets('New Recipe creates a recipe from the Recipes screen', (
    WidgetTester tester,
  ) async {
    await pumpSignedInApp(tester);
    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();

    expect(find.text('New Recipe'), findsOneWidget);
    await tester.tap(find.text('New Recipe'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-name')),
      'Tomato soup',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-ingredients')),
      'Tomatoes\nOnion\nStock',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-preparation')),
      'Simmer everything until soft, then blend.',
    );
    await tester.tap(find.byKey(const ValueKey<String>('save-recipe')));
    await tester.pumpAndSettle();

    expect(find.text('Tomato soup'), findsOneWidget);
    await tester.tap(find.text('Tomato soup'));
    await tester.pumpAndSettle();
    expect(find.text('Tomatoes'), findsOneWidget);
    expect(find.text('Onion'), findsOneWidget);
    expect(find.text('Stock'), findsOneWidget);
    final Checkbox tomatoesCheckbox = tester.widget<Checkbox>(
      find.byKey(const ValueKey<String>('recipe-ingredient-checkbox-0')),
    );
    expect(tomatoesCheckbox.value, isFalse);
    await tester.tap(
      find.byKey(const ValueKey<String>('recipe-ingredient-checkbox-0')),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Checkbox>(
            find.byKey(const ValueKey<String>('recipe-ingredient-checkbox-0')),
          )
          .value,
      isTrue,
    );
    expect(
      (tester.widget<Text>(find.text('Tomatoes')).style?.decoration),
      TextDecoration.lineThrough,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomato soup'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Checkbox>(
            find.byKey(const ValueKey<String>('recipe-ingredient-checkbox-0')),
          )
          .value,
      isTrue,
    );
    expect(
      find.text('Simmer everything until soft, then blend.'),
      findsOneWidget,
    );
  });

  testWidgets('Recipe card edits the selected recipe', (
    WidgetTester tester,
  ) async {
    await pumpSignedInApp(tester);
    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Recipe'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-name')),
      'Tomato soup',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-ingredients')),
      'Tomatoes\nOnion',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-preparation')),
      'Simmer and blend.',
    );
    await tester.tap(find.byKey(const ValueKey<String>('save-recipe')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('edit-recipe-1')));
    await tester.pumpAndSettle();
    expect(find.text('Edit Recipe'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-name')),
      'Roasted tomato soup',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-ingredients')),
      'Tomatoes\nGarlic\nOnion',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-preparation')),
      'Roast, simmer, and blend.',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Roasted tomato soup'), findsOneWidget);
    expect(find.text('Tomato soup'), findsNothing);
    expect(find.text('3 ingredients'), findsOneWidget);
  });

  testWidgets(
    'Recipe card deletes only the selected recipe after confirmation',
    (WidgetTester tester) async {
      await pumpSignedInApp(tester);
      await tester.tap(find.text('Recipes'));
      await tester.pumpAndSettle();

      expect(find.text('Recipe 1'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('delete-recipe-0')));
      await tester.pumpAndSettle();
      expect(find.text('Delete recipe?'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('confirm-delete-recipe-0')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Recipe 1'), findsNothing);
    },
  );

  testWidgets('Recipe detail edits and deletes ingredients', (
    WidgetTester tester,
  ) async {
    await pumpSignedInApp(tester);
    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Recipe'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-name')),
      'Pasta',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-ingredients')),
      'Pasta\nTomato\nBasil',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-preparation')),
      'Cook and serve.',
    );
    await tester.tap(find.byKey(const ValueKey<String>('save-recipe')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('edit-recipe-ingredient-1')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-ingredient-edit-field')),
      'Cherry tomatoes',
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('save-recipe-ingredient-1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cherry tomatoes'), findsOneWidget);
    expect(find.text('Tomato'), findsNothing);
    await tester.tap(
      find.byKey(const ValueKey<String>('delete-recipe-ingredient-0')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Delete ingredient?'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('confirm-delete-ingredient-0')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tomato'), findsNothing);
    expect(find.text('Cherry tomatoes'), findsOneWidget);
    expect(find.text('Basil'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('2 ingredients'), findsOneWidget);
  });

  testWidgets('Recipe detail adds ingredients to the recipe', (
    WidgetTester tester,
  ) async {
    await pumpSignedInApp(tester);
    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recipe 1'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('recipe-ingredient-input')),
      'Fresh basil',
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('add-recipe-ingredient')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fresh basil'), findsOneWidget);
    expect(
      tester
          .widget<Checkbox>(
            find.byKey(const ValueKey<String>('recipe-ingredient-checkbox-0')),
          )
          .value,
      isFalse,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1 ingredient'), findsOneWidget);
  });

  testWidgets('Recipe card opens its detail page', (WidgetTester tester) async {
    await pumpSignedInApp(tester);
    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Recipe 1'));
    await tester.pumpAndSettle();

    expect(find.byType(RecipeDetailPage), findsOneWidget);
    expect(find.text('Recipe details coming soon'), findsOneWidget);
    expect(find.text('Recipe 1'), findsOneWidget);
  });

  testWidgets('Shopping list card opens detail page and accepts items', (
    WidgetTester tester,
  ) async {
    await pumpSignedInApp(tester);

    await tester.tap(find.text('The Enchanted Nightingale'));
    await tester.pumpAndSettle();

    expect(find.text('The Enchanted Nightingale'), findsOneWidget);
    expect(
      find.text('Music by Julie Gable. Lyrics by Sidney Stein.'),
      findsOneWidget,
    );
    expect(find.text('Add item'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('list-item-input')),
      'Apples',
    );
    await tester.tap(find.byKey(const ValueKey<String>('add-list-item')));
    await tester.pump();

    expect(find.text('Apples'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('The Enchanted Nightingale'));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  testWidgets('Item edit and delete affect only the selected item', (
    WidgetTester tester,
  ) async {
    await pumpSignedInApp(tester);
    await tester.tap(find.text('The Enchanted Nightingale'));
    await tester.pumpAndSettle();

    for (final String item in <String>['Apples', 'Bananas']) {
      await tester.enterText(
        find.byKey(const ValueKey<String>('list-item-input')),
        item,
      );
      await tester.tap(find.byKey(const ValueKey<String>('add-list-item')));
      await tester.pump();
    }

    await tester.tap(find.byKey(const ValueKey<String>('edit-item-0')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('edit-item-field')),
      'Sliced apples',
    );
    await tester.tap(find.byKey(const ValueKey<String>('save-item-0')));
    await tester.pumpAndSettle();

    expect(find.text('Sliced apples'), findsOneWidget);
    expect(find.text('Bananas'), findsOneWidget);
    expect(find.text('Apples'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('delete-item-1')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('confirm-delete-item-1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sliced apples'), findsOneWidget);
    expect(find.text('Bananas'), findsNothing);
  });

  testWidgets('Edit updates only the selected list', (
    WidgetTester tester,
  ) async {
    await pumpSignedInApp(tester);
    await addShoppingList(
      tester,
      title: 'Second list',
      subtitle: 'Second subtitle',
    );

    await tester.tap(find.byKey(const ValueKey<String>('edit-list-1')));
    await tester.pumpAndSettle();
    expect(find.text('Edit List'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('list-title')),
      'Updated second list',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('list-subtitle')),
      'Updated subtitle',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('The Enchanted Nightingale'), findsOneWidget);
    expect(find.text('Updated second list'), findsOneWidget);
    expect(find.text('Updated subtitle'), findsOneWidget);
    expect(find.text('Second list'), findsNothing);
  });

  testWidgets('Delete removes only the selected list', (
    WidgetTester tester,
  ) async {
    await pumpSignedInApp(tester);
    await addShoppingList(
      tester,
      title: 'Second list',
      subtitle: 'Second subtitle',
    );

    await tester.tap(find.byKey(const ValueKey<String>('delete-list-1')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('confirm-delete-list-1')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GatherShoppingList), findsOneWidget);
    expect(find.text('The Enchanted Nightingale'), findsOneWidget);
    expect(find.text('Second list'), findsNothing);
  });
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_app/data/menu.dart';
import 'package:food_delivery_app/main.dart';
import 'package:food_delivery_app/state/app_store.dart';
import 'package:food_delivery_app/widgets/dish_row.dart';
import 'package:food_delivery_app/widgets/pill.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    // Real fonts, so that text takes up the space it does in the app.
    for (final family in ['Gabarito', 'Figtree']) {
      final loader = FontLoader(family)
        ..addFont(rootBundle.load('assets/fonts/$family.ttf'));
      await loader.load();
    }
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppStore> pumpApp(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(MunchwellApp(store: store));
    await tester.pumpAndSettle();
    return store;
  }

  List<String> visibleDishes(WidgetTester tester) => [
    for (final row in tester.widgetList<DishRow>(
      find.byType(DishRow).hitTestable(),
    ))
      row.dish.name,
  ];

  test('every category has dishes and every dish has its photo', () {
    for (final category in menuCategories) {
      expect(dishesIn(category), isNotEmpty, reason: category);
    }
    for (final dish in menu) {
      expect(menuCategories, contains(dish.category));
      for (final photo in [dish.photo, ?dish.widePhoto]) {
        expect(File(photo).existsSync(), isTrue, reason: photo);
      }
    }
    expect({for (final dish in menu) dish.id}, hasLength(menu.length));
  });

  testWidgets('tapping a category shows its dishes', (tester) async {
    await pumpApp(tester);
    expect(visibleDishes(tester), contains('Herb roast chicken'));

    await tester.tap(find.widgetWithText(Pill, 'Burgers'));
    await tester.pumpAndSettle();

    expect(visibleDishes(tester), contains('Crunch chicken'));
    expect(visibleDishes(tester), isNot(contains('Herb roast chicken')));
  });

  testWidgets('each category keeps its own dishes halfway through a swipe', (
    tester,
  ) async {
    await pumpApp(tester);
    final gesture = await tester.startGesture(const Offset(300, 600));
    await gesture.moveBy(const Offset(-40, 0));
    await gesture.moveBy(const Offset(-160, 0));
    await tester.pump();

    final sources = {
      for (final row in tester.widgetList<DishRow>(find.byType(DishRow)))
        (row.source, row.dish.name),
    };
    expect(sources, contains(('Popular', 'Fiery noodles')));
    expect(sources, contains(('Burgers', 'Crunch chicken')));
    expect(sources, isNot(contains(('Burgers', 'Fiery noodles'))));

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('search finds dishes by ingredient and says when none match', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Search the menu'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'mint');
    await tester.pumpAndSettle();
    expect(visibleDishes(tester), ['Fiery noodles', 'Herb broth noodles']);

    await tester.enterText(find.byType(TextField), 'sushi');
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches “sushi”'), findsOneWidget);
  });

  testWidgets('favourites are listed and survive a restart', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Fiery noodles'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save to favourites'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Favourites'));
    await tester.pumpAndSettle();
    expect(visibleDishes(tester), ['Fiery noodles']);
  });

  testWidgets('choices and quantity change the price that is added', (
    tester,
  ) async {
    final store = await pumpApp(tester);
    await tester.tap(find.text('Classic smash \$8.99'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Double +\$2.50'));
    await tester.tap(find.byTooltip('One more'));
    await tester.pumpAndSettle();
    expect(find.text('\$22.98'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(store.cart.single.option?.label, 'Double');
    expect(find.text('2 in your cart'), findsOneWidget);
    expect(find.text('\$22.98'), findsOneWidget);
  });

  testWidgets('adding the same choice twice makes one cart line', (
    tester,
  ) async {
    final store = await pumpApp(tester);
    final smash = dishById('classic-smash');
    store
      ..add(smash)
      ..add(smash, option: smash.options.first)
      ..add(smash, option: smash.options.last);
    expect(store.cart, hasLength(2));
    expect(store.countOf(smash), 3);
    expect(store.cartCents, 899 * 3 + 250);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 740), 1.6),
    (const Size(1200, 800), 1.0),
  ]) {
    testWidgets('screens fit at $size with text at $scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final store = await pumpApp(tester, size: size);
      store.add(menu.first, quantity: 12);
      await tester.pumpAndSettle();

      // An overflow anywhere fails the test.
      await tester.fling(
        find.byType(NestedScrollView),
        const Offset(0, -500),
        1000,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DishRow).hitTestable().first);
      await tester.pumpAndSettle();
      expect(find.text('What’s in it'), findsOneWidget);
    });
  }
}

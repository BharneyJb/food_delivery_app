import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_app/data/menu.dart';
import 'package:food_delivery_app/main.dart';
import 'package:food_delivery_app/models/order.dart';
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
    final store = AppStore(
      await SharedPreferences.getInstance(),
      now: () => DateTime(2026, 12, 23, 19, 14),
    );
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
    for (final banner in categoryBanners) {
      expect(File(banner.photo).existsSync(), isTrue, reason: banner.photo);
      expect(dishesIn(banner.category), contains(dishById(banner.dishId)));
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

  testWidgets('the banner follows the category, by tap and by swipe', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Classic smash \$8.99'), findsOneWidget);

    await tester.tap(find.widgetWithText(Pill, 'Chicken'));
    await tester.pumpAndSettle();
    expect(find.text('Classic smash \$8.99'), findsNothing);
    expect(find.text('Chicken basket \$9.99'), findsOneWidget);

    await tester.fling(find.byType(TabBarView), const Offset(-300, 0), 1500);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Herb broth noodles \$10.99'));
    await tester.pumpAndSettle();
    expect(find.text('What’s in it'), findsOneWidget);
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
    expect(find.text('View cart (2)'), findsOneWidget);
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

  test('later slots leave time to cook and cross midnight', () {
    String slots(int hour, int minute) => laterSlots(
      DateTime(2026, 12, 23, hour, minute),
    ).map(formatTime).join(', ');
    expect(slots(19, 14), '8:00 pm, 8:30 pm');
    expect(slots(19, 15), '8:30 pm, 9:00 pm');
    expect(slots(19, 50), '9:00 pm, 9:30 pm');
    expect(slots(23, 10), '12:00 am, 12:30 am');
  });

  testWidgets('the cart changes quantities and removes dishes', (tester) async {
    final store = await pumpApp(tester);
    store
      ..add(dishById('classic-smash'))
      ..add(dishById('chicken-basket'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View cart (2)'));
    await tester.pumpAndSettle();
    expect(find.text('\$20.97'), findsOneWidget);

    await tester.tap(find.byTooltip('One more').first);
    await tester.pumpAndSettle();
    expect(find.text('\$29.96'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken basket'), findsNothing);
    expect(find.text('\$19.97'), findsOneWidget);

    await tester.tap(find.byTooltip('One fewer'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.text('Go to checkout'), findsNothing);
  });

  testWidgets('an order goes from the cart to the door', (tester) async {
    final store = await pumpApp(tester);
    store.add(dishById('fiery-noodles'), quantity: 2);
    await tester.pumpAndSettle();
    await tester.tap(find.text('View cart (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go to checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cash'));
    await tester.tap(find.text('Place order'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Here by 7:42 pm'), findsOneWidget);
    expect(find.text('Thanks! We’re cooking it now'), findsOneWidget);
    expect(store.cart, isEmpty);
    expect(store.tracker!.order.payment, PaymentMethod.cash);
    expect(store.tracker!.order.totalCents, 1149 * 2 + 199);

    // The order can be left and found again from the menu.
    await tester.tap(find.byTooltip('Back to menu'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Here by 7:42 pm'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    expect(find.textContaining('Tobi is'), findsOneWidget);
    expect(find.textContaining('minutes away'), findsOneWidget);

    await tester.pump(const Duration(seconds: 40));
    expect(find.text('Enjoy your meal'), findsOneWidget);

    await tester.pumpAndSettle();
    await tester.tap(find.text('Order again'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart'), findsOneWidget);
    expect(store.cartCount, 2);
  });

  testWidgets('a later slot sets the arrival time', (tester) async {
    final store = await pumpApp(tester);
    store.add(menu.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('View cart (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go to checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('8:30 pm'));
    await tester.tap(find.text('Place order'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Here by 8:30 pm'), findsOneWidget);
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('a new address is checked, shown and kept', (tester) async {
    final store = await pumpApp(tester);
    store.add(menu.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('View cart (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go to checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, ' ');
    await tester.tap(find.text('Save address'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the street and number'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '9 Dock Road');
    await tester.tap(find.text('Save address'));
    await tester.pumpAndSettle();
    expect(find.text('9 Dock Road'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester);
    expect(find.text('9 Dock Road'), findsOneWidget);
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

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('View cart'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Go to checkout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Place order'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(minutes: 1));
      expect(find.text('Enjoy your meal'), findsOneWidget);
    });
  }
}

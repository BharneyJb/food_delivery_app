import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/menu.dart';
import '../models/dish.dart';

class CartLine {
  const CartLine(this.dish, this.option, this.quantity);

  final Dish dish;
  final DishOption? option;
  final int quantity;

  int get totalCents => dish.priceWith(option) * quantity;
}

/// Favourites, which are kept on the device, and the current cart.
class AppStore extends ChangeNotifier {
  AppStore(this._preferences) {
    final known = {for (final dish in menu) dish.id};
    _favourites.addAll(
      (_preferences.getStringList(_favouritesKey) ?? []).where(known.contains),
    );
  }

  static const _favouritesKey = 'favourites';

  final SharedPreferences _preferences;
  final _favourites = <String>{};
  final _cart = <CartLine>[];

  List<Dish> get favourites => [
    for (final id in _favourites.toList().reversed) dishById(id),
  ];

  bool isFavourite(Dish dish) => _favourites.contains(dish.id);

  void toggleFavourite(Dish dish) {
    if (!_favourites.remove(dish.id)) _favourites.add(dish.id);
    _preferences.setStringList(_favouritesKey, _favourites.toList());
    notifyListeners();
  }

  List<CartLine> get cart => List.unmodifiable(_cart);

  int get cartCount => _cart.fold(0, (sum, line) => sum + line.quantity);

  int get cartCents => _cart.fold(0, (sum, line) => sum + line.totalCents);

  int countOf(Dish dish) => _cart
      .where((line) => line.dish.id == dish.id)
      .fold(0, (sum, line) => sum + line.quantity);

  /// Adds to the cart. Without an [option], the dish's first one is used.
  void add(Dish dish, {DishOption? option, int quantity = 1}) {
    final chosen = option ?? dish.options.firstOrNull;
    final index = _cart.indexWhere(
      (line) => line.dish.id == dish.id && line.option?.label == chosen?.label,
    );
    if (index < 0) {
      _cart.add(CartLine(dish, chosen, quantity));
    } else {
      _cart[index] = CartLine(dish, chosen, _cart[index].quantity + quantity);
    }
    notifyListeners();
  }
}

/// Makes the [AppStore] available to every screen.
class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child})
    : super(notifier: store);

  /// The store. The calling widget rebuilds whenever it changes.
  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}

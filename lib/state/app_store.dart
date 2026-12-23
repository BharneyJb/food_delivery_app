import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/menu.dart';
import '../models/cart_line.dart';
import '../models/dish.dart';
import '../models/order.dart';
import 'order_tracker.dart';

/// The cart, the latest order, and what is kept on the device: favourites and
/// the delivery address.
class AppStore extends ChangeNotifier {
  AppStore(this._preferences, {this.now = DateTime.now}) {
    final known = {for (final dish in menu) dish.id};
    _favourites.addAll(
      (_preferences.getStringList(_favouritesKey) ?? []).where(known.contains),
    );
    if (_preferences.getStringList(_addressKey) case [
      final street,
      final note,
    ]) {
      _address = Address(street, note);
    }
  }

  static const _favouritesKey = 'favourites';
  static const _addressKey = 'address';

  final SharedPreferences _preferences;
  final DateTime Function() now;

  final _favourites = <String>{};
  final _cart = <CartLine>[];
  Address _address = const Address(
    '14 Marlow Street',
    'Flat 3, ring the top bell',
  );
  OrderTracker? _tracker;

  List<Dish> get favourites => [
    for (final id in _favourites.toList().reversed) dishById(id),
  ];

  bool isFavourite(Dish dish) => _favourites.contains(dish.id);

  void toggleFavourite(Dish dish) {
    if (!_favourites.remove(dish.id)) _favourites.add(dish.id);
    _preferences.setStringList(_favouritesKey, _favourites.toList());
    notifyListeners();
  }

  Address get address => _address;

  set address(Address value) {
    _address = value;
    _preferences.setStringList(_addressKey, [value.street, value.note]);
    notifyListeners();
  }

  List<CartLine> get cart => List.unmodifiable(_cart);

  int get cartCount => _cart.fold(0, (sum, line) => sum + line.quantity);

  int get cartCents => _cart.fold(0, (sum, line) => sum + line.totalCents);

  int get totalCents => _cart.isEmpty ? 0 : cartCents + deliveryCents;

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
      _cart[index] = _cart[index].withQuantity(
        _cart[index].quantity + quantity,
      );
    }
    notifyListeners();
  }

  /// Changes a line's quantity. Zero removes the line.
  void setQuantity(CartLine line, int quantity) {
    final index = _cart.indexOf(line);
    if (index < 0) return;
    if (quantity > 0) {
      _cart[index] = line.withQuantity(quantity);
    } else {
      _cart.removeAt(index);
    }
    notifyListeners();
  }

  /// The latest order, if one was placed since the app opened.
  OrderTracker? get tracker => _tracker;

  /// Turns the cart into an order. Without a [slot], it comes right away.
  OrderTracker placeOrder({required PaymentMethod payment, DateTime? slot}) {
    final placedAt = now();
    _tracker?.dispose();
    final tracker = OrderTracker(
      Order(
        lines: cart.toList(),
        totalCents: totalCents,
        address: address,
        payment: payment,
        placedAt: placedAt,
        arrivesAt: slot ?? placedAt.add(const Duration(minutes: 28)),
      ),
    );
    _tracker = tracker;
    _cart.clear();
    notifyListeners();
    return tracker;
  }

  /// Puts everything from [order] back in the cart.
  void orderAgain(Order order) {
    for (final line in order.lines) {
      add(line.dish, option: line.option, quantity: line.quantity);
    }
  }

  @override
  void dispose() {
    _tracker?.dispose();
    super.dispose();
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

import 'dish.dart';

class CartLine {
  const CartLine(this.dish, this.option, this.quantity);

  final Dish dish;
  final DishOption? option;
  final int quantity;

  int get totalCents => dish.priceWith(option) * quantity;

  CartLine withQuantity(int quantity) => CartLine(dish, option, quantity);
}

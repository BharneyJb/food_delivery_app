/// A choice on a dish, such as one patty or two.
class DishOption {
  const DishOption(this.label, {this.extraCents = 0});

  final String label;
  final int extraCents;
}

class Dish {
  const Dish({
    required this.id,
    required this.name,
    required this.summary,
    required this.description,
    required this.ingredients,
    required this.category,
    required this.priceCents,
    required this.rating,
    required this.wait,
    required this.calories,
    this.popular = false,
    this.optionTitle,
    this.options = const [],
    this.widePhoto,
  });

  final String id;
  final String name;

  /// One line for lists.
  final String summary;
  final String description;
  final List<String> ingredients;
  final String category;
  final int priceCents;
  final double rating;
  final String wait;
  final int calories;
  final bool popular;
  final String? optionTitle;
  final List<DishOption> options;

  /// A landscape photo for the top of the detail screen, if there is one.
  final String? widePhoto;

  String get photo => 'assets/dishes/$id.jpg';

  int priceWith(DishOption? option) => priceCents + (option?.extraCents ?? 0);

  bool matches(String query) {
    final words = query.toLowerCase().split(RegExp(r'\s+'));
    final text = [
      name,
      summary,
      category,
      ...ingredients,
    ].join(' ').toLowerCase();
    return words.every(text.contains);
  }
}

String formatPrice(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

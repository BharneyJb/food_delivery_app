import 'dart:ui';

/// What the top of the home screen shows for a category.
class CategoryBanner {
  const CategoryBanner({
    required this.category,
    required this.dishId,
    required this.color,
  });

  final String category;

  /// The dish in the photo, which the banner leads to.
  final String dishId;

  /// Fills the banner above the photo. Light enough for ink text.
  final Color color;

  String get photo => 'assets/banners/${category.toLowerCase()}.jpg';
}

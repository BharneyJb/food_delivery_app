import 'package:flutter/material.dart';

import '../../../data/menu.dart';
import '../../../theme.dart';
import '../../../widgets/pill.dart';

/// The row of menu categories, which stays in view while the list scrolls.
class CategoryBar extends SliverPersistentHeaderDelegate {
  const CategoryBar({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  double get minExtent => 72;

  @override
  double get maxExtent => 72;

  @override
  bool shouldRebuild(CategoryBar oldDelegate) =>
      selected != oldDelegate.selected;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      Material(color: Colors.white, child: _Categories(selected, onSelected));
}

class _Categories extends StatefulWidget {
  const _Categories(this.selected, this.onSelected);

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  State<_Categories> createState() => _CategoriesState();
}

class _CategoriesState extends State<_Categories> {
  final _keys = [for (final _ in menuCategories) GlobalKey()];

  @override
  void didUpdateWidget(_Categories oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected == oldWidget.selected) return;
    Scrollable.ensureVisible(
      _keys[widget.selected].currentContext!,
      alignment: .5,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.margin,
        vertical: 14,
      ),
      child: Row(
        spacing: 8,
        children: [
          for (final (index, category) in menuCategories.indexed)
            Pill(
              key: _keys[index],
              label: category,
              selected: index == widget.selected,
              onPressed: () => widget.onSelected(index),
            ),
        ],
      ),
    );
  }
}

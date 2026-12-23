import 'package:flutter/material.dart';

import '../../../data/menu.dart';
import '../../../theme.dart';
import '../../../widgets/pill.dart';

/// The row of menu categories, which stays in view while the list scrolls.
class CategoryBar extends SliverPersistentHeaderDelegate {
  const CategoryBar({required this.controller});

  final TabController controller;

  @override
  double get minExtent => 72;

  @override
  double get maxExtent => 72;

  @override
  bool shouldRebuild(CategoryBar oldDelegate) =>
      controller != oldDelegate.controller;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      Material(color: Colors.white, child: _Categories(controller));
}

class _Categories extends StatefulWidget {
  const _Categories(this.controller);

  final TabController controller;

  @override
  State<_Categories> createState() => _CategoriesState();
}

class _CategoriesState extends State<_Categories> {
  final _keys = [for (final _ in menuCategories) GlobalKey()];
  late int _selected = widget.controller.index;

  @override
  void initState() {
    super.initState();
    widget.controller.animation!.addListener(_follow);
  }

  @override
  void dispose() {
    widget.controller.animation?.removeListener(_follow);
    super.dispose();
  }

  /// Selects the category that a tap leads to, or that a swipe is closest to.
  void _follow() {
    final controller = widget.controller;
    final index = controller.indexIsChanging
        ? controller.index
        : controller.animation!.value.round();
    if (index == _selected) return;
    setState(() => _selected = index);
    Scrollable.ensureVisible(
      _keys[index].currentContext!,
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
              selected: index == _selected,
              onPressed: () => widget.controller.animateTo(index),
            ),
        ],
      ),
    );
  }
}

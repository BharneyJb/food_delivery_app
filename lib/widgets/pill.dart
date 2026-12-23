import 'package:flutter/material.dart';

import '../theme.dart';

/// A choice in a group. The chosen one is filled with ink.
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: selected ? AppColors.ink : AppColors.blush,
          foregroundColor: selected ? Colors.white : AppColors.ink,
          minimumSize: const Size(0, AppSizes.tapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          textStyle: AppText.body(15, weight: 600),
          shape: const StadiumBorder(),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

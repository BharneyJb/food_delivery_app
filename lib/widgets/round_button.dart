import 'package:flutter/material.dart';

import '../theme.dart';

class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = Colors.white,
    this.iconColor = AppColors.ink,
    this.selected,
  });

  final IconData icon;

  /// Read by screen readers and shown on long press.
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color iconColor;

  /// Set for buttons that switch something on and off.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: selected,
      child: IconButton(
        onPressed: onPressed,
        tooltip: label,
        icon: Icon(icon, size: 22),
        style: IconButton.styleFrom(
          backgroundColor: color,
          disabledBackgroundColor: color,
          foregroundColor: iconColor,
          fixedSize: const Size.square(AppSizes.tapTarget),
          minimumSize: const Size.square(AppSizes.tapTarget),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}

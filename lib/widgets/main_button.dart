import 'package:flutter/material.dart';

import '../theme.dart';

/// The one main action on a screen, with an amount or an icon at its end.
class MainButton extends StatelessWidget {
  const MainButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.amount,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? amount;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.tomato,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(60),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: AppText.display(18),
      ),
      child: Row(
        children: [
          if (icon case final icon?) ...[
            Icon(icon, size: 22),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(label)),
          const SizedBox(width: 8),
          if (amount case final amount?)
            Text(amount)
          else
            const Icon(Icons.chevron_right_rounded, size: 24),
        ],
      ),
    );
  }
}

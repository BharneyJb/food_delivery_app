import 'package:flutter/material.dart';

import '../theme.dart';
import 'round_button.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.canRemove = false,
    this.verticalPadding = 0,
  });

  final int quantity;
  final ValueChanged<int> onChanged;

  /// Whether going below one is allowed, which removes the item.
  final bool canRemove;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final last = quantity == 1;
    final canReduce = !last || canRemove;
    return Container(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RoundButton(
            icon: last && canRemove
                ? Icons.delete_outline_rounded
                : Icons.remove_rounded,
            label: last && canRemove ? 'Remove' : 'One fewer',
            color: Colors.transparent,
            iconColor: canReduce
                ? AppColors.ink
                : AppColors.ink.withValues(alpha: .35),
            onPressed: canReduce ? () => onChanged(quantity - 1) : null,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 22),
            child: Text(
              '$quantity',
              semanticsLabel: 'Quantity $quantity',
              textAlign: TextAlign.center,
              style: AppText.body(16, weight: 700),
            ),
          ),
          RoundButton(
            icon: Icons.add_rounded,
            label: 'One more',
            color: Colors.transparent,
            onPressed: () => onChanged(quantity + 1),
          ),
        ],
      ),
    );
  }
}

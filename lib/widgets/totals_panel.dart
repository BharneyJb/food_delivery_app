import 'package:flutter/material.dart';

import '../models/dish.dart';
import '../theme.dart';

/// The butter panel at the foot of the cart and checkout.
class TotalsPanel extends StatelessWidget {
  const TotalsPanel({
    super.key,
    required this.rows,
    required this.action,
    this.totalCents,
  });

  /// Labels with their amounts in cents.
  final List<(String, int)> rows;

  /// Shown large, under the rows.
  final int? totalCents;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.butter,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.sheetRadius),
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: Column(
            children: [
              for (final (label, cents) in rows)
                _row(label, cents, AppText.body(15)),
              if (totalCents case final cents?)
                _row('Total', cents, AppText.display(26, weight: 700)),
              const SizedBox(height: 10),
              action,
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, int cents, TextStyle style) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(formatPrice(cents), style: style),
      ],
    ),
  );
}

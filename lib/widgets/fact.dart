import 'package:flutter/material.dart';

import '../theme.dart';

/// A short detail such as a rating or a wait, with an optional icon.
class Fact extends StatelessWidget {
  const Fact(this.text, {super.key, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon case final icon?) ...[
          Icon(icon, size: 19, color: AppColors.ink),
          const SizedBox(width: 5),
        ],
        Text(text, style: AppText.body(14, weight: 600)),
      ],
    );
  }
}

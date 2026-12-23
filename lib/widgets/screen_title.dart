import 'package:flutter/material.dart';

import '../theme.dart';
import 'round_button.dart';

/// A back button with the screen's name beside it.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          RoundButton(
            icon: Icons.arrow_back_rounded,
            label: 'Back',
            color: AppColors.blush,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: AppText.display(30, weight: 700, height: 1.1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

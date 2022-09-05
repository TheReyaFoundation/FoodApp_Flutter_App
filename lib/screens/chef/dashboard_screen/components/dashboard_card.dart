import 'package:flutter/material.dart';

import '../../../../components/color_card.dart';

class DashboardCard extends StatelessWidget {
  const DashboardCard(
      {super.key, required this.color, this.topText, this.bottomText});

  final Color color;
  final String? topText;
  final String? bottomText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColorCard(
      color: color,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$topText',
                style:
                    theme.textTheme.headline1!.copyWith(color: Colors.white)),
            const SizedBox(height: 5.0),
            Text(
              '$bottomText',
              style: theme.textTheme.headline3!.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

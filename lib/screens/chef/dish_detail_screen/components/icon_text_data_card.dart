import 'package:flutter/material.dart';

class IconTextDataCard extends StatelessWidget {
  const IconTextDataCard({required this.icon, required this.topText, required this.bottomText});

  final IconData icon;
  final String topText;
  final String bottomText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pHeight = MediaQuery.of(context).size.height;
    final pWidth = MediaQuery.of(context).size.width;
    return Container(
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
                color: const Color(0xfff0f4f8),
                borderRadius: BorderRadius.circular(8.0)),
            width: pWidth * 0.1,
            height: pWidth * 0.1,
            child: Icon(icon),
          ),
          const SizedBox(width: 10.0),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                topText,
                style: theme.textTheme.bodyText1,
              ),
              SizedBox(
                width: pWidth * 0.7,
                child: Text(
                  bottomText,
                  style: theme.textTheme.bodyText2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}

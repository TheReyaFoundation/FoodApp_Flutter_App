import 'package:flutter/material.dart';

class IconTextDataCard extends StatelessWidget {
  IconTextDataCard({this.icon, this.topText, this.bottomText});

  final IconData icon;
  final String topText;
  final String bottomText;

  @override
  Widget build(BuildContext context) {
    final pHeight = MediaQuery.of(context).size.height;
    final pWidth = MediaQuery.of(context).size.width;
    return Container(
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
                color: Color(0xfff0f4f8),
                borderRadius: BorderRadius.circular(8.0)),
            width: pWidth * 0.1,
            height: pWidth * 0.1,
            child: Icon(icon),
          ),
          SizedBox(width: 10.0),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                topText ?? '',
                style: TextStyle(
                  fontFamily: 'Calibre',
                  fontSize: 15.0,
                ),
              ),
              Container(
                width: pWidth * 0.7,
                child: Text(
                  bottomText ?? '',
                  style: TextStyle(
                    fontFamily: 'Calibre',
                    fontWeight: FontWeight.w500,
                    fontSize: 17.0,
                  ),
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

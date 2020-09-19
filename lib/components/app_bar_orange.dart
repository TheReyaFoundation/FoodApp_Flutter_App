import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class AppBarOrange extends StatelessWidget {
  AppBarOrange({
    @required this.icon,
    @required this.title,
    this.rightIcon,
    this.rightText,
    this.isRightButton,
    this.rightButtonIcon,
    this.onRightButtonPressed,
  });

  final IconData icon;
  final String title;
  final IconData rightIcon;
  final String rightText;
  final bool isRightButton;
  final IconData rightButtonIcon;
  final Function onRightButtonPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 20.0,
        vertical: 15.0,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
              color: Colors.black12,
              blurRadius: 10.0,
              offset: Offset(0.0, 0.75))
        ],
      ),
      child: Row(
        children: [
          Icon(icon),
          SizedBox(width: 5.0),
          Text(
            title != null ? title : '',
            style: TextStyle(fontSize: 15.0),
          ),
          Spacer(),
          Icon(rightIcon, color: kPrimaryColor),
          SizedBox(width: 5.0),
          Text(
            rightText != null ? rightText : '',
            style: TextStyle(color: kPrimaryColor),
          ),
          //if right button true

          (isRightButton == true)
              ? InkWell(
                  onTap: onRightButtonPressed,
                  child: Icon(rightButtonIcon),
                )
              : Text(''),
        ],
      ),
    );
  }
}

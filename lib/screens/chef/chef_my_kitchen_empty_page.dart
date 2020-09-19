import 'package:flutter/material.dart';
import 'package:foodapp_master/components/app_bar_white.dart';
import 'package:foodapp_master/utilities/constants.dart';

import 'chef_add_menu_item_screen.dart';

class ChefMyKitchenEmptyPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 15.0),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 54.0,
                  backgroundImage:
                      AssetImage('assets/images/emptyMykitchen@3x.png'),
                ),
                SizedBox(height: 20),
                Text(
                  'No Item added yet',
                  style: kPrimaryLabelStyle,
                ),
                SizedBox(height: 5),
                SmallButton(
                  text: 'ADD ITEM',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChefAddMenuItemScreen(),
                      ),
                    );
                  },
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SmallButton extends StatelessWidget {
  SmallButton({@required this.text, @required this.onPressed});

  final String text;
  final Function onPressed;

  @override
  Widget build(BuildContext context) {
    return FlatButton(
      padding: EdgeInsets.symmetric(horizontal: 30.0, vertical: 10.0),
      onPressed: onPressed,
      color: kPrimaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5.0),
      ),
      child: Text(
        text,
        style: kButtonTextStyle,
      ),
    );
  }
}

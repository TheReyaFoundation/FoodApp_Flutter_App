import 'dart:io';

import 'package:flutter/material.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/utilities/constants.dart';

import 'dish_thumbnail_box.dart';

class MenuItemCard extends StatelessWidget {
  MenuItemCard({
    @required this.imagePath,
    @required this.itemName,
    @required this.isVeg,
    @required this.isNonVeg,
    @required this.onPressed,
    @required this.onDelete,
    @required this.onUpdate,
    @required this.supplyArea,
    @required this.publishStatus,
    @required this.onPublishToggle,
  });

  final String imagePath;
  final String itemName;
  final bool isVeg;
  final bool isNonVeg;
  final Function onPressed;
  final Function onDelete;
  final Function onUpdate;
  final String supplyArea;
  final String publishStatus;
  final Function(bool value) onPublishToggle;

  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    return Row(
      children: [
        InkWell(
          onTap: onPressed,
          child: DishThumbnailBox(
              imagePath: imagePath, isVeg: isVeg, isNonVeg: isNonVeg),
        ),
        SizedBox(width: 10.0),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onPressed,
              child: Container(
                width: pWidth - 200.0,
                child: Text(
                  itemName ?? '',
                  overflow: TextOverflow.ellipsis,
                  style: kMenuItemTitleStyle,
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 2.0),
                  height: 10.0,
                  decoration: BoxDecoration(
                      color:
                          supplyArea == 'local' ? Colors.cyan : Colors.purple,
                      borderRadius: BorderRadius.circular(3.0)),
                  child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        supplyArea.toUpperCase() ?? '',
                        style: TextStyle(fontSize: 8.0, color: Colors.white),
                      )),
                ),
                SizedBox(width: 5.0),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 2.0),
                  height: 10.0,
                  decoration: BoxDecoration(
                      color: publishStatus == 'Published'
                          ? Colors.green
                          : Colors.red,
                      borderRadius: BorderRadius.circular(3.0)),
                  child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        publishStatus == 'Published' ? 'LIVE' : 'InActive',
                        style: TextStyle(fontSize: 8.0, color: Colors.white),
                      )),
                ),
              ],
            ),
            Switch(
              value: publishStatus == 'Published' ? true : false,
              onChanged: onPublishToggle,
            )
          ],
        ),
        SizedBox(width: 5.0),
        Spacer(),
        InkWell(
          onTap: onUpdate,
          child: Icon(
            Icons.border_color,
            size: 17.0,
          ),
        ),
        SizedBox(width: 20.0),
        InkWell(
          onTap: onDelete,
          child: Icon(
            Icons.delete,
            color: kPrimaryColor,
          ),
        ),
      ],
    );
  }
}

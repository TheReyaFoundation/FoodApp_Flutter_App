import 'dart:io';

import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    return InkWell(
      onTap: onPressed,
      child: Row(
        children: [
          DishThumbnailBox(
              imagePath: imagePath, isVeg: isVeg, isNonVeg: isNonVeg),
          SizedBox(width: 10.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: pWidth - 180.0,
                child: Text(
                  itemName ?? '',
                  overflow: TextOverflow.ellipsis,
                  style: kMenuItemTitleStyle,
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
                          publishStatus.toUpperCase() ?? '',
                          style: TextStyle(fontSize: 8.0, color: Colors.white),
                        )),
                  ),
                ],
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
      ),
    );
  }
}

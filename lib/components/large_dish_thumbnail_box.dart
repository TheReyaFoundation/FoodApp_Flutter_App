import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/services/provide_image.dart';

class LargeDishThumbnailBox extends StatefulWidget {
  const LargeDishThumbnailBox({
    Key key,
    this.imagePath,
    this.isVeg,
    this.isNonVeg,
  }) : super(key: key);

  final String imagePath;
  final bool isVeg;
  final bool isNonVeg;

  @override
  _LargeDishThumbnailBoxState createState() => _LargeDishThumbnailBoxState();
}

class _LargeDishThumbnailBoxState extends State<LargeDishThumbnailBox> {
  String imageUrl;

  @override
  void initState() {
    _getImageUrl();
    super.initState();
  }

  void _getImageUrl() async {
    if (widget.imagePath != null) {
      ProvideImage provideImage = ProvideImage();
      String url = await provideImage.getImageUrl(widget.imagePath);
      if (this.mounted && imageUrl == null) {
        setState(() {
          imageUrl = url;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Stack(
      children: [
        Container(
          width: screenSize.width * 0.2,
          height: screenSize.width * 0.18,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5.0),
            child: imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    useOldImageOnUrlChange: false,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => CircularProgressIndicator(),
                    errorWidget: (context, url, error) => Icon(Icons.error),
                  )
                : Image.asset('assets/images/no-dish-image-customer.png',
                    fit: BoxFit.cover),
          ),
        ),
        //Set the veg or non veg icon accordingly if passed any of one true
        (widget.isVeg == true || widget.isNonVeg == true)
            ? Positioned(
                right: 5.0,
                top: 5.0,
                child: Container(
                  padding: EdgeInsets.all(1.5),
                  width: 10.0,
                  height: 10.0,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                        color:
                            widget.isVeg == true ? Colors.green : Colors.red),
                  ),
                  child: Container(
                    width: 10.0,
                    height: 10.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.isVeg == true ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              )
            : SizedBox(),
      ],
    );
  }
}

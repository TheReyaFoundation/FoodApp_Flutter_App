import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/services/provide_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class DishThumbnailBox extends StatefulWidget {
  const DishThumbnailBox({
    Key key,
    @required this.imagePath,
    @required this.isVeg,
    @required this.isNonVeg,
  }) : super(key: key);

  final String imagePath;
  final bool isVeg;
  final bool isNonVeg;

  @override
  _DishThumbnailBoxState createState() => _DishThumbnailBoxState();
}

class _DishThumbnailBoxState extends State<DishThumbnailBox> {
  String imageUrl;
  Uint8List _image;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _getImageUrl();
  }

  // void _getImageUrl() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   if (prefs.getString(widget.imagePath) == null) {
  //     NetworkHelper networkHelper = NetworkHelper();
  //     if (widget.imagePath != null) {
  //       ProvideImage provideImage = ProvideImage();
  //       String url = await provideImage.getImageUrl(widget.imagePath);
  //       http.Response response = await networkHelper.getData(url);
  //       if (response != null) {
  //         //save image in local
  //         prefs.setString(widget.imagePath, base64Encode(response.bodyBytes));
  //         setState(() {
  //           _image = response.bodyBytes.buffer.asUint8List();
  //         });
  //       }
  //     }
  //   } else {
  //     setState(() {
  //       _image = base64Decode(prefs.getString(widget.imagePath));
  //     });
  //   }
  // }

  void _getImageUrl() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String dishImages = prefs.getString('dishImages');

    if (dishImages == null) {
      prefs.setString('dishImages', jsonEncode({}));
    }
    Map savedDishImages = jsonDecode(prefs.getString('dishImages'));
    if (!savedDishImages.containsKey(widget.imagePath)) {
      NetworkHelper networkHelper = NetworkHelper();
      if (widget.imagePath != null) {
        ProvideImage provideImage = ProvideImage();
        String url = await provideImage.getImageUrl(widget.imagePath);
        http.Response response = await networkHelper.getData(url);
        if (response != null) {
          //save image in local
          savedDishImages[widget.imagePath] = base64Encode(response.bodyBytes);
          prefs.setString('dishImages', jsonEncode(savedDishImages));
          if (!_disposed) {
            setState(() {
              _image = response.bodyBytes.buffer.asUint8List();
            });
          }
        }
      }
    } else {
      String dishImages = prefs.getString('dishImages');
      Map savedDishImages = jsonDecode(dishImages);
      if (!_disposed) {
        setState(() {
          _image = base64Decode(savedDishImages[widget.imagePath]);
        });
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
    _disposed = true;
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Stack(
      children: [
        Container(
          width: screenSize.width * 0.3,
          height: screenSize.width * 0.3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5.0),
            child: _image != null
                ? FadeInImage(
                    fit: BoxFit.cover,
                    placeholder: AssetImage('assets/images/loading-dish-image-customer.png'),
                    image: MemoryImage(_image),
                  )
                : Image.asset('assets/images/no-image.png', fit: BoxFit.cover),
          ),
        ),
        //Set the veg or non veg icon accordingly if passed any of one true
        (widget.isVeg == true || widget.isNonVeg == true)
            ? Positioned(
                right: 3.0,
                top: 3.0,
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
                    width: 5.0,
                    height: 5.0,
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

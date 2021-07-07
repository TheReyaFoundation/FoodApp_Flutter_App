import 'dart:convert';

// import 'dart:io';
import 'dart:typed_data';

// import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cricview/services/network_helper.dart';
import 'package:cricview/services/provide_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class LargeDishThumbnailBox extends StatefulWidget {
  const LargeDishThumbnailBox(
      {Key key, this.imagePath, this.isVeg, this.isNonVeg, this.height})
      : super(key: key);

  final String imagePath;
  final bool isVeg;
  final bool isNonVeg;
  final double height;

  @override
  _LargeDishThumbnailBoxState createState() => _LargeDishThumbnailBoxState();
}

class _LargeDishThumbnailBoxState extends State<LargeDishThumbnailBox> {
  Uint8List _image;
  bool _disposed = false;
  String url;

  @override
  void initState() {
    _getImageUrl();
    // print('image path: ${widget.imagePath}');
    super.initState();
  }

  // void _getImageUrl() async {
  //   if (widget.imagePath != null) {
  //     ProvideImage provideImage = ProvideImage();
  //     String url = await provideImage.getImageUrl(widget.imagePath);
  //     if (this.mounted && imageUrl == null) {
  //       setState(() {
  //         imageUrl = url;
  //       });
  //     }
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
        url = await provideImage.getImageUrl(widget.imagePath);
        // print('image: $url');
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
    _disposed = true;
    // print('dispose of large dish thumbnail');
    // _image==null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // print('image null' + (_image == null).toString());
    // if (_image == null) {
    //   _getImageUrl();
    // }
    // print('LargeDishThumbnailBox called');
    final Size screenSize = MediaQuery.of(context).size;
    return Stack(
      children: [
        Container(
          width: screenSize.width * 0.35,
          height: screenSize.width * widget.height,
          child: ClipRRect(
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10), bottomLeft: Radius.circular(10)),
            child: _image != null
                ? FadeInImage(
                    fit: BoxFit.cover,
                    placeholder: AssetImage(
                        'assets/images/loading-dish-image-customer.png'),
                    image: MemoryImage(_image),
                  )
                : Image.asset(
                    'assets/images/loading-dish-image-customer.png',
                  ),
          ),
        ),
        //Set the veg or non veg icon accordingly if passed any of one true
        // (widget.isVeg == true || widget.isNonVeg == true)
        //     ? Positioned(
        //         right: 5.0,
        //         top: 5.0,
        //         child: Container(
        //           padding: EdgeInsets.all(1.5),
        //           width: 10.0,
        //           height: 10.0,
        //           decoration: BoxDecoration(
        //             color: Colors.white,
        //             border: Border.all(
        //                 color:
        //                     widget.isVeg == true ? Colors.green : Colors.red),
        //           ),
        //           child: Container(
        //             width: 10.0,
        //             height: 10.0,
        //             decoration: BoxDecoration(
        //               shape: BoxShape.circle,
        //               color: widget.isVeg == true ? Colors.green : Colors.red,
        //             ),
        //           ),
        //         ),
        //       )
        //     : SizedBox(),
      ],
    );
  }
}

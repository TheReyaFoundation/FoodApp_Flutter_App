import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../services/network_helper.dart';
import '../services/provide_image.dart';

class LargeDishThumbnailBox extends StatefulWidget {
  const LargeDishThumbnailBox({
    Key? key,
    this.imagePath,
    this.isVeg,
    this.isNonVeg,
  }) : super(key: key);

  final String? imagePath;
  final bool? isVeg;
  final bool? isNonVeg;

  @override
  _LargeDishThumbnailBoxState createState() => _LargeDishThumbnailBoxState();
}

class _LargeDishThumbnailBoxState extends State<LargeDishThumbnailBox> {
  late Uint8List _image;
  bool _disposed = false;

  @override
  void initState() {
    _getImageUrl();
    super.initState();
  }

  void _getImageUrl() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? dishImages = prefs.getString('dishImages');

    if (dishImages == null) {
      prefs.setString('dishImages', jsonEncode({}));
    }
    Map savedDishImages = jsonDecode(prefs.getString('dishImages') ?? '{}');
    if (!savedDishImages.containsKey(widget.imagePath)) {
      NetworkHelper networkHelper = NetworkHelper();
      if (widget.imagePath != null) {
        ProvideImage provideImage = ProvideImage();
        String? url = await provideImage.getImageUrl(widget.imagePath);
        http.Response response = await networkHelper.getData(url);
        if (response.statusCode == 200) {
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
      String dishImages = prefs.getString('dishImages') ?? '{}';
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
        SizedBox(
          width: screenSize.width * 0.2,
          height: screenSize.width * 0.18,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5.0),
            child: _image != null
                ? FadeInImage(
                    fit: BoxFit.cover,
                    placeholder: const AssetImage(
                        'assets/images/no-dish-image-customer.png'),
                    image: MemoryImage(_image),
                  )
                : Image.asset('assets/images/no-dish-image-customer.png',
                    fit: BoxFit.cover),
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

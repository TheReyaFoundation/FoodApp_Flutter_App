import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:foodapp_master/services/provide_image.dart';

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

  @override
  void initState() {
    super.initState();
    _getImageUrl();
  }

  void _getImageUrl() async {
    if (widget.imagePath != null) {
      ProvideImage provideImage = ProvideImage();
      String url = await provideImage.getImageUrl(widget.imagePath);
      setState(() {
        imageUrl = url;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Stack(
      children: [
        Container(
          width: screenSize.width * 0.18,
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

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cricview/services/provide_image.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:cricview/utilities/model_progress_hud.dart';

class CustomerImageSlider extends StatefulWidget {
  CustomerImageSlider({@required this.images});

  final List<String> images;

  @override
  _CustomerImageSliderState createState() => _CustomerImageSliderState();
}

class _CustomerImageSliderState extends State<CustomerImageSlider> {
  List<String> _images = [];
  bool _loading = false;

  initState() {
    super.initState();
    _getImageUrl();
  }

  PageController _sliderController = PageController();
  int _currentPage = 0;

  void _getImageUrl() async {
    setState(() {
      _loading = true;
    });
    if (widget.images != null) {
      ProvideImage provideImage = ProvideImage();
      List<String> urls = await provideImage.getImageUrlList(widget.images);
      if (urls != null) {
        if (this.mounted)
          setState(() {
            _images = urls;
            print(urls);
            _loading = false;
          });
      }
    }
    if (this.mounted)
      setState(() {
        _loading = false;
      });
  }

  @override
  void dispose() {
    _images = [];
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    return ModalProgressHUD(
      inAsyncCall: _loading,
      child: Stack(
        children: [
          Container(
            height: double.infinity,
            child: _images.length > 0
                ? PageView.builder(
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    controller: _sliderController,
                    itemCount: _images.length,
                    itemBuilder: (context, int index) {
                      return Container(
                        child: CachedNetworkImage(
                          imageUrl: _images[index],
                          useOldImageOnUrlChange: false,
                          fit: BoxFit.fitHeight,
                          placeholder: (context, url) => Container(
                              child: Center(
                                  child: SizedBox(
                                      width: 50,
                                      height: 50,
                                      child: CircularProgressIndicator()))),
                          errorWidget: (context, url, error) =>
                              Icon(Icons.error),
                        ),
                      );
                    })
                : Container(
                    width: double.infinity,
                    child: Image.asset(
                      'assets/images/loading-dish-image-customer.png',
                      fit: BoxFit.fitHeight,
                    ),
                  ),
          ),
          Positioned(
            bottom: 5.0,
            left: pWidth / 2 - 19,
            child: _images.length > 1
                ? Row(
                    children: List.generate(_images.length, (index) {
                      return Container(
                        margin: EdgeInsets.all(2.0),
                        width: 10.0,
                        height: 10.0,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? kChefPrimaryColor
                              : Colors.white,
                          shape: BoxShape.circle,
                        ),
                      );
                    }),
                  )
                : Container(),
          ),
        ],
      ),
    );
  }
}

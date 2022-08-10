import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../services/provide_image.dart';
import '../../../../utilities/constants.dart';

class ImageSlider extends StatefulWidget {
  const ImageSlider({required this.images});
  final List<String> images;

  @override
  _ImageSliderState createState() => _ImageSliderState();
}

class _ImageSliderState extends State<ImageSlider> {
  final PageController _sliderController = PageController();
  int _currentPage = 0;
  List<String> _images = [];

  @override
  initState() {
    super.initState();
    _getImageUrl();
  }

  void _getImageUrl() async {
    ProvideImage provideImage = ProvideImage();
    List<String> urls = await provideImage.getImageUrlList(widget.images);
    setState(() {
      _images = urls;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    return Stack(
      children: [
        SizedBox(
          height: double.infinity,
          child: _images.isNotEmpty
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
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Center(child: const CircularProgressIndicator()),
                        errorWidget: (context, url, error) => const Icon(Icons.error),
                      ),
                    );
                  })
              : SizedBox(
                  width: double.infinity,
                  child: Image.asset(
                    'assets/images/no-image.png',
                    fit: BoxFit.cover,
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
                      margin: const EdgeInsets.all(2.0),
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
    );
  }
}

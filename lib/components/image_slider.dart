import 'dart:io';

import 'package:flutter/material.dart';

import '../screens/web_view.dart';
import '../utilities/constants.dart';

class ImageSlider extends StatefulWidget {
  const ImageSlider({super.key});

  @override
  State<ImageSlider> createState() => _ImageSliderState();
}

class _ImageSliderState extends State<ImageSlider> {
  final List<String> _images = [
    'assets/images/home_banner_1.jpg',
    // 'assets/images/home_banner_2.jpg',
  ];

  final PageController _sliderController = PageController();
  int _currentPage = 0;

  bool _hidden = false;

  // void _launchWebsite() async {
  //   const url = 'https://fackitchen.com/';
  //   if (await canLaunch(url)) {
  //     await launch(url, forceWebView: true, enableJavaScript: true);
  //   } else {
  //     throw 'Could not launch $url';
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    // final pWidth = MediaQuery.of(context).size.width;
    final Size screenSize = MediaQuery.of(context).size;
    if (!_hidden) {
      return SizedBox(
        height: screenSize.height * 0.2,
        child: Stack(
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
                        return GestureDetector(
                          onTap: () {
                            // _launchWebsite();
                            if(Platform.isAndroid)
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const WebViewScreen(
                                          pageTitle: "FAC Kitchen",
                                          url: "https://fackitchen.com/",
                                        )));
                          },
                          child: Image.asset(
                            _images[index],
                            fit: BoxFit.cover,
                          ),
                        );
                      })
                  : SizedBox(
                      width: double.infinity,
                      child: Image.asset(
                        'assets/images/no-dish-image-customer.png',
                        fit: BoxFit.cover,
                      ),
                    ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _images.length > 1
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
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
            Positioned(
              right: 2.0,
              child: IconButton(
                onPressed: () {
                  setState(() {
                    _hidden = true;
                  });
                },
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      return const SizedBox();
    }
  }
}

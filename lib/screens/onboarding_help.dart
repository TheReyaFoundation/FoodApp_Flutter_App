import 'package:flutter/material.dart';

import '../utilities/constants.dart';
import '../utilities/intro_slides.dart';

class OnBoardingHelp extends StatefulWidget {
  const OnBoardingHelp({this.role});
  final String? role;
  @override
  _OnBoardingHelpState createState() => _OnBoardingHelpState();
}

class _OnBoardingHelpState extends State<OnBoardingHelp> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            //Content
            Expanded(
              child: PageView.builder(
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                controller: _controller,
                itemCount: OnBoardingSlides().slides.length,
                itemBuilder: (context, int index) {
                  return OnBoardingSlides().slides[index];
                },
              ),
            ),
            const SizedBox(height: 10.0),
            //Rounded scroll indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children:
                  List.generate(OnBoardingSlides().slides.length, (index) {
                return AnimatedContainer(
                  curve: Curves.easeIn,
                  margin: const EdgeInsets.all(5.0),
                  duration: const Duration(milliseconds: 300),
                  height: 12,
                  width: (index == _currentPage) ? 25.0 : 12,
                  decoration: BoxDecoration(
                    color: (index == _currentPage)
                        ? kChefPrimaryColor
                        : Colors.redAccent.shade100,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                );
              }),
            ),
            // const SizedBox(height: 40.0),
            // Container(
            //   decoration: const ShapeDecoration(shape: CircleBorder()),
            //   child: IconButton(
            //     onPressed: () {
            //       Navigator.pop(context);
            //     },
            //     icon: const Icon(
            //       Icons.arrow_back,
            //     ),
            //   ),
            // ),
            const SizedBox(height: 20.0),
          ],
        ),
      ),
    );
  }
}

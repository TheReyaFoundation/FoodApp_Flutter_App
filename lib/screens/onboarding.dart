import 'package:flutter/animation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/intro_slides.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'select_role_screen/select_role_screen.dart';
import 'package:foodapp_master/screens/cricview/index.dart';

class OnBoarding extends StatefulWidget {
  static String id = 'on_boarding_screen';
  final String role;

  OnBoarding({this.role});
  @override
  _OnBoardingState createState() => _OnBoardingState();
}

class _OnBoardingState extends State<OnBoarding> {
  PageController _controller = PageController();
  int _currentPage = 0;
  int _lastSlideIndex = OnBoardingSlides().slides.length - 1;

  void _setHasSeenCustomerIntroFlag() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('hasSeenOnBoarding', true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
            SizedBox(height: 10.0),
            //Rounded scroll indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  //Skip button
                  Visibility(
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    visible: _currentPage != _lastSlideIndex,
                    child: FlatButton(
                      onPressed: () {
                        _controller.animateToPage(
                            OnBoardingSlides().slides.length,
                            duration: Duration(milliseconds: 300),
                            curve: Curves.easeInOutQuint);
                      },
                      child: Text(
                        'Skip',
                        style: theme.textTheme.button,
                      ),
                    ),
                  ),
                  // Circular indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(OnBoardingSlides().slides.length,
                        (index) {
                      return AnimatedContainer(
                        curve: Curves.easeIn,
                        margin: EdgeInsets.all(5.0),
                        duration: Duration(milliseconds: 300),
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
                  //Next button
                  if (_currentPage != _lastSlideIndex)
                    FlatButton(
                      onPressed: () {
                        _controller.nextPage(
                            duration: Duration(milliseconds: 300),
                            curve: Curves.easeInOutQuint);
                      },
                      child: Text(
                        'Next',
                        style: theme.textTheme.button
                            .copyWith(color: kChefPrimaryColor),
                      ),
                    ),
                  //Get started button
                  if (_currentPage == _lastSlideIndex)
                    FlatButton(
                      onPressed: () {
                        _setHasSeenCustomerIntroFlag();
                        Navigator.pushNamedAndRemoveUntil(
                            context, CricViewMainScreen.id, (route) => false);
                      },
                      child: Text(
                        'Get Started',
                        style: theme.textTheme.button
                            .copyWith(color: kChefPrimaryColor),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 10.0),
          ],
        ),
      ),
    );
  }
}

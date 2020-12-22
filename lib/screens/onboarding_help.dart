import 'package:flutter/animation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'file:///C:/Users/Jayant%20Dhingra/Desktop/grevity/nexgen/FoodApp_Flutter_App/lib/screens/select_role_screen/select_role_screen.dart';
import 'package:foodapp_master/utilities/chef_intro_slides.dart';
import 'package:foodapp_master/utilities/constants.dart';

import 'package:foodapp_master/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnBoardingHelp extends StatefulWidget {
  OnBoardingHelp({this.role});
  final String role;
  @override
  _OnBoardingHelpState createState() => _OnBoardingHelpState();
}

class _OnBoardingHelpState extends State<OnBoardingHelp> {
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children:
                  List.generate(OnBoardingSlides().slides.length, (index) {
                return AnimatedContainer(
                  curve: Curves.easeIn,
                  margin: EdgeInsets.all(5.0),
                  duration: Duration(milliseconds: 300),
                  height: 12,
                  width: (index == _currentPage) ? 25.0 : 12,
                  decoration: BoxDecoration(
                    color: (index == _currentPage)
                        ? kPrimaryColor
                        : Colors.redAccent.shade100,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                );
              }),
            ),
            SizedBox(height: 40.0),
            Container(
              decoration: ShapeDecoration(shape: CircleBorder()),
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: Icon(
                  Icons.arrow_back,
                ),
              ),
            ),
            SizedBox(height: 20.0),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/animation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/chef_intro_slides.dart';
import 'package:foodapp_master/utilities/constants.dart';

import 'package:foodapp_master/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConsumerIntro extends StatefulWidget {
  ConsumerIntro({this.role});
  final String role;
  @override
  _ConsumerIntroState createState() => _ConsumerIntroState();
}

void _setHasSeenCustomerIntroFlag() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  prefs.setBool('hasSeenCustomerIntro', true);
}

class _ConsumerIntroState extends State<ConsumerIntro> {
  PageController _controller = PageController();
  int _currentPage = 0;
  int _lastSlideIndex = OnBoardingSlides().slides.length - 1;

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
            SizedBox(height: 30.0),
            //Button
            FlatButton(
              onPressed: () {
                if (_currentPage == _lastSlideIndex) {
                  _setHasSeenCustomerIntroFlag();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) {
                      return LoginScreen(
                        role: widget.role,
                      );
                    }),
                  );
                } else {
                  _controller.nextPage(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOutQuint);
                }
              },
              textColor: Colors.white,
              color: kPrimaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: AnimatedContainer(
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(vertical: 15.0),
                height: 50.0,
                width: (_currentPage == _lastSlideIndex) ? 200.0 : 130.0,
                duration: Duration(milliseconds: 300),
                curve: Curves.easeIn,
                child: (_currentPage == _lastSlideIndex)
                    ? Text('GET STARTED')
                    : Text('NEXT'),
              ),
            ),
            SizedBox(height: 20.0),
          ],
        ),
      ),
    );
  }
}

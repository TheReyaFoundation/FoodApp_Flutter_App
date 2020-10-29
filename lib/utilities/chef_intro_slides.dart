import 'package:flutter/material.dart';
import 'package:foodapp_master/classes/intro_slides.dart';

class OnBoardingSlides {
  List<Widget> slides = [
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onbarding1@3x.png',
      title: 'Homemade food',
      description:
          'Explore trusted and skilled chefs cooking freshly prepared, mouth-watering dishes near you using our multiple search options.',
    ),
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onbarding2@3x.png',
      title: 'Build a relationship for life',
      description:
          'Refer Chef or Customer and earn rewards for each transaction, for a life time.',
    ),
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onbarding3@3x.png',
      title: 'Secure Wallet Gateway',
      description:
          'The referral rewards are safe and secure in your personal wallet. Transfer your earnings with ease anytime.',
    ),
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onbarding4@3x.png',
      title: 'Navigating the App',
      description:
          'Navigating the app is extremely simple with well thought page layouts.',
    ),
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onbarding5@3x.png',
      title: 'Increase your Reach',
      description:
          'Improve your visibility way beyond your society premises and your own contact list.',
    ),
  ];
}

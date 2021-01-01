import 'package:flutter/material.dart';
import 'package:foodapp_master/classes/intro_slides.dart';

class OnBoardingSlides {
  List<Widget> slides = [
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onbarding1@3x.gif',
      title: 'Homemade Food',
      description:
          'Discover local homebased Star Chefs in your neighborhood & let them do the cooking for you!',
    ),
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onbarding2@3x.gif',
      title: 'Curbside Pickup',
      description:
          'Browse unique menus, order, pickup and sell food in your local community.',
    ),
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onbarding3@3x.gif',
      title: 'Safety Precautions for you',
      description:
          'Eat Healthy & Eat Safe! Highly sanitized kitchens for a great meal!',
    ),
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onbarding4@3x.gif',
      title: 'Unlimited Income',
      description:
          'Make Unlimited income by referring Chef’s, foodie\'s in your social network!',
    ),
  ];
}

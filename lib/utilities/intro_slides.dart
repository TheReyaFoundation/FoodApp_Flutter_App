import 'package:flutter/material.dart';
import 'package:cricview/classes/intro_slides.dart';

class OnBoardingSlides {
  List<Widget> slides = [
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onboarding1@3x.png',
      title: 'Biggest E-Mall in India',
      description:
          'Biggest & only e-mall of India. We bring the best cricket Equipment at you doorstep',
    ),
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onboarding2@3x.png',
      title: 'News & Updates',
      description:
          'Follow LIVE Cricket score with Cricview',
    ),
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onboarding3@3x.png',
      title: 'Come and Play',
      description:
          'Play cricket Tambola and win attractive cash prizes',
    ),
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onboarding4@3x.png',
      title: 'Talent Hunt',
      description:
          "India's biggest Cricket Talent Hunt. Register for it now to show your talent.",
    ),
    IntroSlide(
      imagePath: 'assets/images/onboarding/Onboarding5@3x.png',
      title: 'Academies',
      description: "We connect & enroll you in India and International academies with accredited ICC coach and a member of Cricket Coaches India, Australia, New Zealand",
    ),
  ];
}

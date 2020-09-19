import 'package:flutter/material.dart';
import 'package:foodapp_master/classes/intro_slides.dart';

class ChefIntroSlides {
  List<Widget> slides = [
    IntroSlide(
      imagePath: 'assets/images/chef_intro/slider1.png',
      title: 'CREATE YOUR PROFILE FOR SELLING DISH',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
    ),
    IntroSlide(
      imagePath: 'assets/images/chef_intro/slider2.png',
      title: 'TRACK YOUR EARNING & EXPENSE',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
    ),
    IntroSlide(
      imagePath: 'assets/images/chef_intro/slider3.png',
      title: 'SHARE YOUR MENU WITH YOUR FAVOURITE',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
    )
  ];
}

import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';

class TopAppBar extends StatelessWidget {
  TopAppBar({this.title, this.icon, this.color});

  final String title;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Container(
      width: screenSize.width,
      color: color ?? kCustomerPrimaryColor,
      child: Padding(
        padding:
            EdgeInsets.only(top: 20.0, right: 20.0, bottom: 15.0, left: 20.0),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: 50.0,
                child: Image.asset('assets/images/logo-white@3x.png'),
              ),
              SizedBox(height: 15.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4.0),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 18.0,
                    ),
                  ),
                  SizedBox(width: 5.0),
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Calibre',
                      fontWeight: FontWeight.w500,
                      fontSize: 18.0,
                      color: Colors.white,
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

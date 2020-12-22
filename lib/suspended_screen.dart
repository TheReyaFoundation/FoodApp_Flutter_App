import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SuspendedScreen extends StatelessWidget {

  // _openEmail() async {
  //   const url = 'mailto:support@fac1world.com?subject=Contact From FOOD APP';
  //   if (await canLaunch(url)) {
  //     await launch(url);
  //   } else {
  //     throw 'Could not launch $url';
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Your account has been suspended',
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10.0),
            Text('Please contact on the given Email ID for more information'),
            SizedBox(height: 5.0),
            Text(
              'support@fac1world.com',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10.0),
          ],
        ),
      ),
    );
  }
}

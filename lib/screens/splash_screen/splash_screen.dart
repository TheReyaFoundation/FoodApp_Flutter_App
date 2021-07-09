import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:cricview/screens/splash_screen/splash_screen_functions.dart';
// import 'package:upgrader/upgrader.dart';

class SplashScreen extends StatefulWidget {
  static String id = 'splash_screen';
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    loadNextScreen(context);
  }

  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: double.infinity,
            width: double.infinity,
            child: Image.asset("assets/images/splash_screen.png",fit: BoxFit.fill,),
          ),
          // Center(
          //   child: SpinKitWanderingCubes(
          //     color: Colors.orange,
          //     size: 50.0,
          //   ),
          // ),
        ],
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     body: UpgradeAlert(
  //       child: Container(
  //         height: double.infinity,
  //         width: double.infinity,
  //         child: Stack(
  //           fit: StackFit.expand,
  //           children: [
  //             Image.asset(
  //               'assets/icons/splash_background.png',
  //               fit: BoxFit.fill,
  //             ),
  //             Opacity(
  //               opacity: 0.75,
  //               child: Container(
  //                 height: double.infinity,
  //                 width: double.infinity,
  //                 decoration: BoxDecoration(
  //                   gradient: LinearGradient(
  //                       colors: [
  //                         Color.fromRGBO(62 ,46, 213,1),
  //                         Color.fromRGBO(212 ,14, 81,1),
  //                       ],
  //                     begin: Alignment.topCenter,
  //
  //                   )
  //                 ),
  //               ),
  //             ),
  //             Image.asset(
  //               'assets/images/splash_image.png',
  //             ),
  //             SpinKitWanderingCubes(
  //               color: Colors.orange,
  //               size: 50.0,
  //             )
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
}

// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:foodapp_master/models/dish_model.dart';
// import 'package:foodapp_master/utilities/constants.dart';
// import 'package:intl/intl.dart';
//
// const KTextStyle = TextStyle(
//     color: kCustomerPrimaryColor,
//     fontFamily: 'Calibre',
//     fontSize: 15.0,
//     fontWeight: FontWeight.w500);

// class OrderTimeLeftText extends StatefulWidget {
//   OrderTimeLeftText({
//     @required this.dish,
//   });
//
//   final DishModel dish;
//
//   @override
//   _OrderTimeLeftTextState createState() => _OrderTimeLeftTextState();
// }
//
// class _OrderTimeLeftTextState extends State<OrderTimeLeftText> {
//   String timeLeft = '00:00';
//   Timer _timer;
//   initState() {
//     super.initState();
//     _timer = Timer.periodic(Duration(seconds: 1), (timer) {
//       setState(() {
//         timeLeft = _calculateTimeLeft();
//       });
//     });
//   }
//
//   String _calculateTimeLeft() {
//     var timeLeft = widget.dish.orderCloseDateTime;
//
//     DateTime timeNow = DateTime.now();
//     var format = DateFormat("h:mma, dd MMMM yyyy");
//     var supplyEndTime = format.parse(timeLeft);
//     var timeRemaining = supplyEndTime.difference(timeNow).toString().split(':');
//     String rHour = timeRemaining[0];
//     String rMinute = timeRemaining[1];
//     String formattedTimeLeft = '${rHour}:${rMinute}';
//     return formattedTimeLeft;
//   }
//
//   bool isClosed() {
//     if (timeLeft.contains('-')) {
//       return true;
//     } else {
//       return false;
//     }
//   }
//
//   @override
//   void dispose() {
//     super.dispose();
//     // if (_timer != null) {
//     //   _timer.cancel();
//     // }
//     _timer.cancel();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final Size screenSize = MediaQuery.of(context).size;
//     return isClosed() != true
//         ? Row(
//             children: [
//               Padding(
//                 padding: EdgeInsets.only(bottom: 5.0),
//                 child: Icon(
//                   Icons.watch_later,
//                   color: theme.primaryColor,
//                   size: 15.0,
//                 ),
//               ),
//               SizedBox(width: 5.0),
//               Text(
//                 timeLeft,
//                 style: TextStyle(
//                     fontWeight: FontWeight.w500,
//                     fontSize: screenSize.width * 0.03,
//                     color: theme.primaryColor),
//               ),
//               SizedBox(width: 5.0),
//               Text(
//                 'Time left to order',
//                 style: TextStyle(
//                     fontSize: screenSize.width * 0.026,
//                     fontWeight: FontWeight.w500),
//               ),
//             ],
//           )
//         : Text(
//             'closed',
//             style: theme.textTheme.headline3.copyWith(color: Colors.red),
//           );
//   }
// }

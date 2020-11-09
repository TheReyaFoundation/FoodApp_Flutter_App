import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/name_avatar.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/screens/customer/referral_detail_screen.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:provider/provider.dart';
import 'package:strings/strings.dart';

class ReferredUserCard extends StatelessWidget {
  const ReferredUserCard({
    @required this.name,
    @required this.amount,
    this.accentColor,
    @required this.userId,
    this.userType,
    Key key,
  }) : super(key: key);

  final String name;
  final String amount;
  final Color accentColor;
  final String userId;
  final String userType;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 50.0,
          height: 50.0,
          child: NameAvatar(
            color:
                userType == 'customer' ? kCustomerPrimaryColor : kPrimaryColor,
            name: name,
          ),
        ),
        SizedBox(width: 15.0),
        Expanded(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    camelize(name),
                    style: kDishTitleTextStyle,
                  ),
                  // Text(
                  //   'Total Amount Earned',
                  //   style: TextStyle(fontSize: 10.0),
                  // ),
                  // SizedBox(height: 2.0),
                  // Text('${countryDataModel.currency} $amount',
                  //     style: TextStyle(
                  //         fontSize: 12.0,
                  //         fontWeight: FontWeight.w500,
                  //         color: accentColor ?? kCustomerPrimaryColor))
                ],
              ),
              // Spacer(),
              // Column(
              //   children: [
              //     IconButton(
              //       onPressed: () {
              //         Navigator.push(
              //             context,
              //             CupertinoPageRoute(
              //                 builder: (context) => ReferralDetailScreen()));
              //       },
              //       icon: Icon(
              //         Icons.arrow_forward,
              //         color: accentColor ?? kCustomerPrimaryColor,
              //       ),
              //     )
              //   ],
              // )
            ],
          ),
        )
      ],
    );
  }
}

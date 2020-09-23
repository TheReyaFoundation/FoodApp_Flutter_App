import 'package:flutter/material.dart';
import 'package:foodapp_master/components/dish_rating_icon_text.dart';
import 'package:foodapp_master/components/dish_search_header.dart';
import 'package:foodapp_master/utilities/constants.dart';

import 'kitchen_screen.dart';

class CustomerFavKitchenScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      body: Column(
        children: [
          DishSearchHeader(
            customerAddress: 'loading',
            onSearch: (value) {},
          ),
          SizedBox(height: 31.0),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                    left: 20.0, top: 20.0, bottom: 20.0, right: 20.0),
                child: Container(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Personalized Kitchen',
                        style: TextStyle(
                          fontFamily: 'Calibre',
                          fontWeight: FontWeight.w500,
                          fontSize: screenSize.width * 0.05,
                        ),
                      ),
                      Text(
                        'Your handpicked chefs',
                        style: TextStyle(
                            fontSize: screenSize.width * 0.045,
                            fontFamily: 'Calibre',
                            fontWeight: FontWeight.w500,
                            color: Color.fromRGBO(147, 159, 174, 1)),
                      ),
                      SizedBox(height: 20.0),
                      // KitchenCard(),

                      // Padding(
                      //   padding: EdgeInsets.symmetric(vertical: 5.0),
                      //   child: Divider(),
                      // ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 50.0),
                          child: Column(
                            children: [
                              Icon(
                                Icons.restaurant_menu,
                                color: Colors.black12,
                                size: 100.0,
                              ),
                              Text(
                                'No Chefs Added',
                                style: kSecondaryLabelStyle,
                              )
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class KitchenCard extends StatelessWidget {
  const KitchenCard({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 70.0,
          height: 70.0,
          child: CircleAvatar(
            backgroundImage: AssetImage('assets/images/chef_avatar.jpg'),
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
                    'Amit Desai\'s Kitchen',
                    style: kDishTitleTextStyle,
                  ),
                  Text(
                    'Speciality',
                    style: kCustomerSmallHighlightTextStyle,
                  ),
                  Text(
                    'Mughlai, Chinese, Italian',
                    style: kSecondaryLabelStyle,
                  ),

                  // Row(
                  //   children: [
                  //     DishRatingIconText(),
                  //     Spacer(),
                  //     IconButton(
                  //       onPressed: () {
                  //         Navigator.push(
                  //             context,
                  //             MaterialPageRoute(
                  //                 builder: (context) => KitchenScreen()));
                  //       },
                  //       icon: Icon(
                  //         Icons.arrow_forward,
                  //         color: kCustomerPrimaryColor,
                  //       ),
                  //     )
                  //   ],
                  // )
                ],
              ),
              Spacer(),
              Column(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => KitchenScreen()));
                    },
                    icon: Icon(
                      Icons.arrow_forward,
                      color: kCustomerPrimaryColor,
                    ),
                  )
                ],
              )
            ],
          ),
        )
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:foodapp_master/components/customer_image_slider.dart';
import 'package:foodapp_master/components/customer_pickup_time_card.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/order_time_left_text.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/screens/customer/customer_cart_screen.dart';
import 'package:foodapp_master/utilities/cart_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:provider/provider.dart';

class CustomerDishDetailScreen extends StatelessWidget {
  CustomerDishDetailScreen({@required this.dish});

  final DishModel dish;

  @override
  Widget build(BuildContext context) {
    final pHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            iconTheme: IconThemeData(
              color: Colors.white,
            ),
            pinned: true,
            title: Text(''),
            expandedHeight: pHeight * 0.35,
            flexibleSpace: CustomerImageSlider(
              images: dish.images.length > 0 ? dish.images : [],
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dish.productName ?? '',
                            style: kHeadTextStyle,
                          ),
                          OrderTimeLeftText(
                            dish: dish,
                          ),
                        ],
                      ),
                      Spacer(),
                      Column(
                        children: [
                          // DishRatingIconText(),
                          SizedBox(height: 10.0),
                          Text(
                            '₹ ${dish.price}/${dish.dishPriceType}',
                            style: kHeadTextStyle,
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                CustomerPickupTimeCard(dish: dish),
                // Padding(
                //   padding: EdgeInsets.only(top: 20.0, left: 20.0, right: 20.0),
                //   child: Text(
                //     'Chef Jitendra Jha',
                //     style: TextStyle(
                //       fontFamily: 'Calibre',
                //       fontSize: 20.0,
                //       fontWeight: FontWeight.w500,
                //     ),
                //   ),
                // ),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(20.0),
                    child: Text(
                      '''Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially unchanged. It was popularised in the 1960s with the release of Letraset sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like Aldus PageMaker including versions of Lorem Ipsum. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially unchanged. It was popularised in the 1960s with the release of Letraset sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like Aldus PageMaker including versions of Lorem Ipsum.''',
                      style: TextStyle(
                          fontFamily: 'Calibre',
                          fontWeight: FontWeight.w500,
                          fontSize: 16.0),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.only(bottom: 20.0),
                  child: Center(
                    child: LargeButton(
                      color: kCustomerPrimaryColor,
                      text: 'PLACE ORDER',
                      onPressed: () {
                        context.read<CartData>().addToCart(dish: dish);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CustomerCartScreen(),
                            ));
                      },
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

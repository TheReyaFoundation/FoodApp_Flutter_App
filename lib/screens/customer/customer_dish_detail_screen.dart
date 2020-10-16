import 'package:flutter/material.dart';
import 'package:foodapp_master/components/customer_image_slider.dart';
import 'package:foodapp_master/components/customer_pickup_time_card.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/order_time_left_text.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/utilities/cart_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:provider/provider.dart';

class CustomerDishDetailScreen extends StatefulWidget {
  CustomerDishDetailScreen({@required this.dish});

  final DishModel dish;

  @override
  _CustomerDishDetailScreenState createState() =>
      _CustomerDishDetailScreenState();
}

class _CustomerDishDetailScreenState extends State<CustomerDishDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final pHeight = MediaQuery.of(context).size.height;
    final CountryDataModel countryDataModel =
        Provider.of<CountryDataModel>(context);
    return ChangeNotifierProvider<CartData>(
      create: (context) => CartData(),
      child: Consumer<CartData>(
        builder: (context, data, child) {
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
                    images:
                        widget.dish.images.length > 0 ? widget.dish.images : [],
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
                                  widget.dish.productName ?? '',
                                  style: kHeadTextStyle,
                                ),
                                OrderTimeLeftText(
                                  dish: widget.dish,
                                ),
                              ],
                            ),
                            Spacer(),
                            Column(
                              children: [
                                // DishRatingIconText(),
                                SizedBox(height: 10.0),
                                Text(
                                  '${countryDataModel?.currency} ${widget.dish.price}/${widget.dish.dishPriceType}',
                                  style: kHeadTextStyle,
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                      CustomerPickupTimeCard(dish: widget.dish),
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.all(20.0),
                          child: Text(
                            '''${widget.dish.description}''',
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
                              data.addToCart(dish: widget.dish);
                              Navigator.pop(context);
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
        },
      ),
    );
  }
}

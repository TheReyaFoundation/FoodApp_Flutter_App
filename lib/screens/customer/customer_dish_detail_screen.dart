import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:foodapp_master/components/customer_image_slider.dart';
import 'package:foodapp_master/components/customer_pickup_time_card.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/order_time_left_text.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/providers/cart_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:provider/provider.dart';
import 'package:strings/strings.dart';
import 'package:toast/toast.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:foodapp_master/components/dish_rating_icon_text.dart';
import 'customer_cart_screen.dart';

class CustomerDishDetailScreen extends StatefulWidget {
  CustomerDishDetailScreen({@required this.dish});

  final DishModel dish;

  @override
  _CustomerDishDetailScreenState createState() =>
      _CustomerDishDetailScreenState();
}

class _CustomerDishDetailScreenState extends State<CustomerDishDetailScreen> {
  int _getAddedItemCount(DishModel dish) {
    Map cart = context.read<CartData>().cart;
    if (cart != null && cart.length > 0) {
      var cartItems = cart.values;
      for (Map dishItem in cartItems) {
        if (dishItem['dish'].productOfferingId == dish.productOfferingId) {
          return dishItem['count'];
        }
      }
      return 0;
    } else {
      return 0;
    }
  }

  void _addToCart(DishModel dish) {
    int itemRemaining = dish.servingCount - dish.totalQuantitySold;
    int _count = _getAddedItemCount(dish);
    if (_count + 1 <= itemRemaining) {
      if (_canAddDish(dish)) {
        context.read<CartData>().addToCart(dish: dish);
        Toast.show('Item added to cart'.tr(), context,
            duration: Toast.LENGTH_LONG, backgroundColor: Colors.green);
        Navigator.pop(context);
      } else {
        Toast.show(
            'Can\'t add to cart as the supply time is different. Please try again after purchasing the previous item'
                .tr(),
            context,
            duration: Toast.LENGTH_LONG);
      }
    } else {
      Toast.show('Out of stock'.tr(), context, duration: Toast.LENGTH_LONG);
    }
  }

  bool _canAddDish(DishModel dish) {
    Map cart = context.read<CartData>().cart;
    var format = DateFormat("h:mma, dd MMMM yyyy");
    DateTime currentDishSupplyStartTime =
        format.parse(dish.dishSupplyStartDateTime);
    String currentDishId = dish.productOfferingId;
    if (cart != null && cart.length > 0) {
      for (Map cartDish in cart.values) {
        var format = DateFormat("h:mma, dd MMMM yyyy");
        DateTime supplyStartTime =
            format.parse(cartDish['dish'].dishSupplyStartDateTime);
        if (cartDish['dish'].userId != dish.userId) {
          return true;
        }
        if (cartDish['dish'].productOfferingId == currentDishId) {
          return true;
        }
        if (currentDishSupplyStartTime.isAtSameMomentAs(supplyStartTime)) {
          if (cartDish['dish'].userId == dish.userId) {
            return true;
          }
        }
      }
      return false;
    } else {
      return true;
    }
  }

  void _openMap() async {
    final availableMaps = await MapLauncher.installedMaps;

    await availableMaps.first.showMarker(
      coords: Coords(double.parse(widget.dish.pickupLocation.lat),
          double.parse(widget.dish.pickupLocation.long)),
      title: widget.dish.supplyLocation,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pHeight = MediaQuery.of(context).size.height;
    final pWidth = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text("Product Details"),
          actions: [
            IconButton(
              icon: Icon(
                Icons.shopping_cart,
                color: Colors.white,
              ),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) {
                  return CustomerCartScreen();
                }));
              },
            )
          ],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              children: [
                Expanded(
                    child: ListView(
                  // crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: pHeight * 0.35,
                      child: Stack(
                        children: [
                          CustomerImageSlider(
                            images: widget.dish.images.length > 0
                                ? widget.dish.images
                                : [],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Container(
                                width: 50,
                                height: 50,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '73%',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18
                                        ),
                                      ),
                                      Text(
                                        'Off',
                                        style: TextStyle(
                                          color: Colors.white,
                                            fontSize: 14
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                decoration: BoxDecoration(
                                    // borderRadius: BoxShape.circular
                                  shape: BoxShape.circle,
                                    color: Color(0xFF8B0000)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      padding: EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Container(
                            width: pWidth,
                            child: Text(
                              camelize(widget.dish.productName) ?? '',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          SizedBox(height: 20.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '\u20B9389',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 3,
                                  ),
                                  Text(
                                    '\u20B91499',
                                    style: TextStyle(
                                        fontSize: 16,
                                        decoration: TextDecoration.lineThrough,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey),
                                  ),
                                  SizedBox(
                                    width: 3,
                                  ),
                                  Text(
                                    '73% off',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green),
                                  )
                                ],
                              ),
                              SizedBox(height: 10.0),
                              DishRatingIconText("4.9"),
                            ],
                          )
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pickup Location:',
                            style: theme.textTheme.headline3,
                          ).tr(),
                          Row(
                            children: [
                              Container(
                                width: pWidth * 0.6,
                                child: Text(
                                  widget.dish.supplyLocation,
                                  style: TextStyle(
                                    fontSize: 14.0,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: FaIcon(
                                  FontAwesomeIcons.directions,
                                  color: kCustomerPrimaryColor,
                                ),
                                onPressed: () {
                                  _openMap();
                                },
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.0),
                    // CustomerPickupTimeCard(dish: widget.dish),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Highlights:',
                              style: theme.textTheme.headline3,
                            ).tr(),
                            Text(
                              '''${widget.dish.description}''',
                              style: TextStyle(
                                  fontWeight: FontWeight.w500, fontSize: 16.0),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )),
                Container(
                  height: pHeight * 0.075,
                  decoration: BoxDecoration(boxShadow: [
                    new BoxShadow(
                      color: Colors.grey,
                      blurRadius: 20.0,
                    ),
                  ]),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          _addToCart(widget.dish);
                        },
                        child: Container(
                          width: pWidth / 2,
                          color: Colors.white,
                          child: Center(
                              child: Text(
                            'ADD TO CART',
                            style: TextStyle(
                              color: Colors.black,
                            ),
                          )),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          _addToCart(widget.dish);
                          Navigator.push(context,
                              MaterialPageRoute(builder: (_) {
                            return CustomerCartScreen();
                          }));
                        },
                        child: Container(
                          width: pWidth / 2,
                          color: Colors.deepOrange,
                          child: Center(
                              child: Text(
                            'BUY NOW',
                            style: TextStyle(
                              color: Colors.black,
                            ),
                          )),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Padding(
            //   padding: const EdgeInsets.all(15.0),
            //   child: Align(
            //     alignment: Alignment.topRight,
            //     child: Container(
            //       width: 65,
            //       height: 65,
            //       child: Icon(Icons.shopping_cart),
            //       decoration: BoxDecoration(
            //         borderRadius: BorderRadius.circular(50),
            //         color: Colors.deepOrange
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

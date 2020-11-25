import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:foodapp_master/components/customer_image_slider.dart';
import 'package:foodapp_master/components/customer_pickup_time_card.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/order_time_left_text.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/utilities/cart_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:provider/provider.dart';
import 'package:strings/strings.dart';
import 'package:toast/toast.dart';
import 'package:easy_localization/easy_localization.dart';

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
    print('item remaining: $itemRemaining');
    print('total quantity: ${dish.servingCount}');
    int _count = _getAddedItemCount(dish);
    print(_count);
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
    final pHeight = MediaQuery.of(context).size.height;
    final pWidth = MediaQuery.of(context).size.width;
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
              images: widget.dish.images.length > 0 ? widget.dish.images : [],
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: pWidth * 0.50,
                            child: Text(
                              camelize(widget.dish.productName) ?? '',
                              style: TextStyle(
                                fontFamily: 'Calibre',
                                fontWeight: FontWeight.w500,
                                fontSize: pWidth * 0.053,
                              ),
                            ),
                          ),
                          OrderTimeLeftText(
                            dish: widget.dish,
                          ),
                          SizedBox(height: 20.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order Before:',
                                style: kPrimaryLabelStyle,
                              ),
                              Text(
                                '${widget.dish.orderCloseDateTime}',
                                style: kSecondaryLabelStyle,
                              )
                            ],
                          )
                        ],
                      ),
                      Spacer(),
                      Column(
                        children: [
                          // DishRatingIconText(),
                          SizedBox(height: 10.0),
                          Text(
                            '${widget.dish.currency ?? '...'} ${widget.dish.priceWithCommission}/${widget.dish.dishPriceType}',
                            style:
                                TextStyle(fontSize: 17, fontFamily: 'Calibre'),
                          ),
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
                        style: TextStyle(
                          fontFamily: 'Calibre',
                          fontSize: 14.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ).tr(),
                      Row(
                        children: [
                          Container(
                            width: pWidth * 0.6,
                            child: Text(
                              widget.dish.supplyLocation,
                              style: TextStyle(
                                fontFamily: 'Calibre',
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
                      text: 'ADD TO CART'.tr(),
                      onPressed: () {
                        _addToCart(widget.dish);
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

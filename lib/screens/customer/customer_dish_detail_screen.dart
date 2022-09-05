import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:provider/provider.dart';
import 'package:stringr/stringr.dart';

import '../../components/customer_image_slider.dart';
import '../../components/customer_pickup_time_card.dart';
import '../../components/large_button.dart';
import '../../components/order_time_left_text.dart';
import '../../models/dish_model.dart';
import '../../providers/cart_data.dart';
import '../../utilities/constants.dart';

class CustomerDishDetailScreen extends StatefulWidget {
  const CustomerDishDetailScreen({super.key, required this.dish});

  final DishModel dish;

  @override
  State<CustomerDishDetailScreen> createState() =>
      _CustomerDishDetailScreenState();
}

class _CustomerDishDetailScreenState extends State<CustomerDishDetailScreen> {
  int _getAddedItemCount(DishModel dish) {
    Map cart = context.read<CartData>().cart;
    if (cart.isNotEmpty) {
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
    int itemRemaining = (dish.servingCount) - (dish.totalQuantitySold as int);
    int count = _getAddedItemCount(dish);
    if (count + 1 <= itemRemaining) {
      if (_canAddDish(dish)) {
        context.read<CartData>().addToCart(dish: dish);
        Fluttertoast.showToast(
            msg: 'Item added to cart'.tr(),
            toastLength: Toast.LENGTH_LONG,
            backgroundColor: Colors.green);
        Navigator.pop(context);
      } else {
        Fluttertoast.showToast(
            msg:
                'Can\'t add to cart as the supply time is different. Please try again after purchasing the previous item'
                    .tr(),
            toastLength: Toast.LENGTH_LONG);
      }
    } else {
      Fluttertoast.showToast(
          msg: 'Out of stock'.tr(), toastLength: Toast.LENGTH_LONG);
    }
  }

  bool _canAddDish(DishModel dish) {
    Map cart = context.read<CartData>().cart;
    var format = DateFormat("h:mma, dd MMMM yyyy");
    DateTime currentDishSupplyStartTime =
        format.parse(dish.dishSupplyStartDateTime);
    String currentDishId = dish.productOfferingId;
    if (cart.isNotEmpty) {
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
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            iconTheme: const IconThemeData(
              color: Colors.white,
            ),
            pinned: true,
            title: const Text(''),
            expandedHeight: pHeight * 0.35,
            flexibleSpace: CustomerImageSlider(
              images: widget.dish.images.isNotEmpty ? widget.dish.images : [],
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: pWidth * 0.50,
                            child: Text(
                              widget.dish.productName.camelCase(),
                              style: theme.textTheme.bodyText1,
                            ),
                          ),
                          OrderTimeLeftText(
                            dish: widget.dish,
                          ),
                          const SizedBox(height: 20.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order Before:',
                                style: theme.textTheme.headline3,
                              ),
                              Text(
                                '${widget.dish.orderCloseDateTime}',
                                style: theme.textTheme.headline3!
                                    .copyWith(color: kLightColor),
                              )
                            ],
                          )
                        ],
                      ),
                      const Spacer(),
                      Column(
                        children: [
                          // DishRatingIconText(),
                          const SizedBox(height: 10.0),
                          Text(
                            '${widget.dish.currency ?? '...'} ${widget.dish.priceWithCommission}/${widget.dish.dishPriceType}',
                            style: theme.textTheme.bodyText1,
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pickup Location:',
                        style: theme.textTheme.headline3,
                      ).tr(),
                      Row(
                        children: [
                          SizedBox(
                            width: pWidth * 0.6,
                            child: Text(
                              widget.dish.supplyLocation,
                              style: const TextStyle(
                                fontSize: 14.0,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const FaIcon(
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
                const SizedBox(height: 10.0),
                CustomerPickupTimeCard(dish: widget.dish),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      widget.dish.description,
                      style: const TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 16.0),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.only(bottom: 20.0),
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

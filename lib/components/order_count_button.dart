import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';

import '../models/dish_model.dart';
import '../providers/cart_data.dart';

class OrderCountButton extends StatefulWidget {
  const OrderCountButton({super.key, required this.dish});
  final DishModel dish;
  @override
  State<OrderCountButton> createState() => _OrderCountButtonState();
}

class _OrderCountButtonState extends State<OrderCountButton> {
  //get all the items count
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

  //add to cart
  void _addToCart(DishModel dish) {
    int itemRemaining = (dish.servingCount) - (dish.totalQuantitySold as int);
    int count = _getAddedItemCount(dish);
    if (count + 1 <= itemRemaining) {
      if (true) {
        context
            .read<CartData>()
            .setCurrency(currency: dish.currency ?? '₹', isListen: true);
        String addedCurrency = context.read<CartData>().currency;
        if (dish.currency == addedCurrency) {
          context.read<CartData>().addToCart(dish: dish);
          Fluttertoast.showToast(
              msg: 'Item added to cart'.tr(),
              toastLength: Toast.LENGTH_LONG,
              backgroundColor: Colors.green);
        } else {
          Fluttertoast.showToast(
              msg: 'Can\'t add multiple currencies to the cart'.tr(),
              toastLength: Toast.LENGTH_LONG);
        }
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

  //dish supply time has to be same or near 10 min in order to add multiple dishes
  //this might be implemented later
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
        Duration difference =
            currentDishSupplyStartTime.difference(supplyStartTime);
        // Duration oppositeDifference =
        //     currentDishSupplyStartTime.difference(supplyStartTime);
        // // // print('time delay: ${difference.inMinutes.abs()}');
        if (difference.inMinutes.abs() < 20) {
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

  void _removeFromCart(screenContext, dish) {
    var cartItem =
        context.read<CartData>().savedCart[widget.dish.productOfferingId];
    if (cartItem != null) {
      var count = context
          .read<CartData>()
          .savedCart[widget.dish.productOfferingId]['count'];
      if (count == 1) {
        _removeDish(screenContext, dish);
      } else {
        context.read<CartData>().removeFromCart(dish: dish);
        Fluttertoast.showToast(
            msg: 'Item removed from cart'.tr(),
            toastLength: Toast.LENGTH_LONG,
            backgroundColor: Colors.orange);
      }
    }
  }

  void _removeDish(screenContext, dish) {
    showDialog<void>(
      context: screenContext,
      barrierDismissible: false, // user must tap button!
      builder: (screenContext) {
        return ChangeNotifierProvider(
          create: (screenContext) => CartData(),
          child: AlertDialog(
            title: const Text('Are you sure?').tr(),
            content: SingleChildScrollView(
              child: ListBody(
                children: <Widget>[
                  const Text(
                          'If confirmed this dish will be removed from the cart.')
                      .tr(),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(screenContext).pop();
                },
              ),
              TextButton(
                child: const Text('Confirm'),
                onPressed: () {
                  context.read<CartData>().removeFromCart(dish: dish);
                  Fluttertoast.showToast(
                      msg: 'Item removed from cart'.tr(),
                      toastLength: Toast.LENGTH_LONG,
                      backgroundColor: Colors.orange);
                  Navigator.of(screenContext).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(width: 0.5),
          borderRadius: BorderRadius.circular(5.0)),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              _removeFromCart(context, widget.dish);
            },
            child: Container(
              padding: const EdgeInsets.all(4.0),
              child: const Icon(
                Icons.remove,
                size: 16.0,
                color: Colors.red,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.only(
                left: 10.0, right: 10.0, top: 4.0, bottom: 1.0),
            decoration: const BoxDecoration(
                border: Border.symmetric(vertical: BorderSide(width: 0.5))),
            child: Consumer<CartData>(
              builder: (context, cartData, child) {
                Map cart = cartData.savedCart;
                if (cart.containsKey(widget.dish.productOfferingId)) {
                  return Text(
                    '${cart[widget.dish.productOfferingId]['count']}',
                    style: theme.textTheme.headline3,
                  );
                } else {
                  return const Text('0');
                }
              },
            ),
          ),
          InkWell(
            onTap: () {
              _addToCart(widget.dish);
            },
            child: Container(
              padding: const EdgeInsets.all(4.0),
              child: const Icon(
                Icons.add,
                size: 16.0,
                color: Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

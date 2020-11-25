import 'package:flutter/material.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/utilities/cart_data.dart';
import 'package:provider/provider.dart';
import 'package:toast/toast.dart';
import 'package:easy_localization/easy_localization.dart';

class OrderCountButton extends StatefulWidget {
  OrderCountButton({@required this.dish});
  final DishModel dish;
  @override
  _OrderCountButtonState createState() => _OrderCountButtonState();
}

class _OrderCountButtonState extends State<OrderCountButton> {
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
        context
            .read<CartData>()
            .setCurrency(currency: dish.currency, isListen: true);
        String addedCurrency = context.read<CartData>().currency;
        if (dish.currency == addedCurrency) {
          context.read<CartData>().addToCart(dish: dish);
          Toast.show('Item added to cart'.tr(), context,
              duration: Toast.LENGTH_LONG, backgroundColor: Colors.green);
        } else {
          Toast.show('Can\'t add multiple currencies to the cart'.tr(), context,
              duration: Toast.LENGTH_LONG);
        }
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

  // void _addToCart(DishModel dish) {
  //   int itemRemaining = dish.servingCount - dish.totalQuantitySold;
  //   if (itemRemaining > 0 && _count < itemRemaining) {
  //     context.read<CartData>().addToCart(dish: dish);
  //     Toast.show('Item added to cart'.tr(), context,
  //         duration: Toast.LENGTH_LONG, backgroundColor: Colors.green);
  //     _count++;
  //   } else {
  //     Toast.show('Out of stock'.tr(), context, duration: Toast.LENGTH_LONG);
  //   }
  // }

  //dish supply time has to be same or near 10 min in order to add multiple dishes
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
        Duration difference =
            currentDishSupplyStartTime.difference(supplyStartTime);
        Duration oppositeDifference =
            currentDishSupplyStartTime.difference(supplyStartTime);
        print('time delay: ${difference.inMinutes.abs()}');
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
        Toast.show('Item removed from cart'.tr(), screenContext,
            duration: Toast.LENGTH_LONG, backgroundColor: Colors.orange);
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
            title: Text('Are you sure?').tr(),
            content: SingleChildScrollView(
              child: ListBody(
                children: <Widget>[
                  Text('If confirmed this dish will be removed from the cart.')
                      .tr(),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: Text('Cancel'),
                onPressed: () {
                  Navigator.of(screenContext).pop();
                },
              ),
              TextButton(
                child: Text('Confirm'),
                onPressed: () {
                  context.read<CartData>().removeFromCart(dish: dish);
                  Toast.show('Item removed from cart'.tr(), screenContext,
                      duration: Toast.LENGTH_LONG,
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
              padding: EdgeInsets.all(4.0),
              child: Icon(
                Icons.remove,
                size: 16.0,
                color: Colors.red,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
            decoration: BoxDecoration(
                border: Border.symmetric(vertical: BorderSide(width: 0.5))),
            child: Consumer<CartData>(
              builder: (context, cartData, child) {
                Map cart = cartData.savedCart;
                // Map cart = context.watch<CartData>().savedCart;
                if (cart.containsKey(widget.dish.productOfferingId)) {
                  return Text(
                    '${cart[widget.dish.productOfferingId]['count']}',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  );
                } else {
                  return Text('0');
                }
              },
            ),
          ),
          InkWell(
            onTap: () {
              _addToCart(widget.dish);
            },
            child: Container(
              padding: EdgeInsets.all(4.0),
              child: Icon(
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

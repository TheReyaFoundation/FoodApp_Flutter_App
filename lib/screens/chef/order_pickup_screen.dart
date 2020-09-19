import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/order_item_card.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/services/order.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:toast/toast.dart';

class OrderPickupScreen extends StatefulWidget {
  @override
  _OrderPickupScreenState createState() => _OrderPickupScreenState();
}

class _OrderPickupScreenState extends State<OrderPickupScreen> {
  List<Map> orderPickupList;
  bool _loading = false;
  String orderId;
  String btnText;
  String _message;

  initState() {
    super.initState();
    orderPickupList = null;
    if (orderPickupList == null) {
      btnText = 'SEARCH';
    } else {
      btnText = 'CONFIRM PICKUP';
    }
  }

  void getOrders(String orderId) async {
    setState(() {
      _loading = true;
    });
    Map orders = await Order().getOrder(orderId);
    if (orders == null) {
      setState(() {
        orderPickupList = null;
      });
    } else {
      List<Map> ordersData = [];
      orders.forEach((key, value) async {
        DishModel dish = await Dish().getDish(key);
        Map singleOrder = {
          'dish': dish,
          'count': value['count'],
          'price': value['price'],
        };
        ordersData.add(singleOrder);
        print(ordersData);
        setState(() {
          orderPickupList = ordersData;
          _loading = false;
        });
      });
    }
  }

  void updateOrder(orderId) async {
    bool orderPicked = await Order().updateOrder(orderId);
    if (orderPicked == true) {
      Toast.show("Order was picked", context,
          duration: Toast.LENGTH_LONG,
          gravity: Toast.CENTER,
          backgroundColor: Colors.green);
    } else {
      setState(() {
        _message = 'Something went wrong, please try again';
      });
    }
  }

  Widget _buildOrderSearchButton() {
    return LargeButton(
      onPressed: () {
        if (orderId != null) {
          getOrders(orderId);
          print(orderPickupList);
        } else {
          setState(() {
            _message = 'Please enter a valid order id';
          });
        }
      },
      text: 'SEARCH',
    );
  }

  Widget _buildOrderConfirmPickupButton() {
    return LargeButton(
      onPressed: () {
        updateOrder(orderId);
      },
      text: 'CONFIRM PICKUP',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ModalProgressHUD(
          inAsyncCall: _loading,
          child: SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      height: 150.0,
                      width: double.infinity,
                      child: Image.asset(
                        'assets/images/main_top.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          padding: EdgeInsets.only(top: 40.0),
                          child: Image.asset('assets/images/logo-white@3x.png'),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.0),
                Text(
                  'CONFIRM PICKUP',
                  style: kHeadTextStyle,
                ),
                Container(
                  padding: EdgeInsets.all(20.0),
                  child: TextField(
                    style: kInputTextStyle,
                    decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                            vertical: 20.0, horizontal: 10.0),
                        filled: true,
                        hintText: 'Enter Order ID Here'),
                    onChanged: (value) {
                      setState(() {
                        orderId = value;
                      });
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: orderPickupList != null
                      ? Column(
                          children: orderPickupList.length > 0
                              ? List.generate(
                                  orderPickupList.length,
                                  (index) => Column(
                                    children: [
                                      OrderItemCard(
                                        dish: orderPickupList[index]['dish'],
                                        price: orderPickupList[index]['price']
                                            .toString(),
                                        count: orderPickupList[index]['count']
                                            .toString(),
                                      ),
                                      Divider()
                                    ],
                                  ),
                                )
                              : [],
                        )
                      : SizedBox(),
                ),
                SizedBox(height: 40.0),
                orderPickupList == null
                    ? _buildOrderSearchButton()
                    : _buildOrderConfirmPickupButton(),
                SizedBox(height: 20.0),
                ShowMessage(message: _message, isError: true),
                SizedBox(height: 50.0)
              ],
            ),
          ),
        ),
      ),
    );
  }
}

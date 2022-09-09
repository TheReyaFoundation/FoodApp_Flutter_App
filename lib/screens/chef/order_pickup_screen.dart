import 'package:barcode_scan2/barcode_scan2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

import '../../components/large_button.dart';
import '../../components/order_item_card.dart';
import '../../components/show_message.dart';
import '../../models/dish_model.dart';
import '../../services/dish.dart';
import '../../services/order.dart';

class OrderPickupScreen extends StatefulWidget {
  static String id = 'order_pickup_screen';

  const OrderPickupScreen({super.key});
  @override
  State<OrderPickupScreen> createState() => _OrderPickupScreenState();
}

class _OrderPickupScreenState extends State<OrderPickupScreen> {
  TextEditingController orderIdField = TextEditingController();
  List<Map> orderPickupList = [];
  bool _loading = false;
  String userOrderId = '';
  String orderId = '';
  String btnText = '';
  String _message = '';
  String orderStatus = '';

  List<String> _pickedDishes = [];
  List<DishModel> _dishesListForConfirmPickup = [];
  Map _products = {};
  final Map _tempProducts = {};

  @override
  initState() {
    super.initState();
    orderIdField = TextEditingController();
    orderPickupList.clear();
    if (orderPickupList.isEmpty) {
      btnText = 'SEARCH';
    } else {
      btnText = 'CONFIRM PICKUP';
    }
  }

  //fetch orders linked with the user order id
  void getOrders(String userOrderId) async {
    setState(() {
      _pickedDishes = [];
      _dishesListForConfirmPickup = [];
      _loading = true;
      _message = '';
    });
    Map? userOrders = await Order().getOrderDetailForChef(userOrderId);
    if (userOrders != null) {
      setState(() {
        orderStatus = userOrders['orderStatus'];
      });
      Map orders = userOrders['productOfferingIds'];
      setState(() {
        _products = orders;
      });
      List<Map> ordersData = [];
      orders.forEach((key, value) async {
        DishModel? dish = await Dish().getDish(key);
        Map singleOrder = {
          'dish': dish,
          'count': value['count'],
          'price': value['price'],
          'orderStatus': value['orderStatus'],
        };
        ordersData.add(singleOrder);
        setState(() {
          orderId = userOrders['orderId'];
          orderPickupList = ordersData;
          _loading = false;
        });
      });
    } else {
      setState(() {
        _loading = false;
        _message = 'Wrong Order ID, Please enter correct ID';
      });
    }
  }

  //update order status picked/notPicked
  void updateOrder(orderId) async {
    // _tempProducts = {};
    setState(() {
      _loading = true;
    });
    for (String dishId in _products.keys) {
      // // // print("_products $_products");
      if (_pickedDishes.contains(dishId)) {
        _products[dishId]["orderStatus"] = "picked";
        // _tempProducts[dishId] = _products[dishId];
      } else {
        if (_products[dishId]["orderStatus"] != 'picked') {
          _products[dishId]["orderStatus"] = "notPicked";
        }
      }
    }
    // // // print("temp products $_tempProducts");
    bool orderPicked =
        await Order().updateOrder(orderId, _products, orderStatus);
    if (orderPicked == true) {
      setState(() {
        _loading = false;
      });
      Fluttertoast.showToast(
          msg: "Order was picked".tr(),
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green);
      Navigator.pop(context, true);
    } else {
      setState(() {
        _loading = false;
        _message = 'Something went wrong';
      });
    }
  }

  //search button widget
  Widget _buildOrderSearchButton() {
    return LargeButton(
      onPressed: () {
        FocusScope.of(context).unfocus();
        if (userOrderId != null) {
          getOrders(userOrderId);
        } else {
          setState(() {
            _message = 'Please enter a valid order id';
          });
        }
      },
      text: 'SEARCH'.tr(),
    );
  }

  //QR button widget
  Widget _buildScanBtn() {
    return LargeButton(
      onPressed: () async {
        FocusScope.of(context).unfocus();
        var result = await BarcodeScanner.scan(options: const ScanOptions());
        if (result.rawContent != '') {
          setState(() {
            userOrderId = result.rawContent;
            getOrders(userOrderId);
          });
        }
      },
      text: 'SCAN QR CODE'.tr(),
    );
  }

  //after dish fetched search button replaced with confirm button
  Widget _buildOrderConfirmPickupButton() {
    return LargeButton(
      onPressed: () {
        //if not items selected for pickup then show Dialog
        if (_pickedDishes.isEmpty) {
          Fluttertoast.showToast(
              msg: 'Please select at least one dish to proceed',
              toastLength: Toast.LENGTH_LONG);
          return;
        } else if (_dishesListForConfirmPickup.isNotEmpty) {
          for (DishModel dish in _dishesListForConfirmPickup) {
            DateTime now = DateTime.now();
            // // // print("$now");
            String presentDateTime =
                DateFormat('hh:mma, d MMMM yyyy').format(now);
            DateTime presentDateTimeParsed =
                DateFormat('hh:mma, d MMMM yyyy').parse(presentDateTime);
            DateTime dishSupplyStartDateTimeParsed =
                DateFormat('hh:mma, d MMMM yyyy')
                    .parse(dish.dishSupplyStartDateTime);
            DateTime dishSupplyEndDateTimeParsed =
                DateFormat('hh:mma, d MMMM yyyy')
                    .parse(dish.dishSupplyCloseDateTime);
            // // // print("presentDateTime $presentDateTime");
            // // // print("presentDateTimeParsed $presentDateTimeParsed");
            // // // print("dishSupplyStartDateTimeParsed $dishSupplyStartDateTimeParsed");
            // // // print("dishSupplyEndDateTimeParsed  $dishSupplyEndDateTimeParsed");
            if (presentDateTimeParsed.isBefore(dishSupplyStartDateTimeParsed)) {
              // // // print('Dish Supply has not been started yet');
              Fluttertoast.showToast(
                  msg: 'Dish Supply has not been started yet',
                  toastLength: Toast.LENGTH_LONG);
              return;
            } else if (presentDateTimeParsed
                .isAfter(dishSupplyEndDateTimeParsed)) {
              // // // print('Dish Supply has ended');
              Fluttertoast.showToast(
                  msg: 'Dish Supply has ended', toastLength: Toast.LENGTH_LONG);
              return;
            }
          }
        }

        if (orderStatus == 'captured') {
          updateOrder(userOrderId);
        } else if (orderStatus == 'COD') {
          _showCODConfirmDialog();
        } else if (orderStatus == 'picked') {
          Fluttertoast.showToast(
              msg: 'This order is already picked by the customer'.tr(),
              toastLength: Toast.LENGTH_LONG);
        } else {
          Fluttertoast.showToast(
              msg: 'The payment for this order is not confirmed'.tr(),
              toastLength: Toast.LENGTH_LONG);
        }
      },
      text: 'CONFIRM PICKUP'.tr(),
    );
  }

  // this is shown if the order is COD
  Future<void> _showCODConfirmDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cash on delivery order'),
          content: SingleChildScrollView(
            child: ListBody(
              children: const <Widget>[
                Text('Please confirm if payment received'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Payment Received'),
              onPressed: () {
                Navigator.of(context).pop();
                updateOrder(userOrderId);
              },
            ),
          ],
        );
      },
    );
  }

  Widget buildCheckbox(int index) {
    if (orderPickupList[index]['orderStatus'] == null ||
        orderPickupList[index]['orderStatus'] == 'notPicked') {
      return Checkbox(
        value: _pickedDishes
            .contains(orderPickupList[index]['dish'].productOfferingId),
        onChanged: (value) {
          String dishId = orderPickupList[index]['dish'].productOfferingId;
          if (value == true &&
              !_pickedDishes.contains(dishId) &&
              !_dishesListForConfirmPickup
                  .contains(orderPickupList[index]['dish'])) {
            setState(() {
              _pickedDishes.add(dishId);
              _dishesListForConfirmPickup.add(orderPickupList[index]['dish']);
            });
          }
          if (value == false &&
              _pickedDishes.contains(dishId) &&
              _dishesListForConfirmPickup
                  .contains(orderPickupList[index]['dish'])) {
            setState(() {
              _pickedDishes.remove(dishId);
              _dishesListForConfirmPickup
                  .remove(orderPickupList[index]['dish']);
            });
          }
        },
      );
    } else {
      return const SizedBox();
    }
  }

  @override
  void dispose() {
    orderIdField.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Confirm Pickup',
        ).tr(),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: screenSize.height / 4,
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
                        width: screenSize.height / 14,
                        padding: const EdgeInsets.only(top: 40.0),
                        child: Image.asset('assets/images/logo-white@3x.png'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20.0),
              Text(
                'CONFIRM PICKUP',
                style: theme.textTheme.headline2,
              ).tr(),
              Container(
                padding: const EdgeInsets.all(20.0),
                child: TextField(
                  controller: orderIdField,
                  style: theme.textTheme.bodyText1,
                  decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 20.0, horizontal: 10.0),
                      filled: true,
                      hintText: 'Enter Order ID Here'.tr()),
                  onChanged: (value) {
                    setState(() {
                      userOrderId = value;
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: orderPickupList != null
                    ? Column(
                        children: orderPickupList.isNotEmpty
                            ? List.generate(
                                orderPickupList.length,
                                (index) => Column(
                                  children: [
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: screenSize.width * 0.75,
                                          child: OrderItemCard(
                                            dish: orderPickupList[index]
                                                ['dish'],
                                            price: orderPickupList[index]
                                                    ['price']
                                                .toString(),
                                            count: orderPickupList[index]
                                                    ['count']
                                                .toString(),
                                            status: orderPickupList[index]
                                                    ['orderStatus'] ??
                                                orderStatus,
                                            showStatus: true,
                                          ),
                                        ),
                                        const Spacer(),
                                        const SizedBox(),
                                        buildCheckbox(index),
                                      ],
                                    ),
                                    const Divider()
                                  ],
                                ),
                              )
                            : [],
                      )
                    : const SizedBox(),
              ),
              SizedBox(height: screenSize.height * 0.05),
              orderPickupList == null
                  ? _buildOrderSearchButton()
                  : _buildOrderConfirmPickupButton(),
              if (_message.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: ShowMessage(message: _message, isError: true),
                ),
              const SizedBox(height: 15.0),
              Text(
                'OR',
                style: theme.textTheme.bodyText1,
              ).tr(),
              const SizedBox(height: 10.0),
              _buildScanBtn(),
              SizedBox(height: screenSize.height * 0.08)
            ],
          ),
        ),
      ),
    );
  }
}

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
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:barcode_scan/barcode_scan.dart';
import 'package:easy_localization/easy_localization.dart';

class OrderPickupScreen extends StatefulWidget {
  @override
  _OrderPickupScreenState createState() => _OrderPickupScreenState();
}

class _OrderPickupScreenState extends State<OrderPickupScreen> {
  TextEditingController orderIdField;
  List<Map> orderPickupList;
  bool _loading = false;
  String userOrderId;
  String orderId;
  String btnText;
  String _message;
  String orderStatus;

  List<String> _pickedDishes = [];
  Map _products;

  initState() {
    super.initState();
    orderIdField = TextEditingController();
    orderPickupList = null;
    if (orderPickupList == null) {
      btnText = 'SEARCH';
    } else {
      btnText = 'CONFIRM PICKUP';
    }
  }

  void getOrders(String userOrderId) async {
    setState(() {
      _loading = true;
      _message = '';
    });
    Map userOrders = await Order().getOrderDetailForChef(userOrderId);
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
        DishModel dish = await Dish().getDish(key);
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
        _message = 'Something went wrong, please try again';
      });
    }
  }

  void updateOrder(orderId) async {
    setState(() {
      _loading = true;
    });
    for (String dishId in _products.keys) {
      if (_pickedDishes.contains(dishId)) {
        _products[dishId]["orderStatus"] = "picked";
      } else {
        if (_products[dishId]["orderStatus"] != 'picked') {
          _products[dishId]["orderStatus"] = "notPicked";
        }
      }
    }
    bool orderPicked =
        await Order().updateOrder(orderId, _products, orderStatus);
    if (orderPicked == true) {
      setState(() {
        _loading = false;
      });
      Toast.show("Order was picked".tr(), context,
          duration: Toast.LENGTH_LONG,
          gravity: Toast.BOTTOM,
          backgroundColor: Colors.green);
      Navigator.pop(context, true);
    } else {
      setState(() {
        _loading = false;
        _message = 'Something went wrong, please try again';
      });
    }
  }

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

  Widget _buildScanBtn() {
    return LargeButton(
      onPressed: () async {
        FocusScope.of(context).unfocus();
        var result = await BarcodeScanner.scan(options: ScanOptions());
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

  Widget _buildOrderConfirmPickupButton() {
    return LargeButton(
      onPressed: () {
        if (_pickedDishes.length < 1) {
          Toast.show('Please select at least one dish to proceed', context,
              duration: Toast.LENGTH_LONG);
          return;
        }
        if (orderStatus == 'captured') {
          updateOrder(userOrderId);
        } else if (orderStatus == 'COD') {
          _showMyDialog();
        } else if (orderStatus == 'picked') {
          Toast.show(
              'This order is already picked by the customer'.tr(), context,
              duration: Toast.LENGTH_LONG);
        } else {
          Toast.show(
              'The payment for this order is not confirmed'.tr(), context,
              duration: Toast.LENGTH_LONG);
        }
      },
      text: 'CONFIRM PICKUP'.tr(),
    );
  }

  Future<void> _showMyDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Cash on delivery order'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Please confirm if payment received'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Payment Received'),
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

  @override
  void dispose() {
    orderIdField.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Confirm Pickup',
          style: kWhiteText,
        ).tr(),
        backgroundColor: kPrimaryColor,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Stack(
                children: [
                  Container(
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
              ).tr(),
              Container(
                padding: EdgeInsets.all(20.0),
                child: TextField(
                  controller: orderIdField,
                  style: kInputTextStyle,
                  decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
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
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: orderPickupList != null
                    ? Column(
                        children: orderPickupList.length > 0
                            ? List.generate(
                                orderPickupList.length,
                                (index) => Column(
                                  children: [
                                    Row(
                                      children: [
                                        Container(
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
                                        Spacer(),
                                        SizedBox(),
                                        if (orderPickupList[index]
                                                    ['orderStatus'] ==
                                                null ||
                                            orderPickupList[index]
                                                    ['orderStatus'] ==
                                                'notPicked')
                                          Checkbox(
                                            value: _pickedDishes.contains(
                                                orderPickupList[index]['dish']
                                                    .productOfferingId),
                                            onChanged: (value) {
                                              String dishId =
                                                  orderPickupList[index]['dish']
                                                      .productOfferingId;
                                              if (value == true &&
                                                  !_pickedDishes
                                                      .contains(dishId)) {
                                                setState(() {
                                                  _pickedDishes.add(dishId);
                                                });
                                              }
                                              if (value == false &&
                                                  _pickedDishes
                                                      .contains(dishId)) {
                                                setState(() {
                                                  _pickedDishes.remove(dishId);
                                                });
                                              }
                                            },
                                          ),
                                      ],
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
              if (_message != null && _message.length > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: ShowMessage(message: _message, isError: true),
                ),
              SizedBox(height: 15.0),
              Text(
                'OR',
                style: TextStyle(
                    fontFamily: 'Calibre',
                    fontWeight: FontWeight.w500,
                    fontSize: 16.0),
              ).tr(),
              SizedBox(height: 10.0),
              _buildScanBtn(),
              SizedBox(height: 50.0)
            ],
          ),
        ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () async {
      //     var result = await BarcodeScanner.scan(options: ScanOptions());
      //     if (result.rawContent != '') {
      //       setState(() {
      //         userOrderId = result.rawContent;
      //         getOrders(userOrderId);
      //       });
      //     }
      //   },
      //   child: FaIcon(FontAwesomeIcons.qrcode),
      //   backgroundColor: kPrimaryColor,
      // ),
    );
  }
}

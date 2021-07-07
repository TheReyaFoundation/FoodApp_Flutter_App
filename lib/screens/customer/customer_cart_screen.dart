import 'dart:async';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cricview/components/custom_dish_item_cart_card.dart';
import 'package:cricview/components/large_button.dart';
import 'package:cricview/models/dish_model.dart';
import 'package:cricview/providers/global_dish_provider.dart';
import 'package:cricview/providers/gst_and_commission_provider.dart';
import 'package:cricview/screens/customer/customer_orders_screen.dart';
import 'package:cricview/services/payment.dart';
import 'package:cricview/providers/cart_data.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:toast/toast.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/services/dish.dart';
import 'package:cricview/providers/customer_data_provider.dart';
import 'package:cricview/utilities/address_pick_map.dart';
import 'package:cricview/services/user_account.dart';
import 'package:latlong/latlong.dart';
import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:strings/strings.dart';

class CustomerCartScreen extends StatefulWidget {
  // CustomerCartScreen({Key key}) : super(key: key);
  static String id = "/customer_cart_screen";

  @override
  _CustomerCartScreenState createState() => _CustomerCartScreenState();
}

class _CustomerCartScreenState extends State<CustomerCartScreen> {
  Razorpay _razorpay;
  bool _loading = false;
  List<String> deliveryNotAvailableForDishes = [];
  String totalAmount = '';

  @override
  void initState() {
    super.initState();
    analytics.setCurrentScreen(screenName: "buyer_cart_screen");
    context.read<CustomerDataProvider>().getUserData();
    context.read<CartData>().fetchLocalCart();
    //Payment
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  //this will refresh customer home screen
  void _refreshCustomerHome() {
    context.read<GlobalDishProvider>().fetchDishes();
  }

  //on payment success
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    Payment payment = Payment();
    setState(() {
      _loading = true;
    });
    var confirm = await payment.confirmPayment(
        paymentId: response.paymentId,
        orderId: response.orderId,
        signature: response.signature);
    setState(() {
      _loading = false;
    });
    context.read<CartData>().resetCart();
    if (confirm != null) {
      _refreshCustomerHome();
      _showSuccessAlert(context);
    }
  }

  //on payment error
  void _handlePaymentError(PaymentFailureResponse response) {
    Toast.show("Payment was unsuccessful".tr(), context,
        duration: Toast.LENGTH_LONG,
        gravity: Toast.BOTTOM,
        backgroundColor: Colors.red);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {}

  //
  void _initiatePayment(String currency, Map customerData,
      Map deliveryAddressData, String totalAmount) async {
    if (context.read<CartData>().isHomeDelivery == true &&
        context.read<CartData>().deliveryAddressData == null) {
      Toast.show(
          'Please add a delivery address to place the order'.tr(), context,
          duration: Toast.LENGTH_LONG);
      return;
    }

    print('============$customerData');

    Payment payment = Payment();
    setState(() {
      _loading = true;
    });
    double gstPercentage = await context.read<GstAndCommissionProvider>().gst;
    var createOrder = await payment.generateOrderId(gstPercentage, currency,
        customerData, deliveryAddressData, totalAmount);
    print('============$createOrder');
    print('107 $totalAmount');
    setState(() {
      _loading = false;
    });
    String customerPhone = await PreferenceUtils.getString('customerPhone');
    String customerEmail = await PreferenceUtils.getString('customerEmail');
    var options = {
      'key': razorPayLiveKey,
      'amount': double.parse(totalAmount) * 100,
      //(createOrder['orderDetails']['amount']*100).toStringAsFixed(0),
      'order_id': createOrder['orderDetails']['razorpayOrderId'],
      'currency': currency,
      'prefill': {
        'contact': customerPhone ?? '',
        'email': customerEmail,
      },
      "theme": {"color": "#fe772c"}
    };
    print('============$options');

    try {
      if (createOrder != null) {
        _razorpay.open(options);
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _confirmCOD(screenContext, cartData, Map customerData,
      Map deliveryAddressData, String totalAmount) async {
    if (context.read<CartData>().isHomeDelivery == true &&
        context.read<CartData>().deliveryAddressData == null) {
      Toast.show(
          'Please add a delivery address to place the order'.tr(), context,
          duration: Toast.LENGTH_LONG);
      return;
    }

    return showDialog<void>(
      context: screenContext,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Are you sure?'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Please confirm to place cash on delivery order'),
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
              child: Text('Place Order'),
              onPressed: () {
                Navigator.of(context).pop();
                _cashOnDelivery(cartData.currency, customerData,
                    deliveryAddressData, totalAmount);
              },
            ),
          ],
        );
      },
    );
  }

  void _cashOnDelivery(String currency, Map customerData,
      Map deliveryAddressData, String totalAmount) async {
    Payment payment = Payment();
    setState(() {
      _loading = true;
    });
    double gstPercentage = await context.read<GstAndCommissionProvider>().gst;
    var createOrder = await payment.generateCODOrder(gstPercentage, currency,
        customerData, deliveryAddressData, totalAmount);
    print('-------------************-------------' + '$createOrder');
    setState(() {
      _loading = false;
    });

    String paymentMode = createOrder['orderDetails']['paymentMode'];

    if (paymentMode != 'cod') {
      context.read<CartData>().resetCart();
      _refreshCustomerHome();
      _showSuccessAlert(context);
      // Navigator.push(context,
      //     MaterialPageRoute(builder: (context) => CustomerOrdersScreen()));
    } else {
      Toast.show("Something went wrong, please try again".tr(), context,
          duration: Toast.LENGTH_LONG,
          gravity: Toast.BOTTOM,
          backgroundColor: Colors.red);
    }
  }

  void _clearCart(screenContext) {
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
                  Text(
                      'If confirmed all the items in the cart will be removed.'),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: Text('Cancel').tr(),
                onPressed: () {
                  Navigator.of(screenContext).pop();
                },
              ),
              TextButton(
                child: Text('Confirm').tr(),
                onPressed: () {
                  context.read<CartData>().resetCart();
                  Navigator.of(screenContext).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // bool _isClosed(DishModel dish) {
  //   DateTime timeNow = DateTime.now();
  //   var format = DateFormat("h:mma, dd MMMM yyyy");
  //   DateTime endTime = format.parse(dish.orderCloseDateTime);
  //   if (timeNow.isBefore(endTime)) {
  //     return false;
  //   } else {
  //     return true;
  //   }
  // }

  bool _isSold(DishModel dish) {
    int totalQty = dish.servingCount;
    int orderSold = dish.totalQuantitySold;
    if ((totalQty - orderSold) <= 0) {
      return true;
    } else {
      return false;
    }
  }

  Future<bool> validateCart(var cartItem) async {
    if (cartItem.length > 0) {
      setState(() {
        _loading = true;
      });
      bool _isValidate = true;
      for (var item in cartItem) {
        DishModel liveDish =
            await Dish().getDish(item['dish']['productOfferingId']);
        int remainingDish = liveDish.servingCount - liveDish.totalQuantitySold;
        if ((liveDish.totalQuantitySold >= liveDish.servingCount) ||
            (item['count'] > remainingDish)) {
          _isValidate = false;
          context.read<CartData>().removeSingleDishData(liveDish);
        }
      }
      setState(() {
        _loading = false;
      });
      _refreshCustomerHome();
      return _isValidate;
    } else {
      return true;
    }
  }

  //this returns expired and sold items
  List<DishModel> expiredOrSoldItems(List cartData) {
    List<DishModel> expiredOrSoldItemsList = [];
    if (cartData.length > 0) {
      for (var item in cartData) {
        DishModel dish = DishModel.fromJson(item['dish']);
        bool isSold = _isSold(dish);
        // bool isClosed = _isClosed(dish);
        if (isSold) {
          if (!expiredOrSoldItemsList.contains(dish)) {
            expiredOrSoldItemsList.add(dish);
          }
        }
        // if (isClosed) {
        //   if (!expiredOrSoldItemsList.contains(dish)) {
        //     expiredOrSoldItemsList.add(dish);
        //   }
        // }
      }
    }
    return expiredOrSoldItemsList;
  }

  //warning dialogue
  Future<void> _showWarningAlert() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title:
              Text('One or more items in the cart is no longer available').tr(),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Please search similar items from other chefs and try again or continue.')
                    .tr(),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('OK'),
              onPressed: () {
                setState(() {});
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  //payment success dialogue
  AwesomeDialog _showSuccessAlert(context) {
    return AwesomeDialog(
      context: context,
      dialogType: DialogType.SUCCES,
      animType: AnimType.BOTTOMSLIDE,
      title: 'YAY!! Order Placed',
      desc: '',
      btnOkOnPress: () {
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => CustomerOrdersScreen()));
      },
    )..show();
  }

//this will clear all the expired or sold items
  void _clearExpiredOrSoldDishes(
      List<DishModel> expiredOrSoldDishes, cartData) {
    setState(() {
      _loading = true;
    });
    List<DishModel> dishes = expiredOrSoldDishes;
    for (DishModel item in dishes) {
      cartData.removeSingleDishData(item);
    }
    setState(() {
      _loading = false;
    });
  }

  //add delivery address
  void _addDeliveryAddress(BuildContext context, Map customerData) async {
    String customerId = await PreferenceUtils.getString('customerId');
    print('*****379');
    print(customerId);
    print(customerData);
    print('123456');
    List<Map> addressList = [];
    PickedAddressData newAddress = await pickAddress(context, customerData);
    print('*****384');
    print(newAddress);
    if (newAddress.address != '') {
      if (customerData['deliveryAddresses'] != null &&
          customerData['deliveryAddresses'] != []) {
        List<Map> oldDeliveryAddressList = [];
        for (Map address in customerData['deliveryAddresses']) {
          address['isDefault'] = 'false';
          oldDeliveryAddressList.add(address);
        }

        Map newPickedAddress = {
          'address': newAddress.address,
          'isDefault': 'true',
          'geoCode': {
            'lat': newAddress.lat,
            'long': newAddress.long,
          },
          'createdOn': DateTime.now().toIso8601String()
        };
        addressList.add(newPickedAddress);
        addressList = addressList + oldDeliveryAddressList;
        print(404);
        print(addressList);
      } else {
        addressList = [
          {
            'address': newAddress.address,
            'isDefault': 'true',
            'geoCode': {
              'lat': newAddress.lat,
              'long': newAddress.long,
            },
            'createdOn': DateTime.now().toIso8601String()
          }
        ];
      }
      setState(() {
        _loading = true;
      });
      bool addAddress = await UserAccount()
          .addDeliveryAddress(addressList: addressList, userId: customerId);
      print('bool');
      print(addAddress);
      setState(() {
        _loading = false;
      });
      if (addAddress) {
        context.read<CustomerDataProvider>().getUserData();
        context.read<CartData>().setAddress(addressList[0]);
        _isHomeDeliveryAvailable(
          context.read<CartData>(),
          customerData,
        );
      }
    }
  }

  //this will select the default delivery address
  void _selectDefaultDeliveryAddress(Map customerData) {
    CartData cartData = context.read<CartData>();
    if (cartData.deliveryAddressData == null &&
        customerData['deliveryAddresses'] != null &&
        customerData['deliveryAddresses'].length > 0) {
      for (Map address in customerData['deliveryAddresses']) {
        if (address['isDefault'] == 'true') {
          cartData.setAddress(address);
        }
      }
    }
  }

  void _newDefaultDeliveryAddress(Map customerData) {
    CartData cartData = Provider.of<CartData>(context, listen: false);
    Timer(Duration(seconds: 1), () {
      if (cartData.deliveryAddressData == null &&
          customerData != null &&
          customerData['deliveryAddresses'] != null &&
          customerData['deliveryAddresses'].length > 0) {
        for (Map address in customerData['deliveryAddresses']) {
          if (address['isDefault'] == 'true') {
            cartData.setAddress(address);
          }
        }
      }
    });
  }

  //address list to select from
  Future<void> _addressChangeDialog(
      BuildContext context, ThemeData theme, customerData) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Select an address').tr(),
          content: SingleChildScrollView(
            child: ListBody(
                children: List.generate(
                    customerData['deliveryAddresses'].length, (index) {
              return Column(
                children: [
                  ListTile(
                    onTap: () {
                      Navigator.pop(context);
                      context
                          .read<CartData>()
                          .setAddress(customerData['deliveryAddresses'][index]);
                      _isHomeDeliveryAvailable(
                        context.read<CartData>(),
                        customerData,
                      );
                    },
                    title: Text(
                      customerData['deliveryAddresses'][index]['address'],
                      style: theme.textTheme.headline3,
                    ),
                  ),
                  Divider()
                ],
              );
            })),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Close').tr(),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  //check if home delivery available
  void _isHomeDeliveryAvailable(CartData cartData, Map customerData) {
    //when called loop through cart and add dish ids to the not deliverable list
    setState(() {
      deliveryNotAvailableForDishes = <String>[];
    });
    final Distance distance = new Distance();
    Map userAddressData = cartData.deliveryAddressData;
    //if no address selected then do nothing
    if (userAddressData == null) {
      return;
    }
    double userLat = userAddressData['geoCode']['lat'];
    double userLong = userAddressData['geoCode']['long'];

    //loop through cart and check if it's deliverable
    for (Map item in cartData.cart.values) {
      DishModel dish = item['dish'];
      if (item['isHomeDelivery'] == 'true') {
        double dishLat = double.parse(dish.pickupLocation.lat);
        double dishLong = double.parse(dish.pickupLocation.long);
        final double km = distance.as(LengthUnit.Kilometer,
            new LatLng(userLat, userLong), new LatLng(dishLat, dishLong));
        if (km.round() > int.parse(dish.deliveryDistance)) {
          if (!deliveryNotAvailableForDishes.contains(dish.productOfferingId)) {
            setState(() {
              deliveryNotAvailableForDishes.add(dish.productOfferingId);
            });
          }
        }
      } else {
        if (deliveryNotAvailableForDishes.contains(dish.productOfferingId)) {
          setState(() {
            deliveryNotAvailableForDishes.remove(dish.productOfferingId);
          });
        }
      }
    }
    setState(() {});
  }

  _cartDelivery(DishModel dish) {
    final _cartData = Provider.of<CartData>(context, listen: false);
    _cartData.toggleHomeDelivery(
      dish,
      'true',
    );
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    final Map customerData = context.watch<CustomerDataProvider>().customerData;
    var cart = context.watch<CartData>().savedCart.values.toList();
    List<DishModel> expiredOrSoldDishes = expiredOrSoldItems(cart);
    final double gst = context.watch<GstAndCommissionProvider>().gst;
    final _cartData = Provider.of<CartData>(context);
    final globalDishProvider = context.watch<GlobalDishProvider>();
    _newDefaultDeliveryAddress(customerData);

    // var cart = [];
    if (_cartData == null) {
      cart = [];
    } else {
      cart = _cartData.savedCart.values.toList();
      if (cart.length > 0) {
        _cartData.setCurrency(
            currency: cart[0]['dish']['currency'], isListen: false);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Cart').tr(),
        actions: [
          if (cart.length > 0)
            IconButton(
              onPressed: () {
                _clearCart(context);
              },
              icon: Icon(Icons.delete_forever),
            )
        ],
      ),
      body: customerData != null
          ? ModalProgressHUD(
              inAsyncCall: _loading,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                        child: cart.length > 0
                            ? Container(
                                padding: EdgeInsets.symmetric(
                                    vertical: 20.0, horizontal: 20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AnimatedSwitcher(
                                      duration: Duration(milliseconds: 200),
                                      transitionBuilder: (Widget child,
                                          Animation<double> animation) {
                                        return ScaleTransition(
                                            child: child, scale: animation);
                                      },
                                      child: _cartData.isHomeDelivery
                                          ? Column(
                                              children: [
                                                Container(
                                                  padding: EdgeInsets.all(15.0),
                                                  decoration: BoxDecoration(
                                                      color:
                                                          Colors.grey.shade50,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10.0)),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Text(
                                                            'Delivery Address',
                                                            style: theme
                                                                .textTheme
                                                                .bodyText1,
                                                          ).tr(),
                                                          Spacer(),
                                                          if (customerData[
                                                                  'deliveryAddresses'] !=
                                                              null)
                                                            TextButton(
                                                              onPressed: () {
                                                                _addressChangeDialog(
                                                                    context,
                                                                    theme,
                                                                    customerData);
                                                              },
                                                              child:
                                                                  Text('Change')
                                                                      .tr(),
                                                            ),
                                                          TextButton(
                                                            onPressed:
                                                                () async {
                                                              _addDeliveryAddress(
                                                                  context,
                                                                  customerData);
                                                            },
                                                            child:
                                                                Text('Add New')
                                                                    .tr(),
                                                          ),
                                                        ],
                                                      ),
                                                      customerData['deliveryAddresses'] !=
                                                                  null &&
                                                              customerData[
                                                                      'deliveryAddresses'] !=
                                                                  []
                                                          ? Text(
                                                              _cartData.deliveryAddressData !=
                                                                      null
                                                                  ? _cartData
                                                                          .deliveryAddressData[
                                                                      'address']
                                                                  : 'Please select a delivery address',
                                                              style: theme
                                                                  .textTheme
                                                                  .subtitle2,
                                                            )
                                                          : Text(
                                                              'No address found, please add a new address',
                                                              style: theme
                                                                  .textTheme
                                                                  .headline3
                                                                  .copyWith(
                                                                      color:
                                                                          kLightColor),
                                                            ).tr(),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(
                                                    height: screenSize.height *
                                                        0.03),
                                              ],
                                            )
                                          : SizedBox(),
                                    ),
                                    Column(
                                      children: List.generate(
                                        cart.length,
                                        (index) {
                                          DishModel dish = DishModel.fromJson(
                                              cart[index]['dish']);
                                          print(index);
                                          print(cart.length);
                                          //// Future.delayed(Duration.zero, () async {
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            _cartDelivery(dish); //<cart.length
                                            // _selectDefaultDeliveryAddress(
                                            //     customerData);
                                          });
                                          //// });

                                          // if(isLoad)Future.delayed(Duration.zero, () async {
                                          //   _cartDelivery(dish);
                                          //   if(this.mounted)setState(() {
                                          //     isLoad = false;
                                          //   });
                                          // });

                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CustomerDishCartItemCard(
                                                Key(dish.productName),
                                                dish: dish,
                                                userLocation: globalDishProvider
                                                    .userLatLong,
                                              ),
                                              // if (dish.isHomeDelivery !=
                                              //     null &&
                                              //     dish.isHomeDelivery ==
                                              //         'true' &&
                                              //     !deliveryNotAvailableForDishes
                                              //         .contains(dish
                                              //         .productOfferingId))
                                              //   Row(
                                              //     children: [
                                              //       Text(
                                              //         'Home Delivery'
                                              //             .toUpperCase(),
                                              //         style: theme.textTheme
                                              //             .bodyText2,
                                              //       ).tr(),
                                              //       Padding(
                                              //         padding:
                                              //         const EdgeInsets
                                              //             .only(
                                              //             bottom: 8.0),
                                              //         child: Checkbox(
                                              //           value: cart[index][
                                              //           'isHomeDelivery'] !=
                                              //               'true'
                                              //               ? false
                                              //               : true,
                                              //           activeColor: theme
                                              //               .primaryColor,
                                              //           onChanged: (value) {
                                              //             print('*730********'+value.toString());
                                              //             _cartData
                                              //                 .toggleHomeDelivery(
                                              //               dish,
                                              //               value.toString(),
                                              //             );
                                              //             _selectDefaultDeliveryAddress(
                                              //                 customerData);
                                              //             _isHomeDeliveryAvailable(
                                              //               _cartData,
                                              //               customerData,
                                              //             );
                                              //           },
                                              //         ),
                                              //       ),
                                              //     ],
                                              //   ),
                                              // if (deliveryNotAvailableForDishes
                                              //     .contains(
                                              //     dish.productOfferingId))
                                              //   Padding(
                                              //     padding: const EdgeInsets
                                              //         .symmetric(
                                              //         vertical: 10.0),
                                              //     child: Text(
                                              //       'Home delivery not available for current address',
                                              //       style: theme
                                              //           .textTheme.headline3
                                              //           .copyWith(
                                              //           color:
                                              //           kLightColor),
                                              //     ).tr(),
                                              //   ),
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 10.0),
                                                // child: Divider(),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                    SizedBox(height: screenSize.height * 0.02),
                                    Container(
                                      decoration: BoxDecoration(
                                          border: Border.all(),
                                          borderRadius:
                                              BorderRadius.circular(5.0)),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 2,
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 10.0),
                                              child: TextFormField(
                                                decoration: InputDecoration(
                                                  hintText:
                                                      'Enter Coupon Code'.tr(),
                                                  border: InputBorder.none,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Container(
                                              color: Colors.blueGrey,
                                              child: FlatButton(
                                                padding: EdgeInsets.all(15.0),
                                                child: Text(
                                                  'APPLY',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ).tr(),
                                                color: Colors.blueGrey,
                                                onPressed: () {},
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 30.0),
                                    if (expiredOrSoldDishes.length > 0)
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10.0, vertical: 10.0),
                                        color: Colors.red.shade50,
                                        child: Column(
                                          children: [
                                            Text(
                                              'This cart contains sold or closed items, please clear them before proceeding',
                                              style: theme.textTheme.bodyText1,
                                              textAlign: TextAlign.center,
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                _clearExpiredOrSoldDishes(
                                                    expiredOrSoldDishes,
                                                    _cartData);
                                              },
                                              child: Text('Clear'),
                                            )
                                          ],
                                        ),
                                      ),
                                    SizedBox(height: 30.0),
                                    _cartData.currency != null && gst != null
                                        ? Column(
                                            children: [
                                              for (String i
                                                  in _cartData.cart.keys)
                                                Row(
                                                  children: [
                                                    Spacer(),
                                                    SizedBox(
                                                      width: 200.0,
                                                      child: Text(
                                                          camelize('${(_cartData.cart[i]['dish'] as DishModel).productName} '),
                                                          maxLines: 1,
                                                          textAlign:
                                                              TextAlign.right,
                                                          style: theme.textTheme
                                                              .headline3
                                                              .copyWith(
                                                                  color:
                                                                      kLightColor)),
                                                    ),
                                                    SizedBox(
                                                      width: 6.0,
                                                    ),
                                                    Text(
                                                        'x ${_cartData.cart[i]['count']}',
                                                        maxLines: 1,
                                                        style: theme
                                                            .textTheme.headline3
                                                            .copyWith(
                                                                color:
                                                                    kLightColor)),
                                                    SizedBox(width: 20.0),
                                                    Text(
                                                      '${_cartData.currency} ' +
                                                          (int.parse((_cartData.cart[i]
                                                                              [
                                                                              'dish']
                                                                          as DishModel)
                                                                      .sellingPrice) *
                                                                  _cartData.cart[
                                                                          i]
                                                                      ['count'])
                                                              .toString(),
                                                      style: theme
                                                          .textTheme.headline3,
                                                    ),
                                                  ],
                                                ),
                                              // SizedBox(width: 20.0),
                                              Row(
                                                children: [
                                                  Spacer(),
                                                  Text(
                                                    'Cart Value:',
                                                    style: theme
                                                        .textTheme.headline3
                                                        .copyWith(
                                                            color: kLightColor),
                                                  ).tr(),
                                                  SizedBox(width: 20.0),
                                                  Text(
                                                    '${_cartData.currency} ${_cartData.totalSavedCartValue.toStringAsFixed(0)}',
                                                    //+ _cartData.deliveryCharge.toStringAsFixed(0)
                                                    style: theme
                                                        .textTheme.headline3,
                                                  )
                                                ],
                                              ),
                                              if (_cartData.deliveryCharge !=
                                                      null &&
                                                  (_cartData.deliveryCharge >
                                                      0))
                                                Row(
                                                  children: [
                                                    Spacer(),
                                                    Text(
                                                      'Delivery Charge:',
                                                      style: theme
                                                          .textTheme.headline3
                                                          .copyWith(
                                                              color:
                                                                  kLightColor),
                                                    ).tr(),
                                                    SizedBox(width: 20.0),
                                                    Text(
                                                      '${_cartData.currency} ${_cartData.deliveryCharge.toStringAsFixed(2)}',
                                                      style: theme
                                                          .textTheme.headline3,
                                                    )
                                                  ],
                                                ),
                                              if (gst != null)
                                                Row(
                                                  children: [
                                                    Spacer(),
                                                    Text(
                                                      'GST (${gst.toStringAsFixed(0) ?? ''}%):',
                                                      style: theme
                                                          .textTheme.headline3
                                                          .copyWith(
                                                              color:
                                                                  kLightColor),
                                                    ),
                                                    SizedBox(width: 20.0),
                                                    Text(
                                                      '${_cartData.currency} ${((_cartData.totalSavedCartValue * gst) / 100).toStringAsFixed(2)}' ??
                                                          '',
                                                      style: theme
                                                          .textTheme.headline3,
                                                    )
                                                  ],
                                                ),
                                              if (gst != null &&
                                                  _cartData != null)
                                                Row(
                                                  children: [
                                                    Spacer(),
                                                    Text(
                                                      'Total Amount:',
                                                      style: theme
                                                          .textTheme.bodyText1,
                                                    ).tr(),
                                                    SizedBox(width: 20.0),
                                                    if (_cartData
                                                            .deliveryCharge !=
                                                        null)
                                                      Text(
                                                        '${_cartData.currency} ${(double.parse(((_cartData.totalSavedCartValue * gst) / 100).toStringAsFixed(2)) + double.parse(_cartData.totalSavedCartValue.toStringAsFixed(0)) + double.parse(_cartData.deliveryCharge.toStringAsFixed(2))).toStringAsFixed(2)}' ??
                                                            '',
                                                        style: theme.textTheme
                                                            .headline3,
                                                      )
                                                  ],
                                                ),
                                            ],
                                          )
                                        : Center(
                                            child: CircularProgressIndicator()),
                                    SizedBox(height: 30.0),
                                    if (gst != null)
                                      Center(
                                        child: LargeButton(
                                          text: 'ONLINE PAYMENT'.tr(),
                                          color: theme.primaryColor,
                                          onPressed: () async {
                                            List<DishModel> expiredAndSoldList =
                                                expiredOrSoldItems(cart);
                                            if (_cartData.currency != null) {
                                              if (expiredAndSoldList.length >
                                                  0) {
                                                _showWarningAlert();
                                              } else {
                                                bool isValidate =
                                                    await validateCart(cart);
                                                if (isValidate) {
                                                  _initiatePayment(
                                                      _cartData.currency,
                                                      customerData,
                                                      _cartData
                                                          .deliveryAddressData,
                                                      '${(double.parse(((_cartData.totalSavedCartValue * gst) / 100).toStringAsFixed(2)) + double.parse(_cartData.totalSavedCartValue.toStringAsFixed(0)) + double.parse(_cartData.deliveryCharge.toStringAsFixed(2))).toStringAsFixed(2)}');
                                                } else {
                                                  _showWarningAlert();
                                                }
                                              }
                                            } else {
                                              Toast.show(
                                                  'Something went wrong, please clear the cart and try again',
                                                  context,
                                                  duration: Toast.LENGTH_LONG);
                                            }
                                          },
                                        ),
                                      ),
                                    SizedBox(height: 20.0),
                                    if (gst != null)
                                      Center(
                                        child: LargeButton(
                                          text: 'CASH ON DELIVERY'.tr(),
                                          color: theme.primaryColor,
                                          onPressed: () async {
                                            if (_cartData.currency != null) {
                                              if (expiredOrSoldItems(cart)
                                                      .length >
                                                  0) {
                                                _showWarningAlert();
                                              } else {
                                                bool isValidate =
                                                    await validateCart(cart);
                                                if (isValidate) {
                                                  _confirmCOD(
                                                      context,
                                                      _cartData,
                                                      customerData,
                                                      _cartData
                                                          .deliveryAddressData,
                                                      '${(double.parse(((_cartData.totalSavedCartValue * gst) / 100).toStringAsFixed(2)) + double.parse(_cartData.totalSavedCartValue.toStringAsFixed(0)) + double.parse(_cartData.deliveryCharge.toStringAsFixed(2))).toStringAsFixed(2)}');
                                                } else {
                                                  _showWarningAlert();
                                                }
                                              }
                                            } else {
                                              Toast.show(
                                                  'Something went wrong, please clear the cart and try again',
                                                  context,
                                                  duration: Toast.LENGTH_LONG);
                                            }
                                          },
                                        ),
                                      ),
                                    SizedBox(height: screenSize.height * 0.02),
                                  ],
                                ),
                              )
                            : Center(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 50.0),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: screenSize.width * 0.7,
                                        child: Image.asset(
                                            'assets/images/empty_cart.png'),
                                      ),
                                      SizedBox(height: 20.0),
                                      Text(
                                        'Your cart is empty',
                                        style: TextStyle(fontSize: 20.0),
                                      ).tr(),
                                      SizedBox(height: 20.0),
                                    ],
                                  ),
                                ),
                              )
                        // Consumer<CartData>(
                        //   builder: (context, _cartData, child) {
                        //     var cart = [];
                        //     if (_cartData == null) {
                        //       cart = [];
                        //     } else {
                        //       cart = _cartData.savedCart.values.toList();
                        //       if (cart.length > 0) {
                        //         _cartData.setCurrency(
                        //             currency: cart[0]['dish']['currency'],
                        //             isListen: false);
                        //       }
                        //     }
                        //
                        //     return cart.length > 0
                        //         ? Container(
                        //             padding: EdgeInsets.symmetric(
                        //                 vertical: 20.0, horizontal: 20.0),
                        //             child: Column(
                        //               crossAxisAlignment:
                        //                   CrossAxisAlignment.start,
                        //               children: [
                        //                 AnimatedSwitcher(
                        //                   duration: Duration(milliseconds: 200),
                        //                   transitionBuilder: (Widget child,
                        //                       Animation<double> animation) {
                        //                     return ScaleTransition(
                        //                         child: child, scale: animation);
                        //                   },
                        //                   child: _cartData.isHomeDelivery
                        //                       ? Column(
                        //                           children: [
                        //                             Container(
                        //                               padding:
                        //                                   EdgeInsets.all(15.0),
                        //                               decoration: BoxDecoration(
                        //                                   color:
                        //                                       Colors.grey.shade50,
                        //                                   borderRadius:
                        //                                       BorderRadius
                        //                                           .circular(
                        //                                               10.0)),
                        //                               child: Column(
                        //                                 crossAxisAlignment:
                        //                                     CrossAxisAlignment
                        //                                         .start,
                        //                                 children: [
                        //                                   Row(
                        //                                     children: [
                        //                                       Text(
                        //                                         'Delivery Address',
                        //                                         style: theme
                        //                                             .textTheme
                        //                                             .bodyText1,
                        //                                       ).tr(),
                        //                                       Spacer(),
                        //                                       if (customerData[
                        //                                               'deliveryAddresses'] !=
                        //                                           null)
                        //                                         TextButton(
                        //                                           onPressed: () {
                        //                                             _addressChangeDialog(
                        //                                                 context,
                        //                                                 theme,
                        //                                                 customerData);
                        //                                           },
                        //                                           child: Text(
                        //                                                   'Change')
                        //                                               .tr(),
                        //                                         ),
                        //                                       TextButton(
                        //                                         onPressed:
                        //                                             () async {
                        //                                           _addDeliveryAddress(
                        //                                               context,
                        //                                               customerData);
                        //                                         },
                        //                                         child: Text(
                        //                                                 'Add New')
                        //                                             .tr(),
                        //                                       ),
                        //                                     ],
                        //                                   ),
                        //                                   customerData['deliveryAddresses'] !=
                        //                                               null &&
                        //                                           customerData[
                        //                                                   'deliveryAddresses'] !=
                        //                                               []
                        //                                       ? Text(
                        //                                           _cartData.deliveryAddressData !=
                        //                                                   null
                        //                                               ? _cartData
                        //                                                       .deliveryAddressData[
                        //                                                   'address']
                        //                                               : 'Please select a delivery address',
                        //                                           style: theme
                        //                                               .textTheme
                        //                                               .subtitle2,
                        //                                         )
                        //                                       : Text(
                        //                                           'No address found, please add a new address',
                        //                                           style: theme
                        //                                               .textTheme
                        //                                               .headline3
                        //                                               .copyWith(
                        //                                                   color:
                        //                                                       kLightColor),
                        //                                         ).tr(),
                        //                                 ],
                        //                               ),
                        //                             ),
                        //                             SizedBox(
                        //                                 height:
                        //                                     screenSize.height *
                        //                                         0.03),
                        //                           ],
                        //                         )
                        //                       : SizedBox(),
                        //                 ),
                        //                 Column(
                        //                   children: List.generate(
                        //                     cart.length,
                        //                     (index) {
                        //                       DishModel dish = DishModel.fromJson(
                        //                           cart[index]['dish']);
                        //                       return Column(
                        //                         crossAxisAlignment:
                        //                             CrossAxisAlignment.start,
                        //                         children: [
                        //                           CustomerDishItemCard(
                        //                             dish: dish,
                        //                             userLocation: context
                        //                                 .watch<
                        //                                     GlobalDishProvider>()
                        //                                 .userLatLong,
                        //                           ),
                        //                           if (dish.isHomeDelivery !=
                        //                                   null &&
                        //                               dish.isHomeDelivery ==
                        //                                   'true' &&
                        //                               !deliveryNotAvailableForDishes
                        //                                   .contains(dish
                        //                                       .productOfferingId))
                        //                             Row(
                        //                               children: [
                        //                                 Text(
                        //                                   'Home Delivery'
                        //                                       .toUpperCase(),
                        //                                   style: theme.textTheme
                        //                                       .bodyText2,
                        //                                 ).tr(),
                        //                                 Padding(
                        //                                   padding:
                        //                                       const EdgeInsets
                        //                                               .only(
                        //                                           bottom: 8.0),
                        //                                   child: Checkbox(
                        //                                     value: cart[index][
                        //                                                 'isHomeDelivery'] !=
                        //                                             'true'
                        //                                         ? false
                        //                                         : true,
                        //                                     activeColor: theme
                        //                                         .primaryColor,
                        //                                     onChanged: (value) {
                        //                                       _cartData
                        //                                           .toggleHomeDelivery(
                        //                                         dish,
                        //                                         value.toString(),
                        //                                       );
                        //                                       _selectDefaultDeliveryAddress(
                        //                                           customerData);
                        //                                       _isHomeDeliveryAvailable(
                        //                                         _cartData,
                        //                                         customerData,
                        //                                       );
                        //                                     },
                        //                                   ),
                        //                                 ),
                        //                               ],
                        //                             ),
                        //                           if (deliveryNotAvailableForDishes
                        //                               .contains(
                        //                                   dish.productOfferingId))
                        //                             Padding(
                        //                               padding: const EdgeInsets
                        //                                       .symmetric(
                        //                                   vertical: 10.0),
                        //                               child: Text(
                        //                                 'Home delivery not available for current address',
                        //                                 style: theme
                        //                                     .textTheme.headline3
                        //                                     .copyWith(
                        //                                         color:
                        //                                             kLightColor),
                        //                               ).tr(),
                        //                             ),
                        //                           Padding(
                        //                             padding: EdgeInsets.symmetric(
                        //                                 vertical: 5.0),
                        //                             child: Divider(),
                        //                           ),
                        //                         ],
                        //                       );
                        //                     },
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                     height: screenSize.height * 0.02),
                        //                 Container(
                        //                   decoration: BoxDecoration(
                        //                       border: Border.all(),
                        //                       borderRadius:
                        //                           BorderRadius.circular(5.0)),
                        //                   child: Row(
                        //                     children: [
                        //                       Expanded(
                        //                         flex: 2,
                        //                         child: Container(
                        //                           padding: EdgeInsets.symmetric(
                        //                               horizontal: 10.0),
                        //                           child: TextFormField(
                        //                             decoration: InputDecoration(
                        //                               hintText:
                        //                                   'Enter Coupon Code'
                        //                                       .tr(),
                        //                               border: InputBorder.none,
                        //                             ),
                        //                           ),
                        //                         ),
                        //                       ),
                        //                       Expanded(
                        //                         child: Container(
                        //                           color: Colors.blueGrey,
                        //                           child: FlatButton(
                        //                             padding: EdgeInsets.all(15.0),
                        //                             child: Text(
                        //                               'APPLY',
                        //                               style: TextStyle(
                        //                                   color: Colors.white),
                        //                             ).tr(),
                        //                             color: Colors.blueGrey,
                        //                             onPressed: () {},
                        //                           ),
                        //                         ),
                        //                       )
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(height: 30.0),
                        //                 if (expiredOrSoldDishes.length > 0)
                        //                   Container(
                        //                     padding: EdgeInsets.symmetric(
                        //                         horizontal: 10.0, vertical: 10.0),
                        //                     color: Colors.red.shade50,
                        //                     child: Column(
                        //                       children: [
                        //                         Text(
                        //                           'This cart contains sold or closed items, please clear them before proceeding',
                        //                           style:
                        //                               theme.textTheme.bodyText1,
                        //                           textAlign: TextAlign.center,
                        //                         ),
                        //                         TextButton(
                        //                           onPressed: () {
                        //                             _clearExpiredOrSoldDishes(
                        //                                 expiredOrSoldDishes,
                        //                                 _cartData);
                        //                           },
                        //                           child: Text('Clear'),
                        //                         )
                        //                       ],
                        //                     ),
                        //                   ),
                        //                 SizedBox(height: 30.0),
                        //                 _cartData.currency != null && gst != null
                        //                     ? Column(
                        //                         children: [
                        //                           Row(
                        //                             children: [
                        //                               Spacer(),
                        //                               Text(
                        //                                 'Cart Value:',
                        //                                 style: theme
                        //                                     .textTheme.headline3
                        //                                     .copyWith(
                        //                                         color:
                        //                                             kLightColor),
                        //                               ).tr(),
                        //                               SizedBox(width: 20.0),
                        //                               Text(
                        //                                 '${_cartData.currency} ${(_cartData.totalSavedCartValue - _cartData.deliveryCharge).toStringAsFixed(2)}',
                        //                                 style: theme
                        //                                     .textTheme.headline3,
                        //                               )
                        //                             ],
                        //                           ),
                        //                           if (_cartData.deliveryCharge >
                        //                               0)
                        //                             Row(
                        //                               children: [
                        //                                 Spacer(),
                        //                                 Text(
                        //                                   'Delivery Charge:',
                        //                                   style: theme
                        //                                       .textTheme.headline3
                        //                                       .copyWith(
                        //                                           color:
                        //                                               kLightColor),
                        //                                 ).tr(),
                        //                                 SizedBox(width: 20.0),
                        //                                 Text(
                        //                                   '${_cartData.currency} ${_cartData.deliveryCharge.toStringAsFixed(2)}',
                        //                                   style: theme.textTheme
                        //                                       .headline3,
                        //                                 )
                        //                               ],
                        //                             ),
                        //                           if (gst != null)
                        //                             Row(
                        //                               children: [
                        //                                 Spacer(),
                        //                                 Text(
                        //                                   'GST (${gst ?? ''}%):',
                        //                                   style: theme
                        //                                       .textTheme.headline3
                        //                                       .copyWith(
                        //                                           color:
                        //                                               kLightColor),
                        //                                 ),
                        //                                 SizedBox(width: 20.0),
                        //                                 Text(
                        //                                   '${_cartData.currency} ${((_cartData.totalSavedCartValue * gst) / 100).toStringAsFixed(2)}' ??
                        //                                       '',
                        //                                   style: theme.textTheme
                        //                                       .headline3,
                        //                                 )
                        //                               ],
                        //                             ),
                        //                           if (gst != null &&
                        //                               _cartData != null)
                        //                             Row(
                        //                               children: [
                        //                                 Spacer(),
                        //                                 Text(
                        //                                   'Total Amount:',
                        //                                   style: theme.textTheme
                        //                                       .bodyText1,
                        //                                 ).tr(),
                        //                                 SizedBox(width: 20.0),
                        //                                 Text(
                        //                                   '${_cartData.currency} ${(((_cartData.totalSavedCartValue * gst) / 100) + _cartData.totalSavedCartValue).toStringAsFixed(2)}' ??
                        //                                       '',
                        //                                   style: theme.textTheme
                        //                                       .headline3,
                        //                                 )
                        //                               ],
                        //                             ),
                        //                         ],
                        //                       )
                        //                     : Center(
                        //                         child:
                        //                             CircularProgressIndicator()),
                        //                 SizedBox(height: 30.0),
                        //                 if (gst != null)
                        //                   Center(
                        //                     child: LargeButton(
                        //                       text: 'ONLINE PAYMENT'.tr(),
                        //                       color: theme.primaryColor,
                        //                       onPressed: () async {
                        //                         List<DishModel>
                        //                             expiredAndSoldList =
                        //                             expiredOrSoldItems(cart);
                        //                         if (_cartData.currency != null) {
                        //                           if (expiredAndSoldList.length >
                        //                               0) {
                        //                             _showWarningAlert();
                        //                           } else {
                        //                             bool isValidate =
                        //                                 await validateCart(cart);
                        //                             if (isValidate) {
                        //                               _initiatePayment(
                        //                                   _cartData.currency,
                        //                                   customerData,
                        //                                   _cartData
                        //                                       .deliveryAddressData);
                        //                             } else {
                        //                               _showWarningAlert();
                        //                             }
                        //                           }
                        //                         } else {
                        //                           Toast.show(
                        //                               'Something went wrong, please clear the cart and try again',
                        //                               context,
                        //                               duration:
                        //                                   Toast.LENGTH_LONG);
                        //                         }
                        //                       },
                        //                     ),
                        //                   ),
                        //                 SizedBox(height: 20.0),
                        //                 if (gst != null)
                        //                   Center(
                        //                     child: LargeButton(
                        //                       text: 'CASH ON DELIVERY'.tr(),
                        //                       color: theme.primaryColor,
                        //                       onPressed: () async {
                        //                         if (_cartData.currency != null) {
                        //                           if (expiredOrSoldItems(cart).length > 0) {
                        //                             _showWarningAlert();
                        //                           } else {
                        //                             bool isValidate = await validateCart(cart);
                        //                             if (isValidate) {
                        //                               _confirmCOD(context, _cartData, customerData, _cartData.deliveryAddressData);
                        //                             } else {
                        //                               _showWarningAlert();
                        //                             }
                        //                           }
                        //                         } else {
                        //                           Toast.show(
                        //                               'Something went wrong, please clear the cart and try again',
                        //                               context,
                        //                               duration:
                        //                                   Toast.LENGTH_LONG);
                        //                         }
                        //                       },
                        //                     ),
                        //                   ),
                        //                 SizedBox(
                        //                     height: screenSize.height * 0.02),
                        //               ],
                        //             ),
                        //           )
                        //         : Center(
                        //             child: Padding(
                        //               padding: const EdgeInsets.only(top: 50.0),
                        //               child: Column(
                        //                 children: [
                        //                   Container(
                        //                     width: screenSize.width * 0.7,
                        //                     child: Image.asset(
                        //                         'assets/images/empty_cart.png'),
                        //                   ),
                        //                   SizedBox(height: 20.0),
                        //                   Text(
                        //                     'Your cart is empty',
                        //                     style: TextStyle(fontSize: 20.0),
                        //                   ).tr(),
                        //                   SizedBox(height: 20.0),
                        //                 ],
                        //               ),
                        //             ),
                        //           );
                        //   },
                        // ),
                        ),
                  ],
                ),
              ),
            )
          : Center(
              child: CircularProgressIndicator(),
            ),
    );
  }
}

class ClearCartAlert extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Provider<CartData>(
        create: (context) => CartData(),
        builder: (context, _) {
          return AlertDialog(
            title: Text('Are you sure?'),
            content: SingleChildScrollView(
              child: ListBody(
                children: <Widget>[
                  Text(
                      'If confirmed all the item in the cart will be removed.'),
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
                child: Text('Confirm'),
                onPressed: () {
                  context.read<CartData>().resetCart();
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        });
  }
}

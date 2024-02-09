import 'dart:async';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp/components/custom_dialog_box.dart';
import 'package:foodapp/screens/customer/customer_deliver_addresses.dart';
import 'package:foodapp/screens/login_screen.dart';
import 'package:foodapp/screens/select_role_screen/select_role_functions.dart';
import 'package:latlong2/latlong.dart';
// import 'package:logger/logger.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../components/customer_dish_item_card.dart';
import '../../components/large_button.dart';
import '../../models/dish_model.dart';
import '../../providers/cart_data.dart';
import '../../providers/customer_data_provider.dart';
import '../../providers/global_dish_provider.dart';
import '../../providers/gst_and_commission_provider.dart';
import '../../services/dish.dart';
import '../../services/payment.dart';
import '../../services/user_account.dart';
import '../../utilities/address_pick_map.dart';
import '../../utilities/constants.dart';
import '../../utilities/shared_pref/shared_pref_util.dart';
import 'customer_orders_screen.dart';

class CustomerCartScreen extends StatefulWidget {
  const CustomerCartScreen({Key? key}) : super(key: key);

  @override
  _CustomerCartScreenState createState() => _CustomerCartScreenState();
}

class _CustomerCartScreenState extends State<CustomerCartScreen> {
  late Razorpay _razorpay;
  bool _loading = false;
  List<String> deliveryNotAvailableForDishes = [];
  bool notAvailableToAddress = false;
  bool customerLoggedIn  = false;

  @override
  void initState() {
    super.initState();
    customerLoggedIn = isCustomerLoggedIn();
    // Logger().e("print customerLoggedIn Value $customerLoggedIn");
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
        paymentId: response.paymentId!,
        orderId: response.orderId!,
        signature: response.signature!);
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
    Fluttertoast.showToast(
        msg: "Payment was unsuccessful".tr(),
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {}

  //
  void _initiatePayment(
      String currency, Map customerData, Map? deliveryAddressData) async {
    if (context.read<CartData>().isHomeDelivery == true &&
        context.read<CartData>().deliveryAddressData == null) {
      Fluttertoast.showToast(
          msg: 'Please add a delivery address to place the order'.tr(),
          toastLength: Toast.LENGTH_LONG);
      return;
    }

    Payment payment = Payment();
    setState(() {
      _loading = true;
    });
    double gstPercentage = await context.read<GstAndCommissionProvider>().gst;
    var createOrder = await payment.generateOrderId(
        gstPercentage, currency, customerData, deliveryAddressData);
    setState(() {
      _loading = false;
    });
    String? customerPhone = PreferenceUtils.getString('customerPhone');
    String? customerEmail = PreferenceUtils.getString('customerEmail');
    var options = {
      'key': razorPayLiveKey,
      'order_id': (createOrder as Map)['orderDetails']['razorpayOrderId'],
      'currency': currency,
      'prefill': {
        'contact': customerPhone,
        'email': customerEmail,
      },
      "theme": {"color": "#fe772c"}
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      // // // print(e);
    }
  }

  Future<void> _confirmCOD(
      cartData, Map customerData, Map? deliveryAddressData) async {
    if (context.read<CartData>().isHomeDelivery == true &&
        context.read<CartData>().deliveryAddressData == null) {
      Fluttertoast.showToast(
          msg: 'Please add a delivery address to place the order'.tr(),
          toastLength: Toast.LENGTH_LONG);
      return;
    }
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Are you sure?'),
          content: SingleChildScrollView(
            child: ListBody(
              children: const <Widget>[
                Text('Please confirm to place cash on delivery order'),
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
              child: const Text('Place Order'),
              onPressed: () {
                Navigator.of(context).pop();
                _cashOnDelivery(
                    cartData.currency, customerData, deliveryAddressData);
              },
            ),
          ],
        );
      },
    );
  }

  void _cashOnDelivery(
      String currency, Map customerData, Map? deliveryAddressData) async {
    Payment payment = Payment();
    setState(() {
      _loading = true;
    });
    double gstPercentage = await context.read<GstAndCommissionProvider>().gst;
    var createOrder = await payment.generateCODOrder(
        gstPercentage, currency, customerData, deliveryAddressData);
    setState(() {
      _loading = false;
    });

    String paymentMode = (createOrder as Map)['orderDetails']['paymentMode'];

    if (paymentMode != 'cod') {
      context.read<CartData>().resetCart();
      _refreshCustomerHome();
      _showSuccessAlert(context);
      // Navigator.push(context,
      //     MaterialPageRoute(builder: (context) => CustomerOrdersScreen()));
    } else {
      Fluttertoast.showToast(
          msg: "Something went wrong, please try again".tr(),
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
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
            title: const Text('Are you sure?').tr(),
            content: SingleChildScrollView(
              child: ListBody(
                children: const <Widget>[
                  Text(
                      'If confirmed all the dishes in the cart will be removed.'),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text('Cancel').tr(),
                onPressed: () {
                  Navigator.of(screenContext).pop();
                },
              ),
              TextButton(
                child: const Text('Confirm').tr(),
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

  bool _isClosed(DishModel dish) {
    DateTime timeNow = DateTime.now();
    var format = DateFormat("h:mma, dd MMMM yyyy");
    DateTime endTime = format.parse(dish.orderCloseDateTime!);
    if (timeNow.isBefore(endTime)) {
      return false;
    } else {
      return true;
    }
  }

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
      bool isValidate = true;
      for (var item in cartItem) {
        DishModel? liveDish =
            await Dish().getDish(item['dish']['productOfferingId']);
        int remainingDish = (liveDish?.servingCount as int) -
            (liveDish?.totalQuantitySold as int);
        if ((liveDish?.totalQuantitySold >= liveDish?.servingCount) ||
            (item['count'] > remainingDish)) {
          isValidate = false;
          context.read<CartData>().removeSingleDishData(liveDish!);
        }
      }
      setState(() {
        _loading = false;
      });
      _refreshCustomerHome();
      return isValidate;
    } else {
      return true;
    }
  }

  //this returns expired and sold items
  List<DishModel> expiredOrSoldItems(List cartData) {
    List<DishModel> expiredOrSoldItemsList = [];
    if (cartData.isNotEmpty) {
      for (var item in cartData) {
        DishModel dish = DishModel.fromJson(item['dish']);
        bool isSold = _isSold(dish);
        bool isClosed = _isClosed(dish);
        if (isSold) {
          if (!expiredOrSoldItemsList.contains(dish)) {
            expiredOrSoldItemsList.add(dish);
          }
        }
        if (isClosed) {
          if (!expiredOrSoldItemsList.contains(dish)) {
            expiredOrSoldItemsList.add(dish);
          }
        }
      }
    }
    return expiredOrSoldItemsList;
  }

  //warning dialogue
  Future<void> _showWarningAlert(
      {required String title, required String bodyTitle}) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title).tr(),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(bodyTitle).tr(),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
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
      dialogType: DialogType.success,
      animType: AnimType.bottomSlide,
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
  void _addDeliveryAddress(
      BuildContext context, Map<String, dynamic> customerData) async {
    String? customerId = PreferenceUtils.getString('customerId');
    List<Map> addressList = [];
    PickedAddressData? newAddress = await pickAddress(context, customerData);
    if (newAddress != null &&
        newAddress.address != null &&
        newAddress.address != '') {
      if (customerData['deliveryAddresses'] != null &&
          customerData['deliveryAddresses'] != []) {
        // // print(
        // "inside  if customerData['deliveryAddresses'] != null && customerData['deliveryAddresses'] != []");
        List<Map> oldDeliveryAddressList = [];
        for (Map address in customerData['deliveryAddresses']) {
          address['isDefault'] = 'false';
          oldDeliveryAddressList.add(address);
        }

        // // print("oldDeliveryAddressList $oldDeliveryAddressList");

        Map newPickedAddress = {
          'address': newAddress.address,
          'isDefault': 'true',
          'geoCode': {
            'lat': newAddress.lat,
            'long': newAddress.long,
          },
          'createdOn': DateTime.now().toIso8601String()
        };
        // // print("newPickedAddress $newPickedAddress");
        addressList.add(newPickedAddress);
        addressList = addressList + oldDeliveryAddressList;
        // // print("addressList $addressList");
      } else {
        // // print("inside else");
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
        // // print("else inside addressList $addressList");
      }
      setState(() {
        _loading = true;
      });
      if (customerId != null) {
        // // print("inside addressList customerId != null");
        bool addAddress = await UserAccount()
            .addDeliveryAddress(addressList: addressList, userId: customerId);
        // // print("inside addressList customerId != null // // print addAddress bool $addAddress");
        setState(() {
          _loading = false;
        });
        if (addAddress) {
          // // print("inside if addAddress == true");
          context.read<CustomerDataProvider>().getUserData();
          // // print("after context.read<CustomerDataProvider>().getUserData();");
          context.read<CartData>().setAddress(addressList[0]);
          // // print("context.read<CartData>().setAddress(addressList[0]);");
          _isHomeDeliveryAvailable(
            context.read<CartData>(),
            customerData,
          );
          // // print("_isHomeDeliveryAvailable(context.read<CartData>(),customerData,);");
        }
      }
    }
  }

  //this will select the default delivery address
  void _selectDefaultDeliveryAddress(Map customerData) {
    // // print("selectDefaultDeliveryAddress(customerData)");
    CartData cartData = context.read<CartData>();
    // // print("cartData.deliveryAddressData ${cartData.deliveryAddressData}");
    // // print(
    // "customerData['deliveryAddresses'] ${customerData['deliveryAddresses']}");
    // // print(
    // "customerData['deliveryAddresses'].length ${customerData['deliveryAddresses'].length}");
    if ((cartData.deliveryAddressData == null ||
            cartData.deliveryAddressData.isEmpty) &&
        customerData['deliveryAddresses'] != null &&
        customerData['deliveryAddresses'].length > 0) {
      // // print(
      // "customerData['deliveryAddresses'] != null && customerData['deliveryAddresses'].length > 0");
      for (Map address in customerData['deliveryAddresses']) {
        if (address['isDefault'] == 'true') {
          // // print("address['isDefault'] == 'true'");
          cartData.setAddress(address);
        }
      }
    }
  }

  //add delivery address
  void _addDeliveryAddressNew(Map<String, dynamic> customerData) async {
    setState(() {
      _loading = true;
    });
    // print("customerData address ${customerData['deliveryAddresses']}");
    if (customerData['deliveryAddresses'] != null &&
        customerData['deliveryAddresses'] != []) {
      // print(
      //     "inside  if customerData['deliveryAddresses'] != null && customerData['deliveryAddresses'] != []");
      List<Map> oldDeliveryAddressList = [];
      for (Map address in customerData['deliveryAddresses']) {
        address['isDefault'] = 'false';
        oldDeliveryAddressList.add(address);
      }
      // print("oldDeliveryAddressList $oldDeliveryAddressList");
      // // print("inside if addAddress == true");
      context.read<CustomerDataProvider>().getUserData();
      // // print("after context.read<CustomerDataProvider>().getUserData();");
      context.read<CartData>().setAddress(oldDeliveryAddressList[0]);
      // print(oldDeliveryAddressList[0]);
      context.read<CartData>().setAddress(customerData['deliveryAddresses'][0]);
      // print("context.read<CartData>().setAddress(addressList[0]);");
      _isHomeDeliveryAvailable(
        context.read<CartData>(),
        customerData,
      );
      _selectDefaultDeliveryAddress(customerData);
      // // print("_isHomeDeliveryAvailable(context.read<CartData>(),customerData,);");
    }
    setState(() {
      _loading = false;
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
          title: const Text('Select an address').tr(),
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
                  const Divider()
                ],
              );
            })),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Close').tr(),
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
    // // print("_isHomeDeliveryAvailable");
    //when called loop through cart and add dish ids to the not deliverable list
    // // print(
    // "customerData['deliveryAddresses'] ${customerData['deliveryAddresses']}");
    // // print("cartData.deliveryAddressData ${cartData.deliveryAddressData}");
    setState(() {
      deliveryNotAvailableForDishes = <String>[];
    });
    const Distance distance = Distance();
    Map userAddressData = cartData.deliveryAddressData;
    //if no address selected then do nothing
    if (userAddressData == null) {
      return;
    }
    // // print("userAddressData $userAddressData");
    double userLat = userAddressData['geoCode']['lat'];
    double userLong = userAddressData['geoCode']['long'];

    //loop through cart and check if it's deliverable
    for (Map item in cartData.cart.values) {
      DishModel dish = item['dish'];
      if (item['isHomeDelivery'] == 'true') {
        double dishLat = double.parse(dish.pickupLocation.lat);
        double dishLong = double.parse(dish.pickupLocation.long);
        final double km = distance.as(LengthUnit.Kilometer,
            LatLng(userLat, userLong), LatLng(dishLat, dishLong));
        if (km.round() > int.parse(dish.deliveryDistance!)) {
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

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    final Map<String, dynamic>? customerData =
        context.watch<CustomerDataProvider>().customerData;
    final cart = context.watch<CartData>().savedCart.values.toList();
    List<DishModel> expiredOrSoldDishes = expiredOrSoldItems(cart);
    final double gst = context.watch<GstAndCommissionProvider>().gst;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart').tr(),
        actions: [
          if (cart.isNotEmpty)
            IconButton(
              onPressed: () {
                _clearCart(context);
              },
              icon: const Icon(Icons.delete_forever),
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
                      child: Consumer<CartData>(
                        builder: (context, cartData, child) {
                          var cart = [];
                          if (cartData == null) {
                            cart = [];
                          } else {
                            cart = cartData.savedCart.values.toList();
                            if (cart.isNotEmpty) {
                              cartData.setCurrency(
                                  currency: cart[0]['dish']['currency'],
                                  isListen: false);
                            }
                          }

                          return cart.isNotEmpty
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 20.0, horizontal: 20.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        transitionBuilder: (Widget child,
                                            Animation<double> animation) {
                                          return ScaleTransition(
                                              scale: animation, child: child);
                                        },
                                        child: cartData.isHomeDelivery
                                            ? Column(
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            15.0),
                                                    decoration: BoxDecoration(
                                                        color:
                                                            Colors.grey.shade50,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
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
                                                            const Spacer(),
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
                                                                child: const Text(
                                                                        'Change')
                                                                    .tr(),
                                                              ),
                                                            TextButton(
                                                              onPressed:
                                                                  () async {
                                                                final popped =
                                                                    await Navigator
                                                                        .push(
                                                                  context,
                                                                  CupertinoPageRoute(
                                                                      builder:
                                                                          (context) =>
                                                                              CustomerDeliveryAddresses(
                                                                                isFromCart: true,
                                                                              )),
                                                                );
                                                                // print(
                                                                //     "popped ${popped.toString()}");
                                                                if (popped ==
                                                                    true) {
                                                                  // print(
                                                                  //     "inside popped");
                                                                  _addDeliveryAddressNew(context
                                                                      .read<
                                                                          CustomerDataProvider>()
                                                                      .customerData);
                                                                }
                                                              },
                                                              child: const Text(
                                                                      'Add New')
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
                                                                cartData.deliveryAddressData !=
                                                                            null &&
                                                                        cartData.deliveryAddressData['address'] !=
                                                                            null
                                                                    ? cartData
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
                                                                    .headline3!
                                                                    .copyWith(
                                                                        color:
                                                                            kLightColor),
                                                              ).tr(),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(
                                                      height:
                                                          screenSize.height *
                                                              0.03),
                                                ],
                                              )
                                            : const SizedBox(),
                                      ),
                                      Column(
                                        children: List.generate(
                                          cart.length,
                                          (index) {
                                            DishModel dish = DishModel.fromJson(
                                                cart[index]['dish']);
                                            notAvailableToAddress =
                                                deliveryNotAvailableForDishes
                                                    .contains(
                                                        dish.productOfferingId);
                                            return Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                CustomerDishItemCard(
                                                  dish: dish,
                                                  userLocation: context
                                                      .watch<
                                                          GlobalDishProvider>()
                                                      .userLatLong,
                                                ),
                                                if (dish.isHomeDelivery !=
                                                        null &&
                                                    dish.isHomeDelivery ==
                                                        'true' &&
                                                    !deliveryNotAvailableForDishes
                                                        .contains(dish
                                                            .productOfferingId))
                                                  Row(
                                                    children: [
                                                      Text(
                                                        'Home Delivery'
                                                            .toUpperCase(),
                                                        style: theme.textTheme
                                                            .bodyText2,
                                                      ).tr(),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                bottom: 8.0),
                                                        child: Checkbox(
                                                          value: cart[index][
                                                                      'isHomeDelivery'] !=
                                                                  'true'
                                                              ? false
                                                              : true,
                                                          activeColor: theme
                                                              .primaryColor,
                                                          onChanged: (value) {
                                                            if(customerLoggedIn){
                                                              cartData
                                                                .toggleHomeDelivery(
                                                              dish,
                                                              value.toString(),
                                                            );
                                                            _selectDefaultDeliveryAddress(
                                                                customerData);
                                                            _isHomeDeliveryAvailable(
                                                              cartData,
                                                              customerData,
                                                            );
                                                            }else{
                                                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Please Login First.",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
                                                            }
                                                          },
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                if (deliveryNotAvailableForDishes
                                                    .contains(
                                                        dish.productOfferingId))
                                                  Padding(
                                                    padding: const EdgeInsets
                                                            .symmetric(
                                                        vertical: 10.0),
                                                    child: Text(
                                                      'Home delivery not available for current address',
                                                      style: theme
                                                          .textTheme.headline3!
                                                          .copyWith(
                                                              color:
                                                                  kLightColor),
                                                    ).tr(),
                                                  ),
                                                const Padding(
                                                  padding: EdgeInsets.symmetric(
                                                      vertical: 5.0),
                                                  child: Divider(),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                      // SizedBox(
                                      //     height: screenSize.height * 0.02),
                                      // Container(
                                      //   decoration: BoxDecoration(
                                      //       border: Border.all(),
                                      //       borderRadius:
                                      //           BorderRadius.circular(5.0)),
                                      //   child: Row(
                                      //     children: [
                                      //       Expanded(
                                      //         flex: 2,
                                      //         child: Container(
                                      //           padding: EdgeInsets.symmetric(
                                      //               horizontal: 10.0),
                                      //           child: TextFormField(
                                      //             decoration: InputDecoration(
                                      //               hintText:
                                      //                   'Enter Coupon Code'
                                      //                       .tr(),
                                      //               border: InputBorder.none,
                                      //             ),
                                      //           ),
                                      //         ),
                                      //       ),
                                      //       Expanded(
                                      //         child: Container(
                                      //           color: Colors.blueGrey,
                                      //           child: FlatButton(
                                      //             padding: EdgeInsets.all(15.0),
                                      //             child: Text(
                                      //               'APPLY',
                                      //               style: TextStyle(
                                      //                   color: Colors.white),
                                      //             ).tr(),
                                      //             color: Colors.blueGrey,
                                      //             onPressed: () {},
                                      //           ),
                                      //         ),
                                      //       )
                                      //     ],
                                      //   ),
                                      // ),
                                      // SizedBox(height: 30.0),
                                      if (expiredOrSoldDishes.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10.0, vertical: 10.0),
                                          color: Colors.red.shade50,
                                          child: Column(
                                            children: [
                                              Text(
                                                'This cart contains sold or closed items, please clear them before proceeding',
                                                style:
                                                    theme.textTheme.bodyText1,
                                                textAlign: TextAlign.center,
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  _clearExpiredOrSoldDishes(
                                                      expiredOrSoldDishes,
                                                      cartData);
                                                },
                                                child: const Text('Clear'),
                                              )
                                            ],
                                          ),
                                        ),
                                      const SizedBox(height: 10.0),
                                      cartData.currency != null
                                          ? Column(
                                              children: [
                                                Row(
                                                  children: [
                                                    const Spacer(),
                                                    Text(
                                                      'Cart Value:',
                                                      style: theme
                                                          .textTheme.headline3!
                                                          .copyWith(
                                                              color:
                                                                  kLightColor),
                                                    ).tr(),
                                                    const SizedBox(width: 20.0),
                                                    Text(
                                                      '${cartData.currency} ${(cartData.totalSavedCartValue - cartData.deliveryCharge).toStringAsFixed(2)}',
                                                      style: theme
                                                          .textTheme.headline3,
                                                    )
                                                  ],
                                                ),
                                                if (cartData.deliveryCharge > 0)
                                                  Row(
                                                    children: [
                                                      const Spacer(),
                                                      Text(
                                                        'Delivery Charge:',
                                                        style: theme.textTheme
                                                            .headline3!
                                                            .copyWith(
                                                                color:
                                                                    kLightColor),
                                                      ).tr(),
                                                      const SizedBox(
                                                          width: 20.0),
                                                      Text(
                                                        '${cartData.currency} ${cartData.deliveryCharge.toStringAsFixed(2)}',
                                                        style: theme.textTheme
                                                            .headline3,
                                                      )
                                                    ],
                                                  ),
                                                if (gst != null)
                                                  Row(
                                                    children: [
                                                      const Spacer(),
                                                      Text(
                                                        'GST ($gst%):',
                                                        style: theme.textTheme
                                                            .headline3!
                                                            .copyWith(
                                                                color:
                                                                    kLightColor),
                                                      ),
                                                      const SizedBox(
                                                          width: 20.0),
                                                      Text(
                                                        '${cartData.currency} ${((cartData.totalSavedCartValue * gst) / 100).toStringAsFixed(2)}',
                                                        style: theme.textTheme
                                                            .headline3,
                                                      )
                                                    ],
                                                  ),
                                                if (cartData != null)
                                                  Row(
                                                    children: [
                                                      const Spacer(),
                                                      Text(
                                                        'Total Amount:',
                                                        style: theme.textTheme
                                                            .bodyText1,
                                                      ).tr(),
                                                      const SizedBox(
                                                          width: 20.0),
                                                      Text(
                                                        '${cartData.currency} ${(((cartData.totalSavedCartValue * gst) / 100) + cartData.totalSavedCartValue).toStringAsFixed(2)}',
                                                        style: theme.textTheme
                                                            .headline3,
                                                      )
                                                    ],
                                                  ),
                                              ],
                                            )
                                          : const Center(
                                              child:
                                                  CircularProgressIndicator()),
                                      const SizedBox(height: 30.0),
                                      if (gst != null)
                                        Center(
                                          child: LargeButton(
                                            text: 'ONLINE PAYMENT'.tr(),
                                            color: theme.primaryColor,
                                            onPressed: () async {
                                              if(customerLoggedIn){
                                                List<DishModel>
                                                  expiredAndSoldList =
                                                  expiredOrSoldItems(cart);
                                              if (cartData.currency != null) {
                                                if (expiredAndSoldList
                                                    .isNotEmpty) {
                                                  _showWarningAlert(
                                                      title:
                                                          "One or more items in the cart is no longer available",
                                                      bodyTitle:
                                                          "Please search similar items from other chefs and try again or continue.");
                                                } else {
                                                  bool isValidate =
                                                      await validateCart(cart);
                                                  if (isValidate &&
                                                      !notAvailableToAddress) {
                                                    _initiatePayment(
                                                        cartData.currency,
                                                        customerData,
                                                        cartData
                                                            .deliveryAddressData);
                                                  } else if (notAvailableToAddress) {
                                                    _showWarningAlert(
                                                        title:
                                                            "Delivery Not Available at the address",
                                                        bodyTitle:
                                                            "Some of the items in your cart can't be delivered at your address");
                                                  } else {
                                                    _showWarningAlert(
                                                        title:
                                                            "One or more items in the cart is no longer available",
                                                        bodyTitle:
                                                            "Please search similar items from other chefs and try again or continue.");
                                                  }
                                                }
                                              } else {
                                                Fluttertoast.showToast(
                                                    msg:
                                                        'Something went wrong, please clear the cart and try again',
                                                    toastLength:
                                                        Toast.LENGTH_LONG);
                                              }
                                              }else{
                                                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Please Login First.",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
                                              }
                                            },
                                          ),
                                        ),
                                      const SizedBox(height: 20.0),
                                      if (gst != null)
                                        Center(
                                          child: LargeButton(
                                            text: 'CASH ON DELIVERY'.tr(),
                                            color: theme.primaryColor,
                                            onPressed: () async {
                                              if(customerLoggedIn){
                                                if (cartData.currency != null) {
                                                if (expiredOrSoldItems(cart)
                                                    .isNotEmpty) {
                                                  _showWarningAlert(
                                                      title:
                                                          "One or more items in the cart is no longer available",
                                                      bodyTitle:
                                                          "Please search similar items from other chefs and try again or continue.");
                                                } else {
                                                  bool isValidate =
                                                      await validateCart(cart);
                                                  if (isValidate &&
                                                      !notAvailableToAddress) {
                                                    try {
                                                      if (mounted) {
                                                        _confirmCOD(
                                                            cartData,
                                                            customerData,
                                                            cartData
                                                                .deliveryAddressData);
                                                      }
                                                    } catch (e) {
                                                      // // print(e);
                                                    }
                                                  } else if (notAvailableToAddress) {
                                                    _showWarningAlert(
                                                        title:
                                                            "Delivery Not Available at the address",
                                                        bodyTitle:
                                                            "Some of the items in your cart can't be delivered at your address");
                                                  } else {
                                                    _showWarningAlert(
                                                        title:
                                                            "One or more items in the cart is no longer available",
                                                        bodyTitle:
                                                            "Please search similar items from other chefs and try again or continue.");
                                                  }
                                                }
                                              } else {
                                                Fluttertoast.showToast(
                                                    msg:
                                                        'Something went wrong, please clear the cart and try again',
                                                    toastLength:
                                                        Toast.LENGTH_LONG);
                                              }
                                              }else{
                                                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Please Login First.",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
                                              }
                                            },
                                          ),
                                        ),
                                      SizedBox(
                                          height: screenSize.height * 0.02),
                                    ],
                                  ),
                                )
                              : Center(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 50.0),
                                    child: Column(
                                      children: [
                                        SizedBox(
                                          width: screenSize.width * 0.7,
                                          child: Image.asset(
                                              'assets/images/empty_cart.png'),
                                        ),
                                        const SizedBox(height: 20.0),
                                        const Text(
                                          'Your cart is empty',
                                          style: TextStyle(fontSize: 20.0),
                                        ).tr(),
                                        const SizedBox(height: 20.0),
                                      ],
                                    ),
                                  ),
                                );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            )
          : const Center(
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
            title: const Text('Are you sure?'),
            content: SingleChildScrollView(
              child: ListBody(
                children: const <Widget>[
                  Text(
                      'If confirmed all the data in the cart will be removed.'),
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
                child: const Text('Confirm'),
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

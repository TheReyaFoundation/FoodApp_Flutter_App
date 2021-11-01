import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:cricview/components/small_chip.dart';

// import 'package:foodapp_master/models/order_model.dart';
import 'package:cricview/providers/customer_orders_provider.dart';
import 'package:cricview/screens/customer/show_qr_screen.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:strings/strings.dart';
import 'addReview.dart';

// import 'r';
import 'package:cricview/utilities/size_config.dart';
import 'return.dart';

import 'dart:convert';
import 'package:cricview/services/network_helper.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

// import 'package:cricview/components/customer_image_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CustomerOrdersScreen extends StatefulWidget {
  @override
  _CustomerOrdersScreenState createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  final FirebaseAnalytics analytics = FirebaseAnalytics();

  final refreshController = RefreshController();
  List<dynamic> orderData;

  String _orderStatus(String status) {
    if (status == 'captured') {
      return 'Order Placed';
    } else if (status == 'picked') {
      return 'Order Picked';
    } else if (status == 'COD') {
      return 'Order Placed: COD';
    } else if (status == 'partialPicked') {
      return 'Partial Picked';
    } else {
      return 'Payment Failed';
    }
  }

  Color _getStatusColor(status) {
    if (status == 'captured') {
      return Colors.green;
    } else if (status == 'picked') {
      return Colors.grey;
    } else if (status == 'COD') {
      return Colors.orange;
    } else if (status == 'partialPicked') {
      return Colors.green.shade300;
    } else {
      return Colors.red;
    }
  }

  Future<List<dynamic>> consumerOrders() async {
    String url = kApiBaseUrl +
        '/order/getOrderByUsertype/consumer?appId=cricview_ecom'; //https://api.fac1world.com/order/getOrderByUsertype/consumer?appId=cricview_ecom
    SharedPreferences prefs = await SharedPreferences.getInstance();
    NetworkHelper networkHelper = NetworkHelper();
    print('####################Customer Id: ${prefs.getString('customerId')}');
    Map putBody = {"userId": prefs.getString('customerId')};

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    print("*********124------${response.body}");
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      print("**********127-----$responseData");
      // if (responseData['orders'].length > 0) {
      // print('orderData: ${responseData['orders']}');
      // List<OrderModel> ordersList = [];
      // for (var order in responseData['orders']) {
      //   OrderModel orderModel = OrderModel.fromJson(order);
      //   print(order);
      //   ordersList.add(orderModel);
      // }
      print(83);
      print(responseData["orders"].length);
      return responseData["orders"];
      // } else {
      //   return null;
      // }
    } else {
      return null;
    }
  }

  getOrder() async {
    orderData = await consumerOrders();
    orderData.sort((b, a) =>
        a['createdOn'].toString().compareTo(b['createdOn'].toString()));
    if (this.mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    analytics.setCurrentScreen(screenName: "buyer_order_history_screen");
    if (context.read<CustomerOrdersProvider>().orders != null)
      context.read<CustomerOrdersProvider>().fetchOrders();
    // getOrder();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    // final double blockSize = MediaQuery.of(context).size.height / 100;
    double hBlock = MediaQuery.of(context).size.height / 100;
    double wBlock = MediaQuery.of(context).size.width / 100;
    final customerOrdersProvider = Provider.of<CustomerOrdersProvider>(context);
    // final orderData = customerOrdersProvider.orders;

    // print('*123**********************');
    // print(orderData[0]["productOfferingIds"]['9181fa84-c618-4157-a6e5-763f399e4889'].keys);
    // if(orderData)
    return Scaffold(
        appBar: AppBar(
          title: Text(
            'Order History',
          ).tr(),
        ),
        body: Consumer<CustomerOrdersProvider>(
          builder: (context, cart, child) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20.0, 20.0, 10.0, 0),
                  child: Row(
                    children: [
                      Text(
                        'Orders History',
                        style: theme.textTheme.headline2,
                      ).tr(),
                    ],
                  ),
                ),
                Expanded(
                  child: SmartRefresher(
                    controller: refreshController,
                    onRefresh: () {
                      customerOrdersProvider.fetchOrders();
                      refreshController.refreshCompleted();
                    },
                    child: customerOrdersProvider.orders != null
                        ? Container(
                            child: customerOrdersProvider.orders.length > 0
                                ? ListView.builder(
                                    itemCount:
                                        customerOrdersProvider.orders.length,
                                    itemBuilder: (context, index) {
                                      print(index);
                                      final String productOfferingIds =
                                          customerOrdersProvider.orders[index]
                                              ["providerId"];
                                      final order =
                                          customerOrdersProvider.orders[index]
                                              ["productOfferingIds"][0];
                                      var value;
                                      var imageUrl;
                                      print('105');
                                      // print(order.keys);
                                      // var orderList = order.values;
                                      // value=orderList[index];
                                      order.forEach((k, v) {
                                        if (k != 'imageUrl') {
                                          value = k;
                                        } else {
                                          imageUrl = v;
                                        }
                                        print('110  $value');
                                        print('110  $v');
                                        // if(k=='imageUrl')
                                      });
                                      print('******************' +
                                          productOfferingIds.toString());
                                      print(
                                          '-----------------Name :${customerOrdersProvider.orders[index]}');
                                      return Card(
                                        child: Container(
                                          margin: EdgeInsets.symmetric(
                                              vertical:
                                                  SizeConfig.blockSizeVertical *
                                                      2),
                                          child: Column(
                                            children: [
                                              Container(
                                                height: hBlock * 14,
                                                width: wBlock * 95,
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      height: hBlock * 13,
                                                      width: wBlock * 30,
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(
                                                          left: 8.0,
                                                        ),
                                                        // child: Image.network(
                                                        //   '$imageUrl',
                                                        //   fit: BoxFit.fill,
                                                        // ),
                                                        child:
                                                            CachedNetworkImage(
                                                          imageUrl: imageUrl,
                                                          useOldImageOnUrlChange:
                                                              false,
                                                          fit: BoxFit.fitHeight,
                                                          placeholder:
                                                              (context, url) =>
                                                                  Container(
                                                            child: Center(
                                                              child: SizedBox(
                                                                width: 50,
                                                                height: 50,
                                                                child:
                                                                    CircularProgressIndicator(),
                                                              ),
                                                            ),
                                                          ),
                                                          errorWidget: (context,
                                                                  url, error) =>
                                                              Icon(Icons.error),
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(
                                                        width: wBlock * 10),
                                                    Expanded(
                                                      child: Text(
                                                        '${customerOrdersProvider.orders[index]["productOfferingIds"][0][value]["dishName"]}',
                                                        style: TextStyle(
                                                            color: Colors.black,
                                                            fontSize:
                                                                hBlock * 3),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                      color: Colors.grey),
                                                  borderRadius:
                                                      BorderRadius.circular(2),
                                                ),
                                              ),
                                              SizedBox(
                                                height: hBlock * 2,
                                              ),
                                              Container(
                                                height: hBlock * 5,
                                                width: wBlock * 95,
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              5.0),
                                                      child: Text(
                                                        'Track Package',
                                                        style: TextStyle(
                                                            color: Colors.black,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              5.0),
                                                      child: Icon(Icons
                                                          .arrow_forward_ios),
                                                    ),
                                                  ],
                                                ),
                                                decoration: BoxDecoration(
                                                  border: Border(
                                                    top: BorderSide(
                                                        color: Colors.grey),
                                                    left: BorderSide(
                                                        color: Colors.grey),
                                                    right: BorderSide(
                                                        color: Colors.grey),
                                                  ),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder: (context) =>
                                                              Return()));
                                                },
                                                child: Container(
                                                  height: hBlock * 5,
                                                  width: wBlock * 95,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(5.0),
                                                        child: Text(
                                                          'Return or Replace items',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.black,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600),
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(5.0),
                                                        child: Icon(Icons
                                                            .arrow_forward_ios),
                                                      ),
                                                    ],
                                                  ),
                                                  decoration: BoxDecoration(
                                                    border: Border(
                                                      top: BorderSide(
                                                          color: Colors.grey),
                                                      left: BorderSide(
                                                          color: Colors.grey),
                                                      right: BorderSide(
                                                          color: Colors.grey),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  print('256');
                                                  print(customerOrdersProvider
                                                      .orders[index]
                                                          ["productOfferingIds"]
                                                          [0]
                                                      .keys);
                                                  print(customerOrdersProvider
                                                          .orders[index]
                                                      ["productOfferingIds"]);
                                                  Map<String, dynamic> data =
                                                      customerOrdersProvider
                                                              .orders[index][
                                                          "productOfferingIds"][0];
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          AddReview(
                                                              data.values
                                                                      .toList()[
                                                                  0] as Map,
                                                              data.keys
                                                                  .toList()[0]),
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  height: hBlock * 5,
                                                  width: wBlock * 95,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(5.0),
                                                        child: Text(
                                                          'Write a Product Review',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.black,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600),
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(5.0),
                                                        child: Icon(Icons
                                                            .arrow_forward_ios),
                                                      ),
                                                    ],
                                                  ),
                                                  decoration: BoxDecoration(
                                                    border: Border(
                                                      top: BorderSide(
                                                          color: Colors.grey),
                                                      left: BorderSide(
                                                          color: Colors.grey),
                                                      right: BorderSide(
                                                          color: Colors.grey),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  print(
                                                      '*************************---');
                                                  print(order.keys);
                                                  String orderId = '';
                                                  for (String i in order.keys) {
                                                    orderId = i;
                                                  }
                                                  print("Line 439");

                                                  print(customerOrdersProvider
                                                          .orders[index]
                                                      ['userOrderId']);
                                                  print(customerOrdersProvider
                                                          .orders[index]
                                                      ['orderId']);
                                                  print(customerOrdersProvider
                                                      .orders[index]['status']);
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          ShowQRScreen(
                                                              userOrderId:
                                                                  customerOrdersProvider
                                                                              .orders[
                                                                          index]
                                                                      [
                                                                      'userOrderId'],
                                                              // userOrderId:
                                                              //     productOfferingIds
                                                              //         .toString(),
                                                              orderId:
                                                                  customerOrdersProvider
                                                                              .orders[
                                                                          index]
                                                                      [
                                                                      'orderId'],
                                                              // orderId: orderId,
                                                              status: customerOrdersProvider
                                                                          .orders[
                                                                      index]
                                                                  ['status']),
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  height: hBlock * 5,
                                                  width: wBlock * 95,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(5.0),
                                                        child: Text(
                                                          'View Order Details',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.black,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600),
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(5.0),
                                                        child: Icon(Icons
                                                            .arrow_forward_ios),
                                                      ),
                                                    ],
                                                  ),
                                                  decoration: BoxDecoration(
                                                    border: Border(
                                                      top: BorderSide(
                                                          color: Colors.grey),
                                                      left: BorderSide(
                                                          color: Colors.grey),
                                                      right: BorderSide(
                                                          color: Colors.grey),
                                                      bottom: BorderSide(
                                                          color: Colors.grey),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                      // return Column(
                                      //   children: [
                                      //     GestureDetector(
                                      //       onTap: () {

                                      //       },
                                      //       child: Padding(
                                      //         padding:
                                      //             const EdgeInsets.all(12.0),
                                      //         child: Container(
                                      //           // height: screenSize.height / 3.6,
                                      //           width: screenSize.width,
                                      //           child: Column(
                                      //             mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      //             crossAxisAlignment: CrossAxisAlignment.start,
                                      //             children: [
                                      //               Container(
                                      //                 child: Column(
                                      //                   mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      //                   crossAxisAlignment: CrossAxisAlignment.start,
                                      //                   children: [
                                      //                     // Text(
                                      //                     //   camelize('Product '),
                                      //                     //   style: theme
                                      //                     //       .textTheme
                                      //                     //       .headline1,
                                      //                     // ),
                                      //                     // Text(
                                      //                     //   camelize('Seller Name'),
                                      //                     //   style: theme
                                      //                     //       .textTheme
                                      //                     //       .headline3,
                                      //                     // ),
                                      //                     RichText(
                                      //                       text: TextSpan(
                                      //                         text: 'Order ID:\n',
                                      //                         style: theme
                                      //                             .textTheme
                                      //                             .headline3
                                      //                             .copyWith(
                                      //                                 color:
                                      //                                     kLightColor),
                                      //                         children: <
                                      //                             TextSpan>[
                                      //                           TextSpan(
                                      //                             // text: '${data[index].userOrderId}',
                                      //                             text: "${data[index].message}",
                                      //                             style: theme.textTheme.headline2,
                                      //                           ),
                                      //                         ],
                                      //                       ),
                                      //                     ),
                                      //                     RichText(
                                      //                       text: TextSpan(
                                      //                         text:
                                      //                             'Status\n',
                                      //                         style: theme
                                      //                             .textTheme
                                      //                             .headline3
                                      //                             .copyWith(
                                      //                                 color:
                                      //                                     kLightColor),
                                      //                         children: <
                                      //                             TextSpan>[
                                      //                           // TextSpan(
                                      //                           //   text: '${ _orderStatus(data[index].orderStatus)}',
                                      //                           //   style: theme.textTheme.headline2.copyWith(color: _getStatusColor(data[index].orderStatus)),
                                      //                           // ),
                                      //                         ],
                                      //                       ),
                                      //                     ),
                                      //                   ],
                                      //                 ),
                                      //               ),
                                      //               // SizedBox(
                                      //               //   height: SizeConfig.blockSizeVertical * 1,
                                      //               // ),
                                      //               // Row(
                                      //               //   mainAxisAlignment:
                                      //               //       MainAxisAlignment
                                      //               //           .spaceBetween,
                                      //               //   children: [
                                      //               //     Text(
                                      //               //       'Quantity',
                                      //               //       style: TextStyle(
                                      //               //         fontSize:
                                      //               //             blockSize * 1.8,
                                      //               //       ),
                                      //               //     ),
                                      //               //     Text(
                                      //               //       '07',
                                      //               //       style: TextStyle(
                                      //               //         fontSize:
                                      //               //             blockSize * 1.8,
                                      //               //       ),
                                      //               //     ),
                                      //               //   ],
                                      //               // ),
                                      //               // Row(
                                      //               //   mainAxisAlignment:
                                      //               //       MainAxisAlignment
                                      //               //           .spaceBetween,
                                      //               //   children: [
                                      //               //     Text(
                                      //               //       'Status',
                                      //               //       style: TextStyle(
                                      //               //         fontSize:
                                      //               //             blockSize * 1.8,
                                      //               //         color:  _getStatusColor(
                                      //               //             data[index]
                                      //               //                 .orderStatus)
                                      //               //       ),
                                      //               //     ),
                                      //               //     Text(
                                      //               //       '${ _orderStatus(
                                      //               //           data[index]
                                      //               //               .orderStatus)}',
                                      //               //       style: TextStyle(
                                      //               //         fontSize:
                                      //               //             blockSize * 1.8,
                                      //               //         color:  _getStatusColor(
                                      //               //             data[index]
                                      //               //                 .orderStatus)
                                      //               //       ),
                                      //               //     ),
                                      //               //   ],
                                      //               // ),
                                      //               // Row(
                                      //               //   mainAxisAlignment:
                                      //               //       MainAxisAlignment
                                      //               //           .spaceBetween,
                                      //               //   children: [
                                      //               //     Text(
                                      //               //       'Amount Paid',
                                      //               //       style: TextStyle(
                                      //               //         fontSize:
                                      //               //             blockSize * 1.8,
                                      //               //       ),
                                      //               //     ),
                                      //               //     Text(
                                      //               //       '200',
                                      //               //       style: TextStyle(
                                      //               //         fontSize:
                                      //               //             blockSize * 1.8,
                                      //               //       ),
                                      //               //     ),
                                      //               //   ],
                                      //               // ),
                                      //               SizedBox(
                                      //                 height: SizeConfig.blockSizeVertical * 3,
                                      //               ),
                                      //               // Row(
                                      //               //   mainAxisAlignment:
                                      //               //       MainAxisAlignment
                                      //               //           .spaceAround,
                                      //               //   children: [
                                      //               //     FlatButton(
                                      //               //       color: Colors.purple,
                                      //               //       padding: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal *12,vertical: SizeConfig.blockSizeVertical * 1.5),
                                      //               //       onPressed: () {

                                      //               //       },
                                      //               //       child: Center(
                                      //               //         child: Text(
                                      //               //           'Add Review',
                                      //               //           style:
                                      //               //               TextStyle(
                                      //               //             fontSize:
                                      //               //                 blockSize *
                                      //               //                     1.8,
                                      //               //             color: Colors
                                      //               //                 .white,
                                      //               //           ),
                                      //               //         ),
                                      //               //       ),
                                      //               //     ),
                                      //               //     OutlineButton(
                                      //               //       padding: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal *12,vertical: SizeConfig.blockSizeVertical * 1.5),
                                      //               //       onPressed: () {
                                      //               //         Navigator.push(
                                      //               //             context,
                                      //               //             MaterialPageRoute(
                                      //               //                 builder: (context) => Return()));
                                      //               //       },
                                      //               //       child: Center(
                                      //               //         child: Text(
                                      //               //           'Return Product',
                                      //               //           style:
                                      //               //               TextStyle(
                                      //               //             fontSize:
                                      //               //                 blockSize *
                                      //               //                     1.8,
                                      //               //             color: Colors
                                      //               //                 .purple,
                                      //               //           ),
                                      //               //         ),
                                      //               //       ),
                                      //               //       disabledBorderColor: Colors.purple,
                                      //               //       highlightedBorderColor: Colors.purple,
                                      //               //     ),
                                      //               //   ],
                                      //               // ),
                                      //             ],
                                      //           ),
                                      //         ),
                                      //       ),
                                      //     ),
                                      //     Divider(),
                                      //   ],
                                      // );
                                    },
                                  )
                                : Center(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 50.0),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.add_shopping_cart,
                                            color: Colors.black12,
                                            size: screenSize.width * 0.25,
                                          ),
                                          Text(
                                            'No Items Yet',
                                            style: theme.textTheme.headline3
                                                .copyWith(color: kLightColor),
                                          ).tr()
                                        ],
                                      ),
                                    ),
                                  ),
                          )
                        : Center(child: loadingWidget()),
                  ),
                  // child: Consumer<CustomerOrdersProvider>(
                  //   builder: (context, orderData, watch) {
                  //     List<Map<String,dynamic>> data = orderData.orders;
                  //
                  //     // if (data != null && data.length > 0) {
                  //     //   data.sort((a, b) {
                  //     //     try {
                  //     //       return DateTime.parse(b.createdOn)
                  //     //           .compareTo(DateTime.parse(a.createdOn));
                  //     //     } catch (e) {
                  //     //       return b.createdAt.compareTo(a.createdAt);
                  //     //     }
                  //     //   });
                  //     // }
                  //     return ;
                  //   },
                  // ),
                ),
              ],
            );
          },
        ));
  }
}

/*
"trackingDetail": {
"provider" : "Provider Name",
"trackingID": "Tracking ID"
}
*/
//

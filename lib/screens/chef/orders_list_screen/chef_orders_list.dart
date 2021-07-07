import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:cricview/services/dashboard.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:cricview/components/small_chip.dart';
import 'package:cricview/screens/chef/orders_list_screen/components/item_details.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:cricview/screens/track_orders.dart';
import 'package:cricview/utilities/size_config.dart';
import 'dart:convert';
import 'package:cricview/services/network_helper.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class ChefOrdersList extends StatefulWidget {
  static String id = 'chef_orders_list';

  @override
  _ChefOrdersListState createState() => _ChefOrdersListState();
}

class _ChefOrdersListState extends State<ChefOrdersList> {
  _launchPhoneCall(String phoneNumber) async {
    String url = 'tel:$phoneNumber';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not call $phoneNumber';
    }
  }

  Future<dynamic> sellerOrders() async {
    String url = kApiBaseUrl +
        '/order/getOrderByUsertype/provider?appId=cricview_ecom'; //https://api.fac1world.com/order/getOrderByUsertype/consumer?appId=cricview_ecom
    SharedPreferences prefs = await SharedPreferences.getInstance();
    NetworkHelper networkHelper = NetworkHelper();
    print('####################Customer Id: ${prefs.getString('userId')}');
    Map putBody = {"providerId": prefs.getString('userId')};

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    print("*********124------${response.body}");
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      print("**********127-----$responseData");
      print(responseData['products']);
      // if (responseData['orders'].length > 0) {
      // print('orderData: ${responseData['orders']}');
      // List<OrderModel> ordersList = [];
      // for (var order in responseData['orders']) {
      //   OrderModel orderModel = OrderModel.fromJson(order);
      //   print(order);
      //   ordersList.add(orderModel);
      // }
      return responseData;
      // } else {
      //   return null;
      // }
    } else {
      return null;
    }
  }

  void _openMap(Map addressData) async {
    final availableMaps = await MapLauncher.installedMaps;

    if (addressData['geoCode'] != null) {
      await availableMaps.first.showMarker(
        coords: Coords(
            addressData['geoCode']['lat'], addressData['geoCode']['long']),
        title: addressData['address'],
      );
    }
  }

  String _getStatus(String status) {
    if (status == 'captured') {
      return 'Order Placed';
    } else if (status == 'cod') {
      return 'COD';
    } else if (status == 'picked') {
      return 'PICKED';
    } else if (status == 'partialPicked') {
      return ' Partially Picked';
    } else {
      return 'FAILED';
    }
  }

  Color _getColor(String status) {
    if (status == 'captured') {
      return Colors.green;
    } else if (status == 'picked') {
      return Colors.grey;
    } else if (status == 'cod') {
      return Colors.orange;
    } else if (status == 'partialPicked') {
      return Colors.green.shade300;
    } else {
      return Colors.red;
    }
  }
  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  void initState() {
    super.initState();
    analytics.setCurrentScreen(screenName: "seller_orders_list_screen");
  }

  @override
  Widget build(BuildContext context) {

    SizeConfig().init(context);
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text('Orders List'.tr()),
        backgroundColor: kChefPrimaryColor,
      ),
      body: FutureBuilder(
        future: sellerOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            print(82);
            List<dynamic> orderData;
            if (snapshot.data == null)
              return Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_shopping_cart,
                      color: Colors.black12,
                      size: screenSize.width * 0.2,
                    ),
                    Text("No orders Yet"),
                  ],
                ),
              );
            if (snapshot.data != null && snapshot.data['orders'] != {}) {
              orderData = snapshot.data['orders'];
              orderData
                  .sort((a, b) => b['createdAt'].compareTo(a['createdAt']));
            }
            print(orderData);
            print(125);
            print(orderData.length);
            return Container(
              padding: EdgeInsets.only(top: 10.0),
              child: ListView.separated(
                separatorBuilder: (context, index) {
                  if (orderData[index]['orderStatus'] != 'created') {
                    return Divider();
                  } else {
                    return SizedBox();
                  }
                },
                itemCount: orderData.length,
                itemBuilder: (context, index) {
                  if (orderData[index]['orderStatus'] != 'created') {
                    return GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                            context, PackageDeliveryTrackingPage.id);
                      },
                      child: ListTile(
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('Date: ',
                                    style: theme.textTheme.bodyText1),
                                Text(
                                  '${orderData[index]['createdAt']}',
                                  style: theme.textTheme.bodyText2,
                                ),
                              ],
                            ),
                            SizedBox(height: 3.0),
                            if (orderData[index]['customerName'] != null)
                              Row(
                                children: [
                                  Text(
                                    'Name: ',
                                    style: theme.textTheme.bodyText1,
                                  ),
                                  Text(
                                    '${orderData[index]['customerName']}',
                                    style: theme.textTheme.bodyText2,
                                  ),
                                ],
                              ),
                            SizedBox(height: 3.0),
                            if (orderData[index]['customerPhone'] != null)
                              Row(
                                children: [
                                  SizedBox(height: 3.0),
                                  Text(
                                    'Phone: ',
                                    style: theme.textTheme.bodyText1,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      _launchPhoneCall(
                                          orderData[index]['customerPhone']);
                                    },
                                    child: Text(
                                      '${orderData[index]['customerPhone']}',
                                      style: theme.textTheme.bodyText2
                                          .copyWith(color: theme.primaryColor),
                                    ),
                                  ),
                                ],
                              ),
                            if (orderData[index]['customerName'] != null)
                              SizedBox(height: 3.0),
                            if (orderData[index]['deliveryAddress'] != null &&
                                orderData[index]['deliveryAddress'] is Map)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Address: ',
                                    style: theme.textTheme.bodyText1,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      _openMap(
                                          orderData[index]['deliveryAddress']);
                                    },
                                    child: Container(
                                      width: screenSize.width * 0.7,
                                      child: Text(
                                        '${orderData[index]['deliveryAddress']['address']}',
                                        style: theme.textTheme.bodyText2
                                            .copyWith(color: Colors.blue),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            if (orderData[index]['deliveryAddress'] != null &&
                                orderData[index]['deliveryAddress'] is Map)
                              SizedBox(height: 3.0),
                            Row(
                              children: [
                                Text('Status: ',
                                    style: theme.textTheme.bodyText1),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4.0),
                                  child: SmallChip(
                                    label: _getStatus(orderData[index]
                                            ['orderStatus']
                                        .toLowerCase()),
                                    color: _getColor(orderData[index]
                                            ['orderStatus']
                                        .toLowerCase()),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 3.0),
                            // Column(
                            //   crossAxisAlignment: CrossAxisAlignment.start,
                            //   children: [
                            //     Text('Items: ', style: theme.textTheme.bodyText1),
                            //     Column(children: [
                            //       for (var dishId in orderData[index]
                            //               ['productOfferingIds']
                            //           .keys)
                            //         ItemDetails(
                            //           orderData: orderData[index],
                            //           dishId: dishId,
                            //         ),
                            //     ]),
                            //   ],
                            // ),
                          ],
                        ),
                      ),
                    );
                  } else {
                    return SizedBox();
                  }
                },
              ),
            );
          } else {
            return Center(child: loadingWidget());
          }
        },
      ),
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cricview/utilities/constants.dart';
import 'dart:convert';
import 'package:cricview/services/network_helper.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CustomerOrdersProvider extends ChangeNotifier {
  CustomerOrdersProvider() {
    fetchOrders();
  }

  List<dynamic> _orders;

  List<dynamic> get orders => _orders;

  fetchOrders() async {
    // print("JAYANT FETCHING");
    // _orders = null;
    // notifyListeners();
    // List<dynamic> orders = await Order().consumerOrders();
    // print("Customer_order_provider $orders");
    // if (orders != null) {
    //   print("Customer_order_provider $orders");
    //   _orders = orders;
    //   notifyListeners();
    // } else {
    //   _orders = [];
    //   notifyListeners();
    // }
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

      print(83);
      print(responseData["orders"].length);
      _orders = responseData["orders"];
      _orders.sort((b, a) =>
          a['createdOn'].toString().compareTo(b['createdOn'].toString()));
      notifyListeners();
      // } else {
      //   return null;
      // }
    } else {
      return null;
    }
  }
}

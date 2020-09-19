import 'dart:convert';

import 'package:foodapp_master/services/network_helper.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Order {
  Future<Map> getOrder(String userOrderId) async {
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/order/userOrderId/$userOrderId';

    NetworkHelper networkHelper = NetworkHelper();

    http.Response response = await networkHelper.getData(url);

    if (response != null) {
      var responseData = jsonDecode(response.body);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      return responseData['orders'][0]['products'][prefs.getString('userId')];
    } else {
      return null;
    }
  }

  Future<bool> updateOrder(String orderId) async {
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/order/updateOrder/$orderId';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId');
    Map putBody = {
      "orderId": orderId,
      "orderStatus": "picked",
      "userId": userId,
    };

    NetworkHelper networkHelper = NetworkHelper();

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }
}

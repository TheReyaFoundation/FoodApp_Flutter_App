import 'dart:convert';

import 'package:foodapp_master/models/ConsumerOrdersModel.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Order {
  Future<Map> getOrderDetailForConsumer(String orderId) async {
    String url = kApiBaseUrl + '/order/$orderId';

    NetworkHelper networkHelper = NetworkHelper();

    http.Response response = await networkHelper.getData(url);

    if (response != null) {
      var responseData = jsonDecode(response.body);
      return responseData['orders'][0];
    } else {
      return null;
    }
  }

  Future<Map> getOrderDetailForChef(String userOrderId) async {
    print('userOrderId: $userOrderId');
    String url = kApiBaseUrl + '/order/userOrderId/$userOrderId';
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String chefId = prefs.getString('userId');

    NetworkHelper networkHelper = NetworkHelper();

    Map postBody = {'providerId': chefId};

    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    print('Orders for Chef: $response');

    if (response != null) {
      var responseData = jsonDecode(response.body);
      return responseData['orders'][0];
    } else {
      return null;
    }
  }

  // Future<bool> updateOrder(String orderId) async {
  //   String url = kApiBaseUrl + '/order/updateOrder/$orderId';
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String userId = prefs.getString('userId');
  //   Map putBody = {
  //     "orderId": orderId,
  //     "orderStatus": "picked",
  //     "userId": userId,
  //   };
  //
  //   NetworkHelper networkHelper = NetworkHelper();
  //
  //   http.Response response =
  //       await networkHelper.putData(url: url, putBody: putBody);
  //   if (response.statusCode == 200) {
  //     return true;
  //   } else {
  //     return false;
  //   }
  // }
  Future<bool> updateOrder(String userOrderId) async {
    String url = kApiBaseUrl + '/order/updateOrder/$userOrderId';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId');
    Map putBody = {
      "userOrderId": userOrderId,
      "orderStatus": "picked",
      "providerId": userId,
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

  Future<ConsumerOrders> consumerOrders() async {
    String url = kApiBaseUrl + '/order/getOrderByUsertype/consumer';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    NetworkHelper networkHelper = NetworkHelper();
    Map putBody = {"userId": prefs.getString('customerId')};

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      if (responseData['orders'].length > 0) {
        return ConsumerOrders.fromJson(responseData);
      } else {
        return null;
      }
    } else {
      return null;
    }
  }
}

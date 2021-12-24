import 'dart:convert';

import 'package:foodapp_master/models/ConsumerOrdersModel.dart';
import 'package:foodapp_master/models/order_model.dart';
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
    print("-----------------URL GETORDERDETAILFORCHEF-----------$url");

    String chefId = prefs.getString('userId');

    NetworkHelper networkHelper = NetworkHelper();

    Map postBody = {'providerId': chefId};
    print("-------------------POSTBODY---------------------------$postBody");

    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    print('Orders for Chef: ${response.body}');
    if (response != null) {
      var responseData = jsonDecode(response.body);
      print("RESPONSE DATA ----${responseData['orders']}");
      if (responseData['orders'].length > 0) {
        return responseData['orders'][0];
      } else {
        return null;
      }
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
  // Future<bool> updateOrder(String userOrderId) async {
  //   String url = kApiBaseUrl + '/order/updateOrder/$userOrderId';
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String userId = prefs.getString('userId');
  //   Map putBody = {
  //     "userOrderId": userOrderId,
  //     "orderStatus": "picked",
  //     "providerId": userId,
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

  Future<bool> updateOrder(
      String userOrderId, Map products, String orderStatus) async {
    String url = kApiBaseUrl + '/order/updateOrder/$userOrderId';
    print("--------------confirm pickup api $url");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId');
    Map putBody = {
      "userOrderId": userOrderId,
      "orderStatus": orderStatus,
      "providerId": userId,
      "products": products,
    };
    print("------------------------------response of update order api ------${putBody}");

    NetworkHelper networkHelper = NetworkHelper();

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    print("------------------------------response of update order api ------${response.statusCode}");
    print("------------------------------response of update order api ------${response.reasonPhrase}");
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  //for dev
  /*Future<List<OrderModel>> consumerOrders() async {
    String url = kApiBaseUrl + '/order/getOrderByUsertype/consumer';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    NetworkHelper networkHelper = NetworkHelper();
    Map putBody = {"userId": prefs.getString('customerId')};
    print(putBody);

    http.Response response =
    await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      if (responseData['orders'].length > 0) {
        print('orderData: ${responseData['orders']}');
        List<OrderModel> ordersList = [];
        for (var order in responseData['orders']) {
          OrderModel orderModel = OrderModel.fromJson(order);
          print(order);
          ordersList.add(orderModel);
        }
        return ordersList;
      } else {
        return null;
      }
    } else {
      return null;
    }
  }*/

  //for prod
  Future<List<OrderModel>> consumerOrders() async {
    String url = kApiBaseUrl + '/order/getOrderByUsertype/consumer';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    NetworkHelper networkHelper = NetworkHelper();
    Map putBody = {"userId": prefs.getString('customerId')};
    print(putBody);

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    print("consumerorder.statuscode--------${response.statusCode}");
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      print("order list length-----------------${responseData['orders']['Items'].length}");
      if (responseData['orders']['Items'].length > 0) {
        print('orderData: ${responseData['orders']['Items']}');
        List<OrderModel> ordersList = [];
        for (var order in responseData['orders']['Items']) {
          OrderModel orderModel = OrderModel.fromJson(order);
          print(order);
          ordersList.add(orderModel);
        }
        return ordersList;
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  // Future<CustomerOrders> consumerOrders() async {
  //   String url = kApiBaseUrl + '/order/getOrderByUsertype/consumer';
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   NetworkHelper networkHelper = NetworkHelper();
  //   Map putBody = {"userId": prefs.getString('customerId')};
  //
  //   http.Response response =
  //       await networkHelper.putData(url: url, putBody: putBody);
  //   if (response.statusCode == 200) {
  //     var responseData = jsonDecode(response.body);
  //     var data = CustomerOrders.fromJson(responseData);
  //     if (data.orders.length > 0) {
  //       print('orders found');
  //       var data = CustomerOrders.fromJson(responseData);
  //       print(data);
  //       return data;
  //     } else {
  //       return null;
  //     }
  //   } else {
  //     return null;
  //   }
  // }
}

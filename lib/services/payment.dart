import 'dart:convert';

import 'package:cricview/models/dish_model.dart';
import 'package:cricview/services/network_helper.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
// import 'package:provider/provider.dart';

class Payment {
  Future<Map> generateOrderId(double gst, String currency, Map customerData,
      Map deliveryAddressData,String totalAmount) async {
    String url = kApiBaseUrl + '/order?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map cart = jsonDecode(prefs.getString('cart'));

    Map orderBody = {};
    cart.forEach((key, value) {
      DishModel dish = DishModel.fromJson(value['dish']);
      //if provider if not exists then add provider id with order data, else add only data to the provider id
      if (!orderBody.containsKey(dish.userId)) {
        orderBody[dish.userId] = {
          dish.productOfferingId: {
            'dishName': dish.productName,
            'price': value['count'] * double.parse(dish.price),
            'count': value['count'],
            'isHomeDelivery': 'true', //value['isHomeDelivery']
            'deliveryCharge': dish.deliveryCharge,
          }
        };
      } else {
        orderBody[dish.userId][dish.productOfferingId] = {
          'dishName': dish.productName,
          'price': value['count'] * double.parse(dish.price),
          'count': value['count'],
          'isHomeDelivery': 'true', //value['isHomeDelivery']
          'deliveryCharge': dish.deliveryCharge,
        };
      }
    });
    DateTime today = DateTime.now();
    Map baseBody = {
      "amount":double.parse(totalAmount)*100,
          // _calculateTotalPriceWithTax(prefs.getDouble('localCartValue'), gst) * 100,
      // "amount": prefs.getDouble('localCartValue') * 100,
      "currency": currency,
      "userId": prefs.getString('customerId'),
      "customerName": customerData['fullName'],
      "customerPhone": customerData['phoneNumber'],
      "deliveryAddress": deliveryAddressData,
      "products": orderBody,
      "createdOn": today.toString(),
    };
    print(baseBody);

    http.Response response =
        await networkHelper.postData(url: url, postBody: baseBody);
    if (response != null) {
      var responseData = jsonDecode(response.body);
      return responseData;
    } else {
      return null;
    }
  }

  Future<Map> generateCODOrder(double gst, String currency, Map customerData,
      Map deliveryAddressData,String totalAmount) async {
    String url = kApiBaseUrl + '/order?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map cart = jsonDecode(prefs.getString('cart'));

    Map orderBody = {};
    cart.forEach((key, value) {
      DishModel dish = DishModel.fromJson(value['dish']);
      //if provider if not exists then add provider id with order data, else add only data to the provider id
      if (!orderBody.containsKey(dish.userId)) {
        orderBody[dish.userId] = {
          dish.productOfferingId: {
            'dishName': dish.productName,
            'price': value['count'] * double.parse(dish.price),
            'count': value['count'],
            'isHomeDelivery': 'true', //value['isHomeDelivery']
            'deliveryCharge': dish.deliveryCharge,
          }
        };
      } else {
        orderBody[dish.userId][dish.productOfferingId] = {
          'dishName': dish.productName,
          'price': value['count'] * double.parse(dish.price),
          'count': value['count'],
          'isHomeDelivery': 'true', //value['isHomeDelivery']
          'deliveryCharge': dish.deliveryCharge,
        };
      }
    });
    DateTime today = DateTime.now();
    Map baseBody = {
      "amount":double.parse(totalAmount)*100,
          // _calculateTotalPriceWithTax(prefs.getDouble('localCartValue'), gst) * 100,
      // "amount": prefs.getDouble('localCartValue') * 100,
      "currency": currency,
      "userId": prefs.getString('customerId'),
      "customerName": customerData['fullName'],
      "customerPhone": customerData['phoneNumber'],
      "deliveryAddress": deliveryAddressData,
      "products": orderBody,
      "createdOn": today.toString(),
      "paymentMode": "COD"
    };
    print("113****$baseBody----");

    http.Response response =
        await networkHelper.postData(url: url, postBody: baseBody);
    if (response != null) {
      var responseData = jsonDecode(response.body);
      return responseData;
    } else {
      return null;
    }
  }

  double _calculateTotalPriceWithTax(double amount, double gst) {
    double total = (((amount * gst) / 100) + amount);
    return total;
  }

  Future<Map> confirmPayment(
      {String paymentId, String orderId, String signature}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map cart = jsonDecode(prefs.getString('cart'));

    Map orderBody = {};
    cart.forEach((key, value) {
      DishModel dish = DishModel.fromJson(value['dish']);
      //if provider if not exists then add provider id with order data, else add only data to the provider id
      if (!orderBody.containsKey(dish.userId)) {
        orderBody[dish.userId] = {
          dish.productOfferingId: {
            'price': value['count'] * double.parse(dish.price),
            'count': value['count']
          }
        };
      } else {
        orderBody[dish.userId][dish.productOfferingId] = {
          'price': value['count'] * double.parse(dish.price),
          'count': value['count']
        };
      }
    });
    String url = kApiBaseUrl + '/capturePayment?appId=cricview_ecom';
    Map postBody = {
      'userId': prefs.getString('customerId'),
      'razorpay_payment_id': paymentId,
      'razorpay_order_id': orderId,
      'razorpay_signature': signature,
      "products": orderBody,
    };
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    if (response != null) {
      var responseData = jsonDecode(response.body);
      return responseData;
    } else {
      return null;
    }
  }
}

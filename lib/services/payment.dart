import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dish_model.dart';
import '../utilities/constants.dart';
import 'network_helper.dart';

class Payment {
  Future<Map?> generateOrderId(double gst, String currency, Map customerData,
      Map? deliveryAddressData) async {
    String url = '$kApiBaseUrl/order/';
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map cart = jsonDecode(prefs.getString('cart') ?? '{}');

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
            'isHomeDelivery': value['isHomeDelivery'],
            'deliveryCharge': dish.deliveryCharge,
          }
        };
      } else {
        orderBody[dish.userId][dish.productOfferingId] = {
          'dishName': dish.productName,
          'price': value['count'] * double.parse(dish.price),
          'count': value['count'],
          'isHomeDelivery': value['isHomeDelivery'],
          'deliveryCharge': dish.deliveryCharge,
        };
      }
    });
    DateTime today = DateTime.now();
    Map baseBody = {
      "amount": _calculateTotalPriceWithTax(
              prefs.getDouble('localCartValue') ?? 0.0, gst) *
          100,
      // "amount": prefs.getDouble('localCartValue') * 100,
      "currency": currency,
      "userId": prefs.getString('customerId'),
      "customerName": customerData['fullName'],
      "customerPhone": customerData['phoneNumber'],
      "deliveryAddress": deliveryAddressData,
      "products": orderBody,
      "createdOn": today.toString(),
    };
    // // // print(baseBody);

    http.Response response =
        await networkHelper.postData(url: url, postBody: baseBody);
    if (response != null) {
      var responseData = jsonDecode(response.body);

      return responseData;
    } else {
      return null;
    }
  }

  Future<Map?> generateCODOrder(double gst, String currency, Map customerData,
      Map? deliveryAddressData) async {
    String url = '$kApiBaseUrl/order/';
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map cart = jsonDecode(prefs.getString('cart') ?? '{}');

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
            'isHomeDelivery': value['isHomeDelivery'],
            'deliveryCharge': dish.deliveryCharge,
          }
        };
      } else {
        orderBody[dish.userId][dish.productOfferingId] = {
          'dishName': dish.productName,
          'price': value['count'] * double.parse(dish.price),
          'count': value['count'],
          'isHomeDelivery': value['isHomeDelivery'],
          'deliveryCharge': dish.deliveryCharge,
        };
      }
    });
    DateTime today = DateTime.now();
    Map baseBody = {
      "amount": _calculateTotalPriceWithTax(
              prefs.getDouble('localCartValue') ?? 0.0, gst) *
          100,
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
    // // // print(url);
    // // // print(baseBody);
    http.Response response =
        await networkHelper.postData(url: url, postBody: baseBody);
    if (response != null) {
      var responseData = jsonDecode(response.body);
      // // // print(responseData);

      return responseData;
    } else {
      return null;
    }
  }

  double _calculateTotalPriceWithTax(double amount, double gst) {
    double total = (((amount * gst) / 100) + amount);
    return total;
  }

  Future<Map?> confirmPayment(
      {required String paymentId,
      required String orderId,
      required String signature}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map cart = jsonDecode(prefs.getString('cart') ?? '{}');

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
    String url = '$kApiBaseUrl/capturePayment/';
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

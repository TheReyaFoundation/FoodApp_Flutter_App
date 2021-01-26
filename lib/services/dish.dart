import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Dish {
  Future<DishModel> addDish({postBody}) async {
    String url = kApiBaseUrl + '/addOffering?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.postData(url: url, postBody: postBody);
    if (response.statusCode == 200) {
      if (response != null) {
        var dishData = jsonDecode(response.body)['productOffering'];
        DishModel addedDish = DishModel(
          phoneNumber: dishData["phoneNumber"] ?? '',
          servingArea: dishData["servingArea"] ?? '',
          pickupLocation: PickupLocation.fromJson(dishData["pickupLocation"]) ?? '',
          productStatus: dishData["productStatus"] ?? '',
          supplyLocation: dishData["supplyLocation"] ?? '',
          unitType: dishData["unitType"] ?? '',
          dishPriceType: dishData["dishPriceType"] ?? '',
          dishSupplyCloseDateTime: dishData["dishSupplyCloseDateTime"] ?? '',
          userId: dishData["userId"] ?? '',
          dishWeight: dishData["dishWeight"] ?? '',
          images: List<String>.from(dishData["images"].map((x) => x)) ?? [],
          foodType: dishData["foodType"] ?? '',
          description: dishData["description"] ?? '',
          price: dishData["price"] ?? '',
          sellingPrice: dishData["sellingPrice"] ?? "",
          isCodAvailable: dishData["isCodAvailable"] ?? "",
            ageGroup: dishData["ageGroup"]??"",
            itemColor: dishData["itemColor"]??"",
            sellerName: dishData["sellerName"]??"",
          priceWithCommission: dishData['priceWithCommission'] ?? '',
          dishSupplyStartDateTime: dishData["dishSupplyStartDateTime"] ?? '',
          productOfferingId: dishData["productOfferingId"] ?? '',
          servingCount: dishData["servingCount"] ?? 0,
          productName: dishData["productName"] ?? '',
          createdAt: DateTime.parse(dishData["createdAt"]) ?? '',
          publishStatus: dishData["publishStatus"] ?? '',
          orderCloseDateTime: dishData["orderCloseDateTime"] ?? '',
          currency: dishData["currency"] ?? '',
          isHomeDelivery: dishData["isHomeDelivery"] ?? 'false',
          deliveryCharge: dishData['deliveryCharge'] ?? '',
          deliveryDistance: dishData['deliveryDistance'] ?? '',
          appId: "crickview_ecom"
        );
        // await scheduleAlarm(addedDish);
        return addedDish;
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  Future<DishModel> getDish(dishId) async {
    String dishUrl = kApiBaseUrl + '/getOffering/$dishId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(dishUrl);
    if (response.statusCode == 200) {
      if (response != null) {
        try {
          var responseData =
              DishModel.fromJson(jsonDecode(response.body)['offering']);
          return responseData;
        } catch (e) {
          print(e);
        }
      } else {
        return null;
      }
    }
    return null;
  }

  // bool _isClosed(String orderCloseTime) {
  //   DateTime timeNow = DateTime.now();
  //   var format = DateFormat("h:mma, dd MMMM yyyy");
  //   DateTime endTime = format.parse(orderCloseTime);
  //   if (timeNow.isBefore(endTime)) {
  //     return false;
  //   } else {
  //     return true;
  //   }
  // }

  bool _isSold(int servingCount, int totalQtySold) {
    int totalQty = servingCount;
    int orderSold = totalQtySold;
    if ((totalQty - orderSold) <= 0) {
      return true;
    } else {
      return false;
    }
  }

  Future<List<DishModel>> dishList({@required String userId}) async {
    String url = kApiBaseUrl + '/getUserOfferings/$userId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      List<DishModel> listDish = [];
      for (Map dish in responseData) {
        DishModel listItem = DishModel.fromJson(dish);
        listDish.add(listItem);
        // if (dish['productStatus'] != 'disabled') {
        //   if (!_isSold(dish['servingCount'], dish['totalQuantitySold'])) {
        //     if (!_isClosed(dish['orderCloseDateTime'])) {
        //
        //     }
        //   }
        // }
      }
      print('listDish: $listDish');
      return listDish;
    } else {
      return null;
    }
  }

  Future<List<DishModel>> dishListForChefOrders(
      {@required String userId}) async {
    String url = kApiBaseUrl + '/getUserOfferings/$userId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);
    DateTime timeNow = DateTime.now();
    var format = DateFormat("h:mma, dd MMMM yyyy");

    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      List<DishModel> listDish = [];
      for (Map dish in responseData) {
        if (dish['productStatus'] != 'disabled') {
          DishModel listItem = DishModel.fromJson(dish);
          //todo can change date thing from here.
          // DateTime supplyEndDateTime =
          //     format.parse(listItem.dishSupplyCloseDateTime);
          // DateTime yesterday = timeNow.subtract(
          //   Duration(days: 1),
          // );
          // if (supplyEndDateTime.isAfter(yesterday)) {
            listDish.add(listItem);
          // }
        }
      }
      print('listDish: $listDish');
      return listDish;
    } else {
      return null;
    }
  }

  Future<List<DishModel>> nearByDishList({
    @required Map userLocation,
    @required int radius,
    @required String customerId,
  }) async {
    String url = kApiBaseUrl + '/checkIfWithInRange?appId=cricview_ecom';
    Map postBody = {
      "userLatLng": userLocation,
      "km": radius,
      "userId": customerId,
      "appId" : "cricview_ecom"
    };
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.postData(url: url, postBody: postBody);
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      List<DishModel> listDish = [];
      for (Map dish in responseData) {
        DishModel listItem = DishModel(
          phoneNumber: dish["phoneNumber"],
          servingArea: dish["servingArea"],
          pickupLocation: PickupLocation.fromJson(dish["pickupLocation"]),
          productStatus: dish["productStatus"],
          supplyLocation: dish["supplyLocation"],
          unitType: dish["unitType"],
          dishPriceType: dish["dishPriceType"],
          dishSupplyCloseDateTime: dish["dishSupplyCloseDateTime"],
          userId: dish["userId"],
          dishWeight: dish["dishWeight"],
          sellingPrice: dish["sellingPrice"] ?? "",
          isCodAvailable: dish["isCodAvailable"] ?? "",
          ageGroup: dish["ageGroup"]??"",
          itemColor: dish["itemColor"]??"",
          sellerName: dish["sellerName"]??"",
          images: List<String>.from(dish["images"].map((x) => x)),
          foodType: dish["foodType"],
          description: dish["description"],
          price: dish["price"],
          priceWithCommission: dish['priceWithCommission'] ?? '',
          dishSupplyStartDateTime: dish["dishSupplyStartDateTime"],
          productOfferingId: dish["productOfferingId"],
          servingCount: dish["servingCount"],
          productName: dish["productName"],
          createdAt: DateTime.parse(dish["createdAt"]),
          orderCloseDateTime: dish["orderCloseDateTime"],
          totalQuantitySold: dish["totalQuantitySold"],
          currency: dish["currency"],
          pickUpLocationId: dish["pickUpLocationId"],
          publishStatus: dish["publishStatus"],
          isHomeDelivery: dish["isHomeDelivery"] ?? 'false',
          deliveryCharge: dish['deliveryCharge'] ?? '',
          deliveryDistance: dish['deliveryDistance'] ?? '',
        );
        // listDish.add(listItem);
        if (!listDish.contains(listItem)) {
          listDish.add(listItem);
        }
        // if (!_isSold(dish['servingCount'], dish['totalQuantitySold'])) {
        //   if (!_isClosed(dish['orderCloseDateTime'])) {
        //     if (dish['productStatus'] != 'disabled' &&
        //         dish['publishStatus'] != 'Un-Published') {
        //
        //     }
        //   }
        // }
      }
      return listDish;
    } else {
      return null;
    }
  }

  Future<bool> delete(DishModel dish) async {
    Map postBody = {
      "productOfferingId": dish.productOfferingId,
      "userId": dish.userId,
      "productName": dish.productName,
      "price": dish.price,
      "phoneNumber": dish.phoneNumber,
      "productStatus": "disabled",
    };

    String url = kApiBaseUrl + '/updateOffering/${dish.productOfferingId}?appId=cricview_ecom';

    NetworkHelper networkHelper = NetworkHelper();

    try {
      http.Response response =
          await networkHelper.postData(url: url, postBody: postBody);
      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<DishModel> update({postBody, dishId}) async {
    String url = kApiBaseUrl + '/updateOffering/$dishId?appId=cricview_ecom';

    NetworkHelper networkHelper = NetworkHelper();

    try {
      http.Response response =
          await networkHelper.postData(url: url, postBody: postBody);
      if (response.statusCode == 200) {
        if (response != null) {
          var dishData = jsonDecode(response.body)['productOffering'];
          DishModel updatedDish = DishModel(
            phoneNumber: dishData["phoneNumber"],
            servingArea: dishData["servingArea"],
            pickupLocation: PickupLocation.fromJson(dishData["pickupLocation"]),
            productStatus: dishData["productStatus"],
            supplyLocation: dishData["supplyLocation"],
            unitType: dishData["unitType"],
            dishPriceType: dishData["dishPriceType"],
            dishSupplyCloseDateTime: dishData["dishSupplyCloseDateTime"],
            userId: dishData["userId"],
            dishWeight: dishData["dishWeight"],
            images: List<String>.from(dishData["images"].map((x) => x)),
            foodType: dishData["foodType"],
            description: dishData["description"],
            price: dishData["price"],
            sellingPrice: dishData["sellingPrice"] ?? "",
            isCodAvailable: dishData["isCodAvailable"] ?? "",
            ageGroup: dishData["ageGroup"]??"",
            itemColor: dishData["itemColor"]??"",
            sellerName: dishData["sellerName"]??"",
            priceWithCommission: dishData['priceWithCommission'] ?? '',
            dishSupplyStartDateTime: dishData["dishSupplyStartDateTime"],
            productOfferingId: dishData["productOfferingId"],
            servingCount: dishData["servingCount"],
            productName: dishData["productName"],
            createdAt: DateTime.parse(dishData["createdAt"]),
            publishStatus: dishData["publishStatus"],
            orderCloseDateTime: dishData["orderCloseDateTime"],
            totalQuantitySold: dishData["totalQuantitySold"],
            currency: dishData["currency"],
            isHomeDelivery: dishData["isHomeDelivery"] ?? 'false',
            deliveryCharge: dishData['deliveryCharge'] ?? '',
            deliveryDistance: dishData['deliveryDistance'] ?? '',
          );

          return updatedDish;
        } else {
          return null;
        }
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future dishTemplates() async {
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId');
    String url = kApiBaseUrl + '/offering/getProviderOfferingTemplates/$userId?appId=cricview_ecom';

    http.Response response = await networkHelper.getData(url);
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      if (responseData['offeringTemplates'].length > 0) {
        return responseData;
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  Future togglePublish({DishModel dish}) async {
    String url = kApiBaseUrl + '/updateOffering/${dish.productOfferingId}?appId=cricview_ecom';

    NetworkHelper networkHelper = NetworkHelper();

    Map postBody = {
      'productOfferingId': dish.productOfferingId,
      'userId': dish.userId,
      'productName': dish.productName,
      'price': dish.price,
      'phoneNumber': dish.phoneNumber,
      'publishStatus':
          dish.publishStatus == 'Published' ? 'Un-Published' : 'Published',
    };

    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    if (response != null) {
      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }
}

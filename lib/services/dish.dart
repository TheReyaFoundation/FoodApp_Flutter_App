import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dish_model.dart';
import '../utilities/constants.dart';
import 'dish_supply_alarm.dart';
import 'network_helper.dart';

class Dish {
  Future<DishModel?> addDish({postBody}) async {
    String url = '$kApiBaseUrl/addOffering';
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    if (response.statusCode == 200) {
      if (response != null) {
        var dishData = jsonDecode(response.body)['productOffering'];
        DishModel addedDish = DishModel(
          phoneNumber: dishData["phoneNumber"] ?? '',
          servingArea: dishData["servingArea"] ?? '',
          pickupLocation:
              PickupLocation.fromJson(dishData["pickupLocation"] ?? ''),
          productStatus: dishData["productStatus"] ?? '',
          supplyLocation: dishData["supplyLocation"] ?? '',
          unitType: dishData["unitType"] ?? '',
          dishPriceType: dishData["dishPriceType"] ?? '',
          dishSupplyCloseDateTime: dishData["dishSupplyCloseDateTime"] ?? '',
          userId: dishData["userId"] ?? '',
          dishWeight: dishData["dishWeight"] ?? '',
          images: List<String>.from(dishData["images"].map((x) => x)),
          foodType: dishData["foodType"] ?? '',
          description: dishData["description"] ?? '',
          price: dishData["price"] ?? '',
          priceWithCommission: dishData['priceWithCommission'] ?? '',
          dishSupplyStartDateTime: dishData["dishSupplyStartDateTime"] ?? '',
          productOfferingId: dishData["productOfferingId"] ?? '',
          servingCount: dishData["servingCount"] ?? '',
          productName: dishData["productName"] ?? '',
          createdAt: DateTime.parse(dishData["createdAt"]),
          publishStatus: dishData["publishStatus"] ?? '',
          orderCloseDateTime: dishData["orderCloseDateTime"] ?? '',
          currency: dishData["currency"] ?? '',
          isHomeDelivery: dishData["isHomeDelivery"] ?? 'false',
          deliveryCharge: dishData['deliveryCharge'] ?? '',
          deliveryDistance: dishData['deliveryDistance'] ?? '',
        );
        await scheduleAlarm(addedDish);
        return addedDish;
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  Future<DishModel?> getDish(dishId) async {
    String dishUrl = '$kApiBaseUrl/getOffering/$dishId';
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(dishUrl);
    if (response.statusCode == 200) {
      if (response != null) {
        try {
          var responseData =
              DishModel.fromJson(jsonDecode(response.body)['offering']);
          return responseData;
        } catch (e) {
          // // print(e);
        }
      } else {
        return null;
      }
    }
    return null;
  }

  bool _isClosed(String orderCloseTime) {
    DateTime timeNow = DateTime.now();
    var format = DateFormat("h:mma, dd MMMM yyyy");
    DateTime endTime = format.parse(orderCloseTime);
    if (timeNow.isBefore(endTime)) {
      return false;
    } else {
      return true;
    }
  }

  bool _isSold(int servingCount, int totalQtySold) {
    int totalQty = servingCount;
    int orderSold = totalQtySold;
    if ((totalQty - orderSold) <= 0) {
      return true;
    } else {
      return false;
    }
  }

  Future<List<DishModel>?> dishList({required String userId}) async {
    String url = '$kApiBaseUrl/getUserOfferings/$userId';
    // // print("user offerings===========url $url");
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      List<DishModel> listDish = [];
      for (Map<String, dynamic> dish in responseData) {
        if (dish['productStatus'] != 'disabled') {
          if (!_isSold(int.parse(dish['servingCount'].toString()),
              dish['totalQuantitySold'])) {
            if (!_isClosed(dish['orderCloseDateTime'])) {
              DishModel listItem = DishModel.fromJson(dish);
              listDish.add(listItem);
            }
          }
        }
      }
      // // print('listDish: $listDish');
      return listDish;
    } else {
      return null;
    }
  }

  Future<List<DishModel>?> dishListForChefOrders(
      {required String userId}) async {
    String url = '$kApiBaseUrl/getUserOfferings/$userId';
    print(url);
    print("oooooooooooooooooooooooo");
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);
    DateTime timeNow = DateTime.now();
    var format = DateFormat("h:mma, dd MMMM yyyy");

    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      List<DishModel> listDish = [];
      for (Map<String, dynamic> dish in responseData) {
        if (dish['productStatus'] != 'disabled') {
          DishModel listItem = DishModel.fromJson(dish);
          // print(listItem.dishSupplyCloseDateTime);
          // print("IIIIIIIIIIIIIIIIIIIIIIIIII");
          DateTime supplyEndDateTime =
              format.parse(listItem.dishSupplyCloseDateTime.trim());

          DateTime yesterday = timeNow.subtract(
            const Duration(days: 1),
          );
          if (supplyEndDateTime.isAfter(yesterday)) {
            listDish.add(listItem);
          }
        }
      }
      // // print('listDish: $listDish');
      return listDish;
    } else {
      return null;
    }
  }

  Future<List<DishModel>?> nearByDishList({
    required Map userLocation,
    required int radius,
    required String customerId,
  }) async {
    String url = '$kApiBaseUrl/checkIfWithInRange';

    Map postBody = {
      "userLatLng": userLocation,
      "km": radius,
      "userId": customerId
    };
    print("777777777");
    print(url);
    print(postBody);
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      List<DishModel> listDish = [];
      for (Map dish in responseData) {
        if (!_isSold(int.parse(dish['servingCount'].toString()),
            dish['totalQuantitySold'])) {
          if (!_isClosed(dish['orderCloseDateTime'])) {
            if (dish['productStatus'] != 'disabled' &&
                dish['publishStatus'] != 'Un-Published') {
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
            }
          }
        }
      }
      return listDish;
    } else {
      return null;
    }
  }

  Future<bool?> delete(DishModel dish) async {
    Map postBody = {
      "productOfferingId": dish.productOfferingId,
      "userId": dish.userId,
      "productName": dish.productName,
      "price": dish.price,
      "phoneNumber": dish.phoneNumber,
      "productStatus": "disabled",
    };

    String url = '$kApiBaseUrl/updateOffering/${dish.productOfferingId}';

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
      // // print(e);
      return null;
    }
  }

  Future<DishModel?> update({postBody, dishId}) async {
    String url = '$kApiBaseUrl/updateOffering/$dishId';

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
      // // print(e);
      return null;
    }
  }

  Future dishTemplates() async {
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('userId');
    String url = '$kApiBaseUrl/offering/getProviderOfferingTemplates/$userId';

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

  Future togglePublish({required DishModel dish}) async {
    String url = '$kApiBaseUrl/updateOffering/${dish.productOfferingId}';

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

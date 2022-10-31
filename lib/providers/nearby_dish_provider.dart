import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart';
// import 'package:logger/logger.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dish_model.dart';
import '../services/locationHelper.dart';
import '../services/network_helper.dart';

class NearbyDishProvider extends ChangeNotifier {
  late Map userLatLong;
  late String userAddress;
  late int radius;
  late List<DishModel> nearbyDishes;

  Future<List<DishModel>?> loadNearbyDishes() async {
    // // // print('fecthing nearby dishes');
    //get customer id
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? customerId = prefs.getString('customerId');
    //get user consumer latLong if no latlong provided
    userLatLong = (await _getUserCurrentLatLong())!;
    // // // print(userLatLong);
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/checkIfWithInRange';
    Map postBody = {
      "userLatLng": userLatLong,
      "km": "2",
      "userId": customerId,
    };
    // Logger().e("url $url");
    // Logger().e("postBody $postBody");

    NetworkHelper networkHelper = NetworkHelper();
    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      List<DishModel> listDish = [];
      for (Map dish in responseData) {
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
            dishSupplyStartDateTime: dish["dishSupplyStartDateTime"],
            productOfferingId: dish["productOfferingId"],
            servingCount: dish["servingCount"],
            productName: dish["productName"],
            createdAt: DateTime.parse(dish["createdAt"]),
          );
          listDish.add(listItem);
        }
      }
      nearbyDishes = listDish;
      notifyListeners();
      return listDish;
    } else {
      return null;
    }
  }

  void setUserLocation({required Map userGeocode, required String address}) {
    userLatLong = userGeocode;
    userAddress = address;
    loadNearbyDishes();
    notifyListeners();
  }

  Future<Map?> _getUserCurrentLatLong() async {
    LocationHelper locationHelper = LocationHelper();
    LocationData? latLong = await locationHelper.getUserLatLong();

    if (latLong != null) {
      Map locationData = {
        'Lat': latLong.latitude,
        'Long': latLong.longitude,
      };
      return locationData;
    } else {
      return null;
    }
  }
}

import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dish_model.dart';
import '../services/dish.dart';
import '../services/locationHelper.dart';

class GlobalDishProvider extends ChangeNotifier {
  GlobalDishProvider() {
    fetchDishes();
  }

  int _radius = 6;
  List<DishModel> _dishList = [];
  List<DishModel>? _filteredDish;
  String _address = '';
  late LocationData _userLatLong;

  bool _isLargeRadius = false;

  get dishList => _dishList;

  get filteredDish => _filteredDish;

  get address => _address;

  get userLatLong => _userLatLong;

  get radius => _radius;

  get isLargeRadius => _isLargeRadius;

  void setRadius(value) async {
    _radius = value;
    notifyListeners();
  }

  void resetAddress(String value) {
    _address = value;
    notifyListeners();
  }

  void fetchDishesByRadius() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? searchedLocation = prefs.getString('searchedLocation');
    if (searchedLocation != null) {
      Map selectedLocation = jsonDecode(searchedLocation);
      if (_address == selectedLocation['Address']) {
        fetchDishes(
          lat: double.parse(selectedLocation['Lat']),
          long: double.parse(selectedLocation['Long']),
        );
      } else {
        fetchDishes();
      }
    } else {
      fetchDishes();
    }
  }

  void refresh() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? searchedLocation = prefs.getString('searchedLocation');
    if (searchedLocation != null) {
      Map selectedLocation = jsonDecode(searchedLocation);
      if (_address == selectedLocation['Address']) {
        fetchDishes(
          lat: double.parse(selectedLocation['Lat']),
          long: double.parse(selectedLocation['Long']),
        );
      } else {
        fetchDishes();
      }
    } else {
      fetchDishes();
    }
  }

  void fetchDishes({double? lat, double? long}) async {
    _isLargeRadius = false;
    _filteredDish?.clear();
    notifyListeners();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? customerId = prefs.getString('customerId');

    late Map userLocation;
    if (lat != null && long != null) {
      Map selectedLocation =
          jsonDecode(prefs.getString('searchedLocation') ?? '{}');
      _address = selectedLocation['Address'];
      userLocation = {
        'Lat': lat,
        'Long': long,
      };
    } else {
      if (prefs.getString('searchedLocation') != null &&
          prefs.getString('searchedLocation')!.isNotEmpty) {
        Map selectedLocation =
            jsonDecode(prefs.getString('searchedLocation') ?? '{}');
        _address = selectedLocation['Address'];
        userLocation = {
          'Lat': double.parse(selectedLocation['Lat']),
          'Long': double.parse(selectedLocation['Long']),
        };
        _userLatLong = LocationData.fromMap({
          'latitude': double.parse(selectedLocation['Lat']),
          'longitude': double.parse(selectedLocation['Long'])
        });
      } else {
        _userLatLong = (await _getCurrentLatLong())!;
        // // print(_userLatLong);
        _address = (await _getCustomerAddress(_userLatLong))!;
        if (_userLatLong != null || _address != null) {
          userLocation = {
            'Lat': _userLatLong.latitude,
            'Long': _userLatLong.longitude,
          };
          _saveCurrentAddress(_userLatLong.latitude.toString(),
              _userLatLong.longitude.toString(), _address);
        }
      }
    }
    // // // print("radius is $_radius");
    List<DishModel>? dishes = await Dish().nearByDishList(
        customerId: customerId ?? '',
        radius: _radius,
        userLocation: userLocation);

    if (dishes != null) {
      if (dishes.isNotEmpty) {
        List<DishModel> globalDishes = dishes
            .where((DishModel element) => element.servingArea == 'global')
            .toList();
        // globalDishes.forEach((element) {
        //   // // print(element.productName);
        // });
        _dishList = globalDishes;
        _filteredDish = globalDishes;
        _dishList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        notifyListeners();
      } else {
        // _dishList = [];
        // _filteredDish = [];
        //   //temporary solution
        fetchAllDishesIfEmpty(lat: lat, long: long);
        // notifyListeners();
      }
    } else {
      _dishList = [];
      _filteredDish = [];
      notifyListeners();
    }
  }

//temporary
  void fetchAllDishesIfEmpty({double? lat, double? long}) async {
    _isLargeRadius = true;
    _filteredDish?.clear();
    notifyListeners();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? customerId = prefs.getString('customerId');

    late Map userLocation;
    if (lat != null && long != null) {
      // // // print('latlong provided: $lat, $long');
      Map selectedLocation =
          jsonDecode(prefs.getString('searchedLocation') ?? '{}');
      _address = selectedLocation['Address'];
      userLocation = {
        'Lat': lat,
        'Long': long,
      };
    } else {
      if (prefs.getString('searchedLocation') != null) {
        Map selectedLocation =
            jsonDecode(prefs.getString('searchedLocation') ?? '{}');
        _address = selectedLocation['Address'];
        userLocation = {
          'Lat': double.parse(selectedLocation['Lat']),
          'Long': double.parse(selectedLocation['Long']),
        };
      } else {
        _userLatLong = (await _getCurrentLatLong())!;
        _address = (await _getCustomerAddress(_userLatLong))!;
        if (_userLatLong != null || _address != null) {
          userLocation = {
            'Lat': _userLatLong.latitude,
            'Long': _userLatLong.longitude,
          };
          _saveCurrentAddress(_userLatLong.latitude.toString(),
              _userLatLong.longitude.toString(), _address);
        }
      }
    }

    List<DishModel>? dishes = await Dish().nearByDishList(
        customerId: customerId ?? '', radius: 20, userLocation: userLocation);

    if (dishes != null) {
      if (dishes.isNotEmpty) {
        List<DishModel> globalDishes = dishes
            .where((DishModel element) => element.servingArea == 'global')
            .toList();
        _dishList = globalDishes;
        _filteredDish = globalDishes;
        _dishList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        notifyListeners();
      } else {
        _dishList = [];
        _filteredDish = [];
        notifyListeners();
      }
    } else {
      _dishList = [];
      _filteredDish = [];
      notifyListeners();
    }
  }

  void _saveCurrentAddress(String lat, String long, String address) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map addressWithLatLong = {
      'Address': address,
      'Lat': lat,
      'Long': long,
    };
    prefs.setString('searchedLocation', jsonEncode(addressWithLatLong));
    // // print("addressWithLatLong");
    // // print(addressWithLatLong);
  }

  void filterDishes({isVegOnly, isDeliveryOnly}) {
    if (isVegOnly && !isDeliveryOnly) {
      List<DishModel> vegOnlyDishes = _dishList
          .where((DishModel element) => element.foodType == 'veg')
          .toList();
      _filteredDish = vegOnlyDishes;
    } else if (!isVegOnly && isDeliveryOnly) {
      List<DishModel> deliveryDishes = _dishList
          .where((DishModel element) => element.isHomeDelivery == 'true')
          .toList();
      _filteredDish = deliveryDishes;
    } else if (isVegOnly && isDeliveryOnly) {
      List<DishModel> vegOnlyAndDeliveryDishes = _dishList
          .where((DishModel element) =>
              element.isHomeDelivery == 'true' && element.foodType == 'veg')
          .toList();
      _filteredDish = vegOnlyAndDeliveryDishes;
    } else if (!isVegOnly && !isDeliveryOnly) {
      _filteredDish = _dishList;
    }
  }

  // void vegOnlyFilter(value) {
  //   if (value == true) {
  //     List<DishModel> newList = _dishList
  //         .where((DishModel element) => element.foodType == 'veg')
  //         .toList();
  //     _filteredDish = newList;
  //     notifyListeners();
  //   } else {
  //     _filteredDish = _dishList;
  //     notifyListeners();
  //   }
  // }

  // void homeDeliveryOnlyFilter(value) {
  //   if (value == true) {
  //     List<DishModel> newList = _dishList
  //         .where((DishModel element) => element.isHomeDelivery == 'true')
  //         .toList();
  //     _filteredDish = newList;
  //     notifyListeners();
  //   } else {
  //     _filteredDish = _dishList;
  //     notifyListeners();
  //   }
  // }

  void searchDish(String value) {
    if (value.isNotEmpty) {
      List<DishModel> newList = _dishList
          .where((DishModel element) =>
              element.productName.toLowerCase().contains(value.toLowerCase()))
          .toList();
      _filteredDish = newList;
      notifyListeners();
    } else {
      _filteredDish = _dishList;
      notifyListeners();
    }
  }

  Future<LocationData?> _getCurrentLatLong() async {
    LocationData? latLong = await LocationHelper().getUserLatLong();
    // // print("latlong" + latLong.toString());
    if (latLong != null) {
      return latLong;
    } else {
      return null;
    }
  }

  //get the user current address
  Future<String?> _getCustomerAddress(latLong) async {
    LocationHelper locationHelper = LocationHelper();
    if (latLong != null) {
      String? address =
          await locationHelper.fetchAddressFromGeoCode(locationData: latLong);
      if (address != null) {
        return address;
      } else {
        return null;
      }
    } else {
      return null;
    }
  }
}

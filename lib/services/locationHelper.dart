import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:location/location.dart' as gps;

import 'network_helper.dart';

// AIzaSyDFVy7OfCfLMP5MseLJr4mBYIzaYYpVwv4
class LocationHelper {
  final String _googleApikey = 'AIzaSyDFVy7OfCfLMP5MseLJr4mBYIzaYYpVwv4';

  Future<Map> getLatLong({required String address}) async {
    // // // print(address);
    Map emptyLatLong = {
      'Lat': '',
      'Long': '',
    };
    String url =
        'https://maps.googleapis.com/maps/api/geocode/json?address=$address&key=$_googleApikey';
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      if (responseData['status'] != 'ZERO_RESULTS') {
        var coOrdinates = responseData['results'][0]['geometry']['location'];
        Map latLong = {
          'Lat': coOrdinates['lat'].toString(),
          'Long': coOrdinates['lng'].toString(),
        };
        return latLong;
      } else {
        return emptyLatLong;
      }
    } else {
      return emptyLatLong;
    }
  }

  Future<String?> fetchAddressFromGeoCode(
      {required gps.LocationData locationData}) async {
    if (locationData != null) {
      String latLong = '${locationData.latitude},${locationData.longitude}';
      // // // print(latLong);

      String url =
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=$latLong&key=$_googleApikey';
      NetworkHelper networkHelper = NetworkHelper();
      http.Response response = await networkHelper.getData(url);
      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        if (responseData['status'] == 'OK') {
          // GeoCodeModel addressData = GeoCodeModel.fromJson(responseData);
          var address =
              responseData['results'][1]['address_components'][0]['short_name'];
          return address;
        } else {
          return null;
        }
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  Future fetchCountryFromGeoCode() async {
    gps.LocationData? locationData = await getUserLatLong();
    if (locationData != null) {
      String latLong = '${locationData.latitude},${locationData.longitude}';

      String url =
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=$latLong&key=$_googleApikey';
      NetworkHelper networkHelper = NetworkHelper();
      http.Response response = await networkHelper.getData(url);
      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        if (responseData['status'] == 'OK') {
          // GeoCodeModel addressData = GeoCodeModel.fromJson(responseData);
          late Map country;
          var addressData = responseData['results'][1]['address_components'];
          for (var item in addressData) {
            if (item['types'][0] == 'country') {
              country = item;
            }
          }
          if (country != null) {
            return country;
          } else {
            return null;
          }
        } else {
          return null;
        }
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  // Future<gps.LocationData> getUserLatLong() async {
  //   gps.Location location = new gps.Location();
  //
  //   bool _serviceEnabled;
  //   gps.PermissionStatus _permissionGranted;
  //   gps.LocationData _locationData;
  //
  //   _serviceEnabled = await location.serviceEnabled();
  //   while (_serviceEnabled == false) {
  //     _serviceEnabled = await location.requestService();
  //   }
  //   // if (!_serviceEnabled) {
  //   //   _serviceEnabled = await location.requestService();
  //   //   if (!_serviceEnabled) {
  //   //     return null;
  //   //   }
  //   // }
  //
  //   _permissionGranted = await location.hasPermission();
  //   while (_permissionGranted == gps.PermissionStatus.denied ||
  //       _permissionGranted == gps.PermissionStatus.deniedForever) {
  //     _permissionGranted = await location.requestPermission();
  //   }
  //   // if (_permissionGranted == gps.PermissionStatus.denied) {
  //   //   _permissionGranted = await location.requestPermission();
  //   //   if (_permissionGranted != gps.PermissionStatus.granted) {
  //   //     return null;
  //   //   }
  //   // }
  //
  //   _locationData = await location.getLocation();
  //   if (_locationData != null) {
  //     return _locationData;
  //   } else {
  //     return null;
  //   }
  // }
  Future<gps.LocationData?> getUserLatLong() async {
    gps.Location location = gps.Location();
    bool serviceEnabled;
    gps.PermissionStatus permissionGranted;

    serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return null;
      }
    }

    permissionGranted = await location.hasPermission();
    if (permissionGranted == gps.PermissionStatus.denied ||
        permissionGranted == gps.PermissionStatus.deniedForever) {
      // // // print("_permisiion granted value $_permissionGranted");
      permissionGranted = await location.requestPermission();
      if (permissionGranted != gps.PermissionStatus.granted) {
        return null;
      }
    }

    // var status = await Permission.location.status;
    // if(status.isDenied){
    //   // // print("============================================================isDenied");
    //   await Permission.location.request();
    // }else if(status.isPermanentlyDenied){
    //   // // print("=========================================================isPermanentlyDenied");
    //   // showLocationPermissionDeniedDialog();
    // }else if(status.isUndetermined){
    //   // // print("===================================================================isUndetermined");
    //   await Permission.location.request();
    // }else if(status.isRestricted){
    //   // // print("===============================================================================isRestricted");
    //   await Permission.location.request();
    // }else{
    //   return null;
    // }

    gps.LocationData locationData;
    locationData = await location.getLocation();
    // // print("locatiionData" +
    // locationData.latitude.toString() +
    // locationData.longitude.toString());
    if (locationData != null) {
      return locationData;
    } else {
      return null;
    }
  }

  Future<Map?> getSearchedLocation(String address) async {
    // // // print('searching: $address');
    String url =
        'https://maps.googleapis.com/maps/api/geocode/json?address=$address&key=$_googleApikey';
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);

    if (response != null) {
      var responseData = jsonDecode(response.body);
      if (responseData['status'] != 'ZERO_RESULTS') {
        var searchedAddress =
            responseData['results'][0]['address_components'][0]['long_name'];
        var searchedLatLong =
            responseData['results'][0]['geometry']['location'];
        Map addressWithLatLong = {
          'Address': searchedAddress,
          'Lat': searchedLatLong['lat'].toString(),
          'Long': searchedLatLong['lng'].toString(),
        };
        return addressWithLatLong;
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  Future fetchAddressData(String address) async {
    String url =
        'https://maps.googleapis.com/maps/api/geocode/json?address=$address&key=$_googleApikey';
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);
    if (response != null) {
      var responseData = jsonDecode(response.body);
      if (responseData['status'] != 'ZERO_RESULTS') {
        return responseData['results'];
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  Future fetchAddressWithPin(String pincode) async {
    String url =
        'https://maps.googleapis.com/maps/api/geocode/json?address=postalcode%20$pincode&key=$_googleApikey';
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);
    if (response != null) {
      var responseData = jsonDecode(response.body);
      if (responseData['status'] != 'ZERO_RESULTS') {
        return responseData['results'];
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  Future fetchAddressFromGeoCodeForJoin() async {
    gps.LocationData? locationData = await getUserLatLong();
    if (locationData != null) {
      String latLong = '${locationData.latitude},${locationData.longitude}';

      String url =
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=$latLong&key=$_googleApikey';
      print(url);
      NetworkHelper networkHelper = NetworkHelper();
      http.Response response = await networkHelper.getData(url);
      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        if (responseData['status'] != 'ZERO_RESULTS') {
          return responseData['results'];
        } else {
          return null;
        }
      } else {
        return null;
      }
    } else {
      return null;
    }
  }
}

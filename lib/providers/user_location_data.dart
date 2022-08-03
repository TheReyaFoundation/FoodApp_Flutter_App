import 'package:flutter/foundation.dart';
import 'package:location/location.dart';

class UserLocationData extends ChangeNotifier {
  LocationData? userCurrentLatLong;
  String? userCurrentAddress;

  void setUserCurrentLatLong(LocationData userLatLong) {
    userCurrentLatLong = userLatLong;
  }

  void setUserCurrentAddress(String address) {
    userCurrentAddress = address;
  }
}

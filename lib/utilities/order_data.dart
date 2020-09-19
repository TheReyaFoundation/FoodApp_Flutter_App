import 'package:flutter/cupertino.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/services/order.dart';

class OrderData extends ChangeNotifier {
  String test = 'bhjhvjhv';
  List orderDataList;

  void setTest(String str) {
    test = str;
    notifyListeners();
  }
}

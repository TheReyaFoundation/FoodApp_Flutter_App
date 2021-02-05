import 'package:flutter/foundation.dart';
// import 'package:foodapp_master/models/order_model.dart';
import 'package:foodapp_master/services/order.dart';

class CustomerOrdersProvider extends ChangeNotifier {
  CustomerOrdersProvider() {
    fetchOrders();
  }

  List<dynamic> _orders;

  List<dynamic> get orders => _orders;

  void fetchOrders() async {
    print("JAYANT FETCHING");
    _orders = null;
    notifyListeners();
    List<dynamic> orders = await Order().consumerOrders();
    print("Customer_order_provider $orders");
    if (orders != null) {
      print("Customer_order_provider $orders");
      _orders = orders;
      notifyListeners();
    } else {
      _orders = [];
      notifyListeners();
    }
  }
}

import 'package:flutter/foundation.dart';
import 'package:foodapp_master/models/order_model.dart';
import 'package:foodapp_master/services/order.dart';

class CustomerOrdersProvider extends ChangeNotifier {
  CustomerOrdersProvider() {
    fetchOrders();
  }

  List<OrderModel> _orders;

  get orders => _orders;

  void fetchOrders() async {
    _orders = null;
    notifyListeners();
    List<OrderModel> orders = await Order().consumerOrders();
    if (orders != null) {
      _orders = orders;
      notifyListeners();
    } else {
      _orders = [];
      notifyListeners();
    }
  }
}

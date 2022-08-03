import 'package:flutter/foundation.dart';

import '../models/order_model.dart';
import '../services/order.dart';

class CustomerOrdersProvider extends ChangeNotifier {
  CustomerOrdersProvider() {
    fetchOrders();
  }

  List<OrderModel> _orders = [];

  get orders => _orders;

  void fetchOrders() async {
    _orders;
    notifyListeners();
    List<OrderModel>? orders = await Order().consumerOrders();
    if (orders != null) {
      _orders = orders;
      notifyListeners();
    } else {
      _orders = [];
      notifyListeners();
    }
  }
}

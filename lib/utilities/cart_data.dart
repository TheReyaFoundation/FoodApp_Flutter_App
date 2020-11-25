import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartData extends ChangeNotifier {
//saves items for short time
  double totalCartValue = 0;
  Map cart = {};
//saves cart to local storage
  double totalSavedCartValue = 0;
  Map savedCart = {};
  String _currency;

  int _cartItemCount = 0;

  get cartItemCount => _cartItemCount;
  get currency => _currency;

  void setCurrency({String currency, bool isListen}) {
    _currency = currency;
    if (isListen) {
      notifyListeners();
    }
  }

  void removeSingleDishData(DishModel dish) {
    if (savedCart.length > 0) {
      int itemCount = savedCart[dish.productOfferingId]['count'];
      _cartItemCount = _cartItemCount - itemCount;
      cart.remove(dish.productOfferingId);
      savedCart.remove(dish.productOfferingId);

      calculateTotalCartValue();
      saveCartLocally();
    }
  }

  void addToCart({DishModel dish}) {
    if (!cart.containsKey(dish.productOfferingId)) {
      cart[dish.productOfferingId] = {'dish': dish, 'count': 1};
      _cartItemCount++;
    } else {
      cart[dish.productOfferingId]['count'] += 1;
      _cartItemCount++;
    }
    calculateTotalCartValue();
    saveCartLocally();
    // notifyListeners();
  }

  void removeFromCart({DishModel dish}) {
    if (cart.length > 0) {
      var cartItemList = cart.values.toList();
      if (cart.containsKey(dish.productOfferingId)) {
        if (cart[dish.productOfferingId]['count'] > 1) {
          cart[dish.productOfferingId]['count'] -= 1;
          _cartItemCount--;
          calculateTotalCartValue();
          saveCartLocally();
          notifyListeners();
        } else {
          cart.remove(dish.productOfferingId);
          _cartItemCount--;
          calculateTotalCartValue();
          saveCartLocally();
          notifyListeners();
        }
      }
    }
  }

  void getCartItemCount() {}

  void resetCart() {
    totalCartValue = 0;
    totalSavedCartValue = 0;
    cart = {};
    savedCart = {};
    _cartItemCount = 0;
    saveCartLocally();
    notifyListeners();
  }

  void saveCartLocally() async {
    String rowCart = jsonEncode(cart);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('cart', rowCart);
    Map localCart = jsonDecode(prefs.getString('cart'));
    savedCart = localCart;
    saveTotalValue();
    notifyListeners();
  }

  void saveTotalValue() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setDouble('localCartValue', totalCartValue);
    double totalValue = prefs.getDouble('localCartValue');
    totalSavedCartValue = totalValue;
    notifyListeners();
  }

  void fetchLocalCart() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String cartData = prefs.getString('cart');
    if (cartData == null) {
      savedCart = {};
    } else {
      Map localCart = jsonDecode(cartData);
      savedCart = localCart;
    }
    // Map localCart = jsonDecode(cartData);
    // savedCart = localCart;
    double totalValue = prefs.getDouble('localCartValue');
    totalSavedCartValue = totalValue;
    notifyListeners();
  }

  void calculateTotalCartValue() {
    totalCartValue = 0.0;
    if (cart.length > 0) {
      var cartItemList = cart.values.toList();
      for (var item in cartItemList) {
        DishModel dish = item['dish'];
        double price = double.parse(dish.priceWithCommission ?? '0');
        int count = item['count'];
        double totalPrice = price * count;
        totalCartValue += totalPrice;
      }
    } else {
      totalCartValue = 0.0;
    }
  }
}

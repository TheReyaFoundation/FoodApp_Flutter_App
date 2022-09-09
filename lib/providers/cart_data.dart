import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dish_model.dart';

class CartData extends ChangeNotifier {
//saves items for short time
  double totalCartValue = 0;
  Map cart = {};
//saves cart to local storage
  double totalSavedCartValue = 0;
  Map savedCart = {};
  String _currency = '';
  int _cartItemCount = 0;
  bool _isHomDelivery = false;
  double _deliveryCharge = 0.0;
  Map? _deliveryAddressData;
  List<String> unDeliverableDishes = [];

  get cartItemCount => _cartItemCount;
  get currency => _currency;
  get isHomeDelivery => _isHomDelivery;
  get deliveryCharge => _deliveryCharge;
  get deliveryAddressData => _deliveryAddressData;

  void setCurrency({required String currency, required bool isListen}) {
    // // print("setCurrency");
    _currency = currency;
    if (isListen) {
      notifyListeners();
    }
  }

  void setAddress(Map addressData) {
    // // print("setAddress");
    // // print("setAddress _deliveryAddressData  $_deliveryAddressData");
    _deliveryAddressData = addressData;
    // // print(deliveryAddressData);
    saveCartLocally();
    notifyListeners();
  }

  void removeSingleDishData(DishModel dish) {
    // // print("removeSingleDishData");
    if (savedCart.isNotEmpty) {
      int itemCount = savedCart[dish.productOfferingId]['count'];
      _cartItemCount = _cartItemCount - itemCount;
      cart.remove(dish.productOfferingId);
      savedCart.remove(dish.productOfferingId);

      calculateTotalCartValue();
      saveCartLocally();
    }
  }

  //this refreshes the ui with delivery enabled or disabled
  void _refreshHomeDeliveryBool() {
    // // print("removeSingleDishData");
    bool homDelivery = false;
    if (cart.isNotEmpty) {
      for (var item in cart.values.toList()) {
        if (item['isHomeDelivery'] == 'true') {
          homDelivery = true;
        }
        notifyListeners();
      }
      _isHomDelivery = homDelivery;
    }
  }

  void toggleHomeDelivery(DishModel dish, String value) async {
    // // print("toggleHomeDelivery");
    if (cart.containsKey(dish.productOfferingId)) {
      cart[dish.productOfferingId]['isHomeDelivery'] = value;
      //delivery charge
      double deliveryCharge = 0;
      Map chefIds = {};
      for (String dishId in cart.keys) {
        //if delivery is true then add the amount to delivery charge
        if (cart[dishId]['isHomeDelivery'] == 'true') {
          //if chefIds contains the chef id
          if (!chefIds.containsKey(cart[dishId]['chefId'])) {
            double dc = double.parse(cart[dishId]['deliveryCharge']);
            chefIds[cart[dishId]['chefId']] = dc;
          } else {
            //else add the chef id with the maximum delivery charge
            //if multiple dishes from same chef with home delivery then add the maximum delivery charge
            if (chefIds[cart[dishId]['chefId']] <
                double.parse(cart[dishId]['deliveryCharge'])) {
              chefIds[cart[dishId]['chefId']] =
                  double.parse(cart[dishId]['deliveryCharge']);
            }
          }
        }
      }
      chefIds.forEach((key, value) {
        deliveryCharge += value;
      });
      _deliveryCharge = deliveryCharge;
      _refreshHomeDeliveryBool();
      calculateTotalCartValue();
      saveCartLocally();
    }
  }

  //this adds the dish to cart
  void addToCart({required DishModel dish}) {
    // // print("addToCart");
    if (!cart.containsKey(dish.productOfferingId)) {
      cart[dish.productOfferingId] = {
        'dish': dish,
        'count': 1,
        'isHomeDelivery': 'false',
        'deliveryCharge': dish.deliveryCharge,
        'chefId': dish.userId
      };
    } else {
      cart[dish.productOfferingId]['count'] += 1;
    }
    // // print(cart);
    calculateTotalCartValue();
    saveCartLocally();
    countCartItems();
  }

  //this removes item from cart
  void removeFromCart({required DishModel dish}) {
    // // print("removeFromCart");
    if (cart.isNotEmpty) {
      var cartItemList = cart.values.toList();
      if (cart.containsKey(dish.productOfferingId)) {
        if (cart[dish.productOfferingId]['count'] > 1) {
          cart[dish.productOfferingId]['count'] -= 1;
          calculateTotalCartValue();
          saveCartLocally();
          notifyListeners();
        } else {
          if (cart.length == 1) {
            resetCart();
          } else {
            cart.remove(dish.productOfferingId);
            _refreshHomeDeliveryBool();
          }

          calculateTotalCartValue();
          saveCartLocally();
          notifyListeners();
        }
      }
      countCartItems();
    }
  }

  //this counts the item in cart
  void countCartItems() {
    // // print("countCartItems");
    int count = 0;
    if (cart.keys.isNotEmpty) {
      for (Map item in cart.values) {
        count += int.parse(item['count'].toString());
      }
    }
    _cartItemCount = count;
    notifyListeners();
  }

  //this resets the cart data
  void resetCart() {
    // // print("resetCart");
    totalCartValue = 0;
    totalSavedCartValue = 0;
    cart = {};
    savedCart = {};
    _cartItemCount = 0;
    _deliveryCharge = 0;
    _deliveryAddressData = null;
    _isHomDelivery = false;
    saveCartLocally();
    notifyListeners();
  }

  //this saves the cart data to shared pref
  void saveCartLocally() async {
    // // print("saveCartLocally");
    String rawCart = jsonEncode(cart);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('cart', rawCart);
    Map localCart = jsonDecode(prefs.getString('cart') ?? '{}');
    savedCart = localCart;
    String rawDeliveryAddress = jsonEncode(_deliveryAddressData);
    prefs.setString('deliveryAddressData', rawDeliveryAddress);
    String? prefsDeliveryAddressData = prefs.getString('deliveryAddressData');
    if (prefsDeliveryAddressData != null) {
      Map? savedDeliveryAddressData = jsonDecode(prefsDeliveryAddressData);
      _deliveryAddressData = savedDeliveryAddressData;
    } else {
      Map? savedDeliveryAddressData = null;
      _deliveryAddressData = savedDeliveryAddressData;
    }
    saveTotalValue();
    notifyListeners();
  }

  //this saves and returns the total value and total delivery charges
  void saveTotalValue() async {
    // // print("saveTotalValue");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setDouble('localCartValue', totalCartValue);
    prefs.setDouble('deliveryCharge', _deliveryCharge);
    double totalValue = prefs.getDouble('localCartValue') ?? 0.0;
    double deliveryCost = prefs.getDouble('deliveryCharge') ?? 0.0;
    totalSavedCartValue = totalValue;
    _deliveryCharge = deliveryCost;
    notifyListeners();
  }

  //This fetches the cart data from shared pref and saves in the cart map
  void fetchLocalCart() async {
    // // print("fetchLocalCart");
    if (savedCart.isNotEmpty && cart.isNotEmpty) {
      return;
    }
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? cartData = prefs.getString('cart');
    if (cartData == null) {
      savedCart = {};
      // cart = {};
    } else {
      Map localCart = jsonDecode(cartData);
      savedCart = localCart;
      for (var dishId in localCart.keys) {
        DishModel dish = DishModel.fromJson(localCart[dishId]['dish']);
        cart[dishId] = {
          'dish': dish,
          'count': localCart[dishId]['count'],
          'isHomeDelivery': localCart[dishId]['isHomeDelivery'],
          'deliveryCharge': localCart[dishId]['deliveryCharge'],
          'chefId': localCart[dishId]['chefId']
        };
        String localCartDishIdCount = localCart[dishId]['count'].toString();
        _cartItemCount += int.parse(localCartDishIdCount);
      }
      _refreshHomeDeliveryBool();
    }
    double totalValue = prefs.getDouble('localCartValue') ?? 0.0;
    double deliveryCost = prefs.getDouble('deliveryCharge') ?? 0.0;
    totalSavedCartValue = totalValue;
    _deliveryCharge = deliveryCost;
    String? prefsDeliveryAddressData = prefs.getString('deliveryAddressData');
    if (prefsDeliveryAddressData != null &&
        prefsDeliveryAddressData.isNotEmpty) {
      Map? savedDeliveryAddressData = jsonDecode(prefsDeliveryAddressData);
      _deliveryAddressData = savedDeliveryAddressData;
    } else {
      // // print('Empty delivery address ${prefs.getString('deliveryAddressData')}');
    }
    notifyListeners();
  }

  //this calculates the total cart value with delivery charges if applicable
  void calculateTotalCartValue() {
    // // print("calculateTotalCartValue");
    totalCartValue = 0.0;
    if (cart.isNotEmpty) {
      var cartItemList = cart.values.toList();
      for (var item in cartItemList) {
        DishModel dish = item['dish'];
        double price = double.parse(dish.priceWithCommission ?? '0.0');
        int count = item['count'];
        double totalPrice = price * count;
        totalCartValue += totalPrice;
      }
      totalCartValue += _deliveryCharge;
    } else {
      totalCartValue = 0.0;
    }
  }
}

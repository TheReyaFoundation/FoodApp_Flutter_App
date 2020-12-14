import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/services/dish_supply_alarm.dart';

class NotificationToken {
  void initialize(BuildContext context, Map customerData) async {
    final FirebaseMessaging _fcm = FirebaseMessaging();
    String deviceToken = await _fcm.getToken();
    // print(deviceToken);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool tokenStored = await _storeDeviceToken(customerData, deviceToken);
    prefs.setString('deviceToken', deviceToken);
    _fcm.configure(
      onMessage: (Map<String, dynamic> message) async {
        print("onMessage: $message");
        await showNotification(message);
      },
      onLaunch: (Map<String, dynamic> message) async {
        print("onLaunch: $message");
        // TODO optional
      },
      onResume: (Map<String, dynamic> message) async {
        print("onResume: $message");
        // TODO optional
      },
    );
  }

  Future<bool> _storeDeviceToken(Map userData, String newToken) async {
    List<dynamic> tokens = [];
    if (userData['deviceTokens'] == null) {
      tokens.add(newToken);
      bool addTokens = await UserAccount()
          .addDeviceToken(userId: userData['userId'], tokenList: tokens);
      return addTokens;
    } else {
      tokens = userData['deviceTokens'];
      if (!tokens.contains(newToken)) {
        tokens.add(newToken);
        bool addTokens = await UserAccount()
            .addDeviceToken(userId: userData['userId'], tokenList: tokens);
        return addTokens;
      }
    }
    return true;
  }
}

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dish_supply_alarm.dart';
import 'user_account.dart';

class NotificationToken {
  void initialize(Map customerData) async {
    // // print("_________>"); // // print("customerData inside NotificationToken $customerData");
    final FirebaseMessaging fcm = FirebaseMessaging.instance;
    String deviceToken = await fcm.getToken() ?? "";
    // // print(deviceToken);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool tokenStored = await _storeDeviceToken(customerData, deviceToken);
    prefs.setString('deviceToken', deviceToken);
    // workaround for onLaunch: When the app is completely closed (not in the background) and opened directly from the push notification
    FirebaseMessaging.instance
        .getInitialMessage()
        .then((RemoteMessage? message) {
      // // print('getInitialMessage data: ${message?.data}');
      // TODO optional
    });
    // onMessage: When the app is open and it receives a push notification
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      // // print("onMessage: ${message.notification?.title}");
      // // print("onMessage: ${message.notification?.body}");

      Map<String, dynamic> _customMessage = {
        "notification": {
          "title": message.notification?.title ?? "Notification",
          "body": message.notification?.body ?? ""
        }
      };
      await showNotification(_customMessage);
    });
    // replacement for onResume: When the app is in the background and opened directly from the push notification.
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      // // print('onMessageOpenedApp data: ${message.data}');
      // TODO optional
    });
    // FirebaseMessaging.onBackgroundMessage(_messageHandler);
    // _fcm.configure(
    //   onMessage: (Map<String, dynamic> message) async {
    //     // // // print("onMessage: $message");
    //     await showNotification(message);
    //   },
    //   onLaunch: (Map<String, dynamic> message) async {
    //     // // // print("onLaunch: $message");
    //     // TODO optional
    //   },
    //   onResume: (Map<String, dynamic> message) async {
    //     // // // print("onResume: $message");
    //     // TODO optional
    //   },
    // );
  }

  Future<void> _messageHandler(RemoteMessage event) async {
    // // print('_messageHandler ${event.notification?.title}');
  }

  Future<bool> _storeDeviceToken(Map userData, String newToken) async {
    // // print("_storeDeviceToken user data $userData");
    // // print("_storeDeviceToken token $newToken");
    List<dynamic> tokens = [];
    if (userData['deviceTokens'] == null) {
      tokens.add(newToken);
      // // print("userData['userId'] ${userData['userId']}");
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

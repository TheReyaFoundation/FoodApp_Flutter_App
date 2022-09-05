import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/dish_model.dart';

scheduleAlarm(DishModel dish) async {
  var flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  String supplyStartTime = dish.dishSupplyStartDateTime;
  var format = DateFormat("h:mma, dd MMMM yyyy");
  DateTime startTime = format.parse(supplyStartTime);
  // var dateTime = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 15));
  var dateTime = tz.TZDateTime.parse(tz.local, startTime.toString());
  var androidPlatformChannelSpecifics = const AndroidNotificationDetails(
      'alarm_notif', 'alarm_notif',
      channelDescription: 'Channel for alarm notification',
      sound: RawResourceAndroidNotificationSound('moto_v3'),
      importance: Importance.high);
  var iosPlatformChannelSpecifics = const IOSNotificationDetails(
      sound: 'moto_v3',
      presentAlert: true,
      presentBadge: true,
      presentSound: true);
  var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosPlatformChannelSpecifics);
  await flutterLocalNotificationsPlugin.zonedSchedule(
      1,
      'Reminder For Dish Supply',
      'One or more of your dish supply time has been started',
      dateTime,
      platformChannelSpecifics,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime);
}

showNotification(Map<String, dynamic> message) async {
  var flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  // var dateTime = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 15));
  var androidPlatformChannelSpecifics = const AndroidNotificationDetails(
      'alarm_notif', 'alarm_notif',
      channelDescription: 'Channel for alarm notification',
      importance: Importance.high);
  var iosPlatformChannelSpecifics = const IOSNotificationDetails(
      presentAlert: true, presentBadge: true, presentSound: true);
  var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosPlatformChannelSpecifics);
  await flutterLocalNotificationsPlugin.show(
      0,
      message['notification']['title'] ?? "Notification",
      message['notification']['body'] ?? "",
      platformChannelSpecifics,
      payload: 'default_sound');
}

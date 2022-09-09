import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utilities/constants.dart';
import 'network_helper.dart';

class Referral {
  Future<Map?> fetchReferredUsers(
      {startDate, lastDate, required String userType}) async {
    String url = '$kApiBaseUrl/commission';
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // // // print(url);
    // // // print("....11111.......");

    String? userId;
    if (userType == 'customer') {
      userId = prefs.getString('customerId');
    } else if (userType == 'chef') {
      userId = prefs.getString('userId');
    }
    Map putBody = {
      "reqType": "referralEarnings",
      "userId": userId,
      "startDate": startDate,
      "endDate": lastDate
    };
    // // // print('putBody: $putBody');

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    // // // print(putBody);
    // // // print("....11111.......");
    // // // print(response.body);
    // // // print("....11111.55555......");
    if (response != null) {
      // // // print("// // print referral response: ${response.body}");
      return jsonDecode(response.body);
    } else {
      return null;
    }
  }
}

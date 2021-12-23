import 'dart:convert';

import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Referral {
  Future<Map> fetchReferredUsers({startDate, lastDate, String userType}) async {
    String url = kApiBaseUrl + '/commission';
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String userId;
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
    print('putBody: $putBody');

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    if (response != null) {
      print("Print referral response: ${response.body}");
      return jsonDecode(response.body);
    } else {
      return null;
    }
  }
}

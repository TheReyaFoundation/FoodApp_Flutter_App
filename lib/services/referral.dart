import 'dart:convert';

import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:http/http.dart' as http;

class Referral {
  Future<Map> fetchReferredUsers() async {
    String url = kApiBaseUrl + '/commission';
    NetworkHelper networkHelper = NetworkHelper();
    Map putBody = {
      "reqType": "referralEarnings",
      "userId": "7d6a1afb-d5dc-4e0e-a9fb-9feca429cd3a",
      "startDate": "2020-09-10",
      "endDate": "2020-09-18"
    };

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    if (response != null) {
      print(response.body);
      return jsonDecode(response.body);
    } else {
      return null;
    }
  }
}

import 'dart:convert';

import 'package:foodapp_master/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'network_helper.dart';
import 'package:http/http.dart' as http;

class Otp {
  Otp(this.phoneNumber);

  final String phoneNumber;

  Future<String> sendOtp() async {
    print(phoneNumber);
    NetworkHelper networkHelper = NetworkHelper();
    String url = kApiBaseUrl + '/send_otp';
    Map postBody = {'phoneNumber': '$phoneNumber'};
    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    if (response != null) {
      if (response.statusCode == 200) {
        return 'otp_sent';
      } else if (response.statusCode == 400) {
        return 'not_valid_phone';
      } else {
        return 'error';
      }
    } else {
      return null;
    }
  }
}

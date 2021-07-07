import 'dart:convert';

import 'package:cricview/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'network_helper.dart';
import 'package:http/http.dart' as http;

class Otp {
  Otp(this.phoneNumber, this.appSignature);

  final String phoneNumber;
  final String appSignature;

  Future<String> sendOtp() async {
    print(phoneNumber);
    NetworkHelper networkHelper = NetworkHelper();
    String url = kApiBaseUrl + '/send_otp?appId=cricview_ecom';
    Map postBody = {
      'phoneNumber': '${phoneNumber}',
      'autoReadHash': '$appSignature',
      "appId" : "cricview_ecom"
    };
    print('==24');
    print(postBody);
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

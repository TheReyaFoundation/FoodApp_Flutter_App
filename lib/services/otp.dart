import 'dart:convert';

import 'network_helper.dart';
import 'package:http/http.dart' as http;

class Otp {
  Otp(this.phoneNumber);

  final String phoneNumber;

  Future<String> sendOtp() async {
    NetworkHelper networkHelper = NetworkHelper();
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/send_otp';
    Map postBody = {'phoneNumber': '+91$phoneNumber'};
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

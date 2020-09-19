import 'dart:convert';

import 'network_helper.dart';
import 'package:http/http.dart' as http;

class Auth {
  Future checkUser(String phoneNumber) async {
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/users/+91$checkUser';

    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);
    if (response != null) {
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['User']) {
          return true;
        } else {
          return false;
        }
      }
    } else {
      return null;
    }
  }

  Future login({String phoneNumber, String otp}) async {
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/login';

    Map postBody = {'phoneNumber': '+91$phoneNumber', 'otpValue': otp};

    NetworkHelper networkHelper = NetworkHelper();

    var response = await networkHelper.postData(url: url, postBody: postBody);
    if (response != null) {
      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        return responseData;
      } else if (response.statusCode == 400) {
        return jsonDecode(response.body);
      } else {
        return null;
      }
    } else {
      return null;
    }
  }
}

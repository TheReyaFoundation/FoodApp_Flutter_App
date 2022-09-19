import 'dart:convert';

import 'package:http/http.dart' as http;

import '../utilities/constants.dart';
import 'network_helper.dart';

class Auth {
  Future checkUser(String phoneNumber) async {
    String url = '$kApiBaseUrl/users/$phoneNumber';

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

  Future login({required String phoneNumber, required String otp}) async {
    String url = '$kApiBaseUrl/login';

    Map postBody = {'phoneNumber': phoneNumber, 'otpValue': otp};

    print(url);
    print(postBody);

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

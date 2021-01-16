import 'dart:convert';

import 'package:foodapp_master/utilities/constants.dart';

import 'network_helper.dart';
import 'package:http/http.dart' as http;

class Auth {
  //"appId" : "cricview_ecom"
  //?appId=cricview_ecom

  Future checkUser(String phoneNumber) async {
    String url = kApiBaseUrl + '/users/$phoneNumber?appId=cricview_ecom';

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
    String url = kApiBaseUrl + '/login?appId=cricview_ecom';
    Map postBody = {'phoneNumber': '$phoneNumber', 'otpValue': otp};

    NetworkHelper networkHelper = NetworkHelper();

    var response = await networkHelper.postData(url: url, postBody: postBody);
    print(response.body);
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

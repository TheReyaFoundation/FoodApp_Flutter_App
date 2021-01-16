import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'network_helper.dart';

class UserData {
  Future<String> getCurrentUserPhone() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var userPhone = prefs.getString('userPhone');
    return userPhone;
  }

  Future<UserModel> getChefData({@required String phoneNumber}) async {
    NetworkHelper networkHelper = NetworkHelper();
    String url = kApiBaseUrl + '/users/$phoneNumber?appId=cricview_ecom';
    http.Response response = await networkHelper.getData(url);
    if (response != null) {
      var userData = jsonDecode(response.body);
      if (userData['message'] == null) {
        return UserModel.fromJson(userData);
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  Future getCustomerData({@required String phoneNumber}) async {
    NetworkHelper networkHelper = NetworkHelper();
    String url = kApiBaseUrl + '/users/$phoneNumber?appId=cricview_ecom';
    http.Response response = await networkHelper.getData(url);
    if (response != null) {
      var userData = jsonDecode(response.body);
      if (userData['message'] == null) {
        return userData;
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  Future getJoinedUsers() async {
    String url = kApiBaseUrl + '/commission?appId=cricview_ecom';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId');
    NetworkHelper networkHelper = NetworkHelper();
    Map putBody = {'reqType': 'getMembers', "userId": userId};
    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      var joinedMembersJson = jsonDecode(response.body);
      return joinedMembersJson;
    } else {
      return null;
    }
  }

  Future<Map> getChefWithId(String providerId) async {
    String url = kApiBaseUrl + '/user/$providerId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();

    Map putBody = {
      'reqType': 'get',
    };
    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      var chefData = jsonDecode(response.body);
      return chefData;
    } else {
      return null;
    }
  }

  // Future getAllChefs() async {
  //   String url =
  //       'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/getUsersByTypeAndStatus/provider_consumer/Active';
  //
  //   NetworkHelper networkHelper = NetworkHelper();
  //   http.Response response = await networkHelper.getData(url);
  //   if (response.statusCode == 200) {
  //     var responseData = jsonDecode(response.body);
  //     if (responseData['Users'].length > 0) {}
  //   }
  // }
}

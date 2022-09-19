import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../utilities/constants.dart';
import 'network_helper.dart';

class UserData {
  Future<String?> getCurrentUserPhone() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userPhone = prefs.getString('userPhone');
    return userPhone;
  }

  Future<UserModel?> getChefData({required String phoneNumber}) async {
    NetworkHelper networkHelper = NetworkHelper();
    String url = '$kApiBaseUrl/users/$phoneNumber';
    // // // print("getchefData url $url");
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

  Future getCustomerData({required String phoneNumber}) async {
    NetworkHelper networkHelper = NetworkHelper();
    String url = '$kApiBaseUrl/users/$phoneNumber';
    // // print("getcustomerData url $url");
    http.Response response = await networkHelper.getData(url);
    // // print(response.body);
    if (response != null) {
      // // print("response !=null");
      var userData = jsonDecode(response.body);
      // // print(userData);
      if (userData['message'] == null) {
        // // print("userData['message'] == null");
        // // print("userData['message'] == null User data ${userData["User"]['currency']} ");
        return userData;
      } else {
        // // print("return null");
        return null;
      }
    } else {
      return null;
    }
  }

  Future getJoinedUsers() async {
    String url = '$kApiBaseUrl/commission';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('userId');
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

  Future<Map?> getChefWithId(String providerId) async {
    String url = '$kApiBaseUrl/user/$providerId';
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

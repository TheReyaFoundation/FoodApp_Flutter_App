import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/services/locationHelper.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class UserAccount {
  Future registerChef() async {
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/registerUser';

    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map basicDetails = jsonDecode(prefs.getString('userJoinBasicData'));
    Map addressDetails = jsonDecode(prefs.getString('userJoinAddressData'));
    Map bankDetails = jsonDecode(prefs.getString('userJoinBankData'));
    Map documentDetails = jsonDecode(prefs.getString('userJoinDocumentsData'));

    String chefAddress =
        '${addressDetails['address']}, ${addressDetails['street']},${addressDetails['pincode']},${addressDetails['country']}';

    var latLongFromAddress =
        await LocationHelper().getLatLong(address: chefAddress);

    var formattedAddress = {
      "address_id": "91${basicDetails['phoneNumber']}_addresss_01",
      "address": addressDetails['address'],
      "pickupLocation": latLongFromAddress
    };

    Map postBody = {
      'fullName': basicDetails['fullName'],
      'phoneNumber': '+91${basicDetails['phoneNumber']}',
      'otpValue': basicDetails['otpValue'],
      'appId': basicDetails['appId'],
      'requestType': basicDetails['requestType'],
      'userType': basicDetails['type'],
      'email': basicDetails['email'],
      'address': addressDetails['address'],
      'country': addressDetails['country'],
      'street': addressDetails['street'],
      'pincode': addressDetails['pincode'],
      'profileImage': documentDetails['profileImage'],
      'document': documentDetails['document'],
      'documentType': documentDetails['documentType'],
      'vodeos': documentDetails['videos'],
      'bankname': bankDetails['bankname'],
      'accountNumber': bankDetails['accountNumber'],
      'ifsc_code': bankDetails['ifsc_code'],
      'addresses': [formattedAddress],
    };
    print(postBody);
    var response = await networkHelper.postData(url: url, postBody: postBody);
    print(response.statusCode);
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  Future<bool> registerCustomer(Map userData) async {
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/registerUser';
    NetworkHelper networkHelper = NetworkHelper();
    Map postBody = {
      'fullName': userData['fullName'],
      'phoneNumber': '+91${userData['phoneNumber']}',
      'otpValue': userData['otpValue'],
      'appId': userData['appId'],
      'userType': userData['type'],
      'email': userData['email'],
      'referredBy': userData['referredBy'],
    };

    print('userJoinData: $postBody');

    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    if (response.statusCode == 200) {
      var responseData = jsonDecode(response.body);
      String customerId = responseData['userId'];
      String customerPhone = responseData['phoneNumber'];

      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('customerPhone', customerPhone);
      prefs.setString('customerId', customerId);

      return true;
    } else {
      return false;
    }
  }

  Future<bool> convertToChef(String customerId) async {
    String convertCustomerUrl =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/userType/$customerId';

    String updateUserDataUrl =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/user/$customerId';

    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map basicDetails = jsonDecode(prefs.getString('userJoinBasicData'));
    print(basicDetails);
    Map addressDetails = jsonDecode(prefs.getString('userJoinAddressData'));
    Map bankDetails = jsonDecode(prefs.getString('userJoinBankData'));
    Map documentDetails = jsonDecode(prefs.getString('userJoinDocumentsData'));

    String chefAddress =
        '${addressDetails['address']}, ${addressDetails['street']},${addressDetails['pincode']},${addressDetails['country']}';

    var latLongFromAddress =
        await LocationHelper().getLatLong(address: chefAddress);

    var formattedAddress = {
      "address_id": "91${basicDetails['phoneNumber']}_addresss_01",
      "address": addressDetails['address'],
      "pickupLocation": latLongFromAddress
    };

    Map putBodyForConversion = {
      'appId': "food",
      'userId': customerId,
      'phoneNumber': '+91${basicDetails['phoneNumber']}',
    };

    Map putBodyForDataUpdate = {
      'fullName': basicDetails['fullName'],
      'email': basicDetails['email'],
      'address': addressDetails['address'],
      'country': addressDetails['country'],
      'street': addressDetails['street'],
      'pincode': addressDetails['pincode'],
      'profileImage': documentDetails['profileImage'],
      'vodeos': documentDetails['videos'],
      'bankname': bankDetails['bankname'],
      'accountNumber': bankDetails['accountNumber'],
      'ifsc_code': bankDetails['ifsc_code'],
      'addresses': [formattedAddress],
    };
    print(putBodyForDataUpdate);
    //change user type
    var response = await networkHelper.putData(
        url: convertCustomerUrl, putBody: putBodyForConversion);
    if (response.statusCode == 200) {
      var updateUserDataResponse = await networkHelper.putData(
          url: updateUserDataUrl, putBody: putBodyForDataUpdate);
      if (updateUserDataResponse.statusCode == 200) {
        _resetSharedPrefsForUserUpdate();
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  Future update(String userId) async {
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/user/$userId';
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map basicDetails = jsonDecode(prefs.getString('userUpdateBasic'));
    Map addressDetails = jsonDecode(prefs.getString('userUpdateAddress'));
    Map bankDetails = jsonDecode(prefs.getString('userUpdateBank'));
    Map documentDetails = jsonDecode(prefs.getString('userUpdateDocuments'));

    Map putBody = {
      'fullName': basicDetails['name'],
      'phoneNumber': basicDetails['phone'],
      'email': basicDetails['email'],
      'address': addressDetails['address'],
      'country': addressDetails['country'],
      'street': addressDetails['street'],
      'pincode': addressDetails['pin'],
      'profileImage': documentDetails['profileImage'],
      'vodeos': documentDetails['videos'],
      'bankname': bankDetails['bankname'],
      'accountNumber': bankDetails['accountNumber'],
      'ifsc_code': bankDetails['ifsc_code'],
    };
    var response = await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      _resetSharedPrefsForUserUpdate();
      return true;
    } else {
      return false;
    }
  }

  Future<bool> addPickUpAddress(
      {@required String userId, @required List<Address> addressList}) async {
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/user/$userId';
    NetworkHelper networkHelper = NetworkHelper();

    Map putBody = {'addresses': addressList};
    var response = await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  void _resetSharedPrefsForUserUpdate() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('userUpdateBasic', '');
    prefs.setString('userUpdateAddress', '');
    prefs.setString('userUpdateBank', '');
    prefs.setString('userUpdateDocuments', '');
  }
}

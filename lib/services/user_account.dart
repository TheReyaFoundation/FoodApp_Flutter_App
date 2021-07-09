import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:cricview/models/country_data_model.dart';
import 'package:cricview/models/user_model.dart';
import 'package:cricview/services/locationHelper.dart';
import 'package:cricview/services/network_helper.dart';
import 'package:cricview/services/user_data.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class UserAccount {
  Future registerChef(CountryDataModel countryData) async {
    String url = kApiBaseUrl + '/registerUser';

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
      "address_id": "${basicDetails['phoneNumber']}_addresss_01",
      "address": addressDetails['address'],
      "pickupLocation": latLongFromAddress
    };

    Map postBody = {
      'currency': countryData.currency,
      'fullName': basicDetails['fullName'],
      'phoneNumber': '${basicDetails['phoneNumber']}',
      'otpValue': basicDetails['otpValue'],
      'appId': "cricview_ecom",
      'requestType': basicDetails['requestType'],
      'userType': basicDetails['type'],
      'email': basicDetails['email'],
      'referredBy': basicDetails['referredBy'],
      'address': addressDetails['address'],
      'country': addressDetails['country'],
      'street': addressDetails['street'],
      'pincode': addressDetails['pincode'],
      'userState': addressDetails['state'],
      'profileImage': documentDetails['profileImage'],
      'document': documentDetails['document'],
      'documentType': documentDetails['documentType'],
      'videos': documentDetails['videos'],
      'bankname': bankDetails['bankname'],
      'accountNumber': bankDetails['accountNumber'],
      'ifsc_code': bankDetails['ifsc_code'],
      'addresses': [formattedAddress],
      'banks': [],
    };
    print(jsonEncode(postBody));
    var response = await networkHelper.postData(url: url, postBody: postBody);
    print(response.statusCode);
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  Future<bool> registerCustomer(
      Map userData, CountryDataModel countryData) async {
    String url = kApiBaseUrl + '/registerUser';
    NetworkHelper networkHelper = NetworkHelper();
    Map postBody = {
      'currency': countryData.currency,
      'fullName': userData['fullName'],
      'phoneNumber': '${userData['phoneNumber']}',
      'otpValue': userData['otpValue'],
      'appId': "cricview_ecom",
      'userType': userData['type'],
      'email': userData['email'],
      'referredBy': userData['referredBy'],
      'banks': [],
    };
    print('preRegisterConsumer: ${jsonEncode(postBody)}');

    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    print(response.statusCode);
    if (response.statusCode == 200) {
      var userDetails = await UserData()
          .getCustomerData(phoneNumber: userData['phoneNumber']);
      var responseData = userDetails['User'];

      String customerId = responseData['userId'];
      String customerPhone = responseData['phoneNumber'];
      String customerEmail = responseData['email'];

      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('customerPhone', customerPhone);
      prefs.setString('customerId', customerId);
      prefs.setString('customerEmail', customerEmail);

      return true;
    } else {
      return false;
    }
  }

  Future<bool> convertToChef(String customerId) async {
    String convertCustomerUrl = kApiBaseUrl + '/userType/$customerId';

    String updateUserDataUrl = kApiBaseUrl + '/user/$customerId';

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
      "address_id": "${basicDetails['phoneNumber']}_addresss_01",
      "address": addressDetails['address'],
      "pickupLocation": latLongFromAddress
    };

    Map putBodyForConversion = {
      'appId': "food",
      'userId': customerId,
      'phoneNumber': '${basicDetails['phoneNumber']}',
    };

    Map putBodyForDataUpdate = {
      'fullName': basicDetails['fullName'],
      'email': basicDetails['email'],
      'address': addressDetails['address'],
      'country': addressDetails['country'],
      'street': addressDetails['street'],
      'pincode': addressDetails['pincode'],
      'userState': addressDetails['state'],
      'profileImage': documentDetails['profileImage'],
      'videos': documentDetails['videos'],
      'bankname': bankDetails['bankname'],
      'accountNumber': bankDetails['accountNumber'],
      'ifsc_code': bankDetails['ifsc_code'],
      'addresses': [formattedAddress],
      "appId": "cricview_ecom"
      // "userStatus": "InActive"
    };

    //change user type
    var response = await networkHelper.putData(
        url: convertCustomerUrl, putBody: putBodyForConversion);
    if (response.statusCode == 200) {
      print('user converted');
      var updateUserDataResponse = await networkHelper.putData(
          url: updateUserDataUrl, putBody: putBodyForDataUpdate);
      print(updateUserDataResponse.body);
      if (updateUserDataResponse.statusCode == 200) {
        print('user Data Updated');
        _resetSharedPrefsForUserUpdate();
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  // Future update(String userId) async {
  //   String url = kApiBaseUrl + '/user/$userId';
  //   NetworkHelper networkHelper = NetworkHelper();
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   Map basicDetails = jsonDecode(prefs.getString('userUpdateBasic'));
  //   Map addressDetails = jsonDecode(prefs.getString('userUpdateAddress'));
  //   Map bankDetails = jsonDecode(prefs.getString('userUpdateBank'));
  //   Map documentDetails = jsonDecode(prefs.getString('userUpdateDocuments'));
  //
  //   Map putBody = {
  //     'fullName': basicDetails['name'],
  //     'phoneNumber': basicDetails['phone'],
  //     'email': basicDetails['email'],
  //     'address': addressDetails['address'],
  //     'country': addressDetails['country'],
  //     'street': addressDetails['street'],
  //     'pincode': addressDetails['pin'],
  //     'profileImage': documentDetails['profileImage'],
  //     'videos': documentDetails['videos'],
  //     'bankname': bankDetails['bankname'],
  //     'accountNumber': bankDetails['accountNumber'],
  //     'ifsc_code': bankDetails['ifsc_code'],
  //   };
  //   var response = await networkHelper.putData(url: url, putBody: putBody);
  //   if (response.statusCode == 200) {
  //     _resetSharedPrefsForUserUpdate();
  //     return true;
  //   } else {
  //     return false;
  //   }
  // }

  Future updateAddress() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId');
    if (userId == 'null' || userId == null)
      userId = prefs.getString('customerId');
    String url = kApiBaseUrl + '/user/$userId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();
    Map addressDetails = jsonDecode(prefs.getString('userUpdateAddress'));

    Map putBody = {
      'address': addressDetails['address'],
      'country': addressDetails['country'],
      'street': addressDetails['street'],
      'pincode': addressDetails['pin'],
      'userState': addressDetails['userState'],
      "appId": "cricview_ecom"
    };
    var response = await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      _resetSharedPrefsForUserUpdate();
      return true;
    } else {
      return false;
    }
  }

  Future updateBasic(Map basicData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId');
    if (userId == 'null' || userId == null)
      userId = prefs.getString('customerId');
    String url = kApiBaseUrl + '/user/$userId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();
    Map putBody = {
      'fullName': basicData['name'],
      'email': basicData['email'],
      "appId": "cricview_ecom"
    };

    var response = await networkHelper.putData(url: url, putBody: putBody);
    print(response.body);
    print(url);
    print(putBody);
    if (response.statusCode == 200) {
      _resetSharedPrefsForUserUpdate();
      return true;
    } else {
      return false;
    }
  }

  Future updateBankDetails(Map putBody) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId');
    String url = kApiBaseUrl + '/user/$userId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();
    var response = await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  Future updateDocuments(Map putBody) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId');
    String url = kApiBaseUrl + '/user/$userId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();
    var response = await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  Future updateCustomerBank(Map putBody) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('customerId');
    String url = kApiBaseUrl + '/user/$userId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();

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
    String url = kApiBaseUrl + '/user/$userId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();

    Map putBody = {'addresses': addressList, "appId": "cricview_ecom"};
    var response = await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  Future<bool> addDeliveryAddress(
      {@required String userId, @required List<Map> addressList}) async {
    String url = kApiBaseUrl + '/user/$userId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();

    Map putBody = {'deliveryAddresses': addressList, "appId": "cricview_ecom"};
    var response = await networkHelper.putData(url: url, putBody: putBody);
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  Future<bool> addDeviceToken(
      {@required String userId, @required List<dynamic> tokenList}) async {
    String url = kApiBaseUrl + '/user/$userId?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();

    Map putBody = {'deviceTokens': tokenList, "appId": "cricview_ecom"};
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

  Future<bool> joinProvider(String providerId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String consumerId = prefs.getString('customerId');
    String consumerPhone = prefs.getString('customerPhone');

    String url = kApiBaseUrl + '/joinProvider/$consumerId?appId=cricview_ecom';

    Map putBody = {
      "consumerId": consumerId,
      "providerId": providerId,
      "phoneNumber": consumerPhone,
      "appId": "cricview_ecom"
    };

    NetworkHelper networkHelper = NetworkHelper();
    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    if (response != null) {
      return true;
    } else {
      return false;
    }
  }
}

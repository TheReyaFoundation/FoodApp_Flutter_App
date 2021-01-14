import 'dart:convert';

import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AllChef {
  Future getAllSuppliers() async {
    String url = kApiBaseUrl + '/getUsersByTypeAndStatus/provider_consumer/Active?appId=cricview_ecom';

    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);
    if (response != null) {
      var responseData = jsonDecode( response.body);
      return responseData['users'];
    } else {
      return null;
    }
  }

  Future addChefAsFav(String providerId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String customerId = prefs.getString('customerId');
    String phoneNumber = prefs.getString('customerPhone');

    String url = 'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/joinProvider/$customerId';

    NetworkHelper networkHelper = NetworkHelper();

    Map putBody = {
      "providerId": providerId,
      "consumerId": customerId,
      "phoneNumber": phoneNumber,
      "appId" : "cricview_ecom"
    };

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
  }
}

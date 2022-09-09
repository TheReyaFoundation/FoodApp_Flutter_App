import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utilities/constants.dart';
import 'network_helper.dart';

class AllChef {
  Future getChefs() async {
    String url =
        '$kApiBaseUrl/getUsersByTypeAndStatus/provider_consumer/Active';
    // // // print(url);

    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);
    // // // print(response.body);
    // // // print('***********');
    if (response != null) {
      var responseData = jsonDecode(response.body);
      return responseData['users'];
    } else {
      return null;
    }
  }

  Future addChefAsFav(String providerId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? customerId = prefs.getString('customerId');
    String? phoneNumber = prefs.getString('customerPhone');

    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/joinProvider/$customerId';

    NetworkHelper networkHelper = NetworkHelper();

    Map putBody = {
      "providerId": providerId,
      "consumerId": customerId,
      "phoneNumber": phoneNumber
    };

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
  }
}

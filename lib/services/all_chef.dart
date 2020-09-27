import 'dart:convert';

import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:http/http.dart' as http;

class AllChef {
  Future getChefs() async {
    String url =
        kApiBaseUrl + '/getUsersByTypeAndStatus/provider_consumer/Active';

    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.getData(url);
    if (response != null) {
      var responseData = jsonDecode(response.body);
      return responseData['users'];
    } else {
      return null;
    }
  }
}

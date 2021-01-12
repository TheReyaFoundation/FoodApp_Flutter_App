import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:http/http.dart' as http;

class GstAndCommissionProvider extends ChangeNotifier {
  GstAndCommissionProvider() {
    getData();
  }
  double _gst;
  double _commission;

  get gst => _gst;
  get commission => _commission;

  void getData() async {
    String url = kApiBaseUrl + '/commission';
    NetworkHelper networkHelper = NetworkHelper();
    Map putBody = {
      'reqType': 'commission',
      "appId" : "cricview_ecom"
    };

    http.Response response = await networkHelper.putData(url: url, putBody: putBody);
    print("_______________________________Jay_______________${response.body}");
    if (response != null) {
      var responseData = jsonDecode(response.body);
      _gst = double.parse(responseData['GSTPercentage']);
      _commission = double.parse(responseData['CommissionPercentage']);
      notifyListeners();
    }
  }
}

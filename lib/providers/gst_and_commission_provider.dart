import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:http/http.dart' as http;

class GstAndCommissionProvider extends ChangeNotifier {
  GstAndCommissionProvider() {
    getData();
  }
  int _gst;
  int _commission;

  get gst => _gst;
  get commission => _commission;

  void getData() async {
    String url = kApiBaseUrl + '/commission';
    NetworkHelper networkHelper = NetworkHelper();
    Map putBody = {'reqType': 'commission'};

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    if (response != null) {
      var responseData = jsonDecode(response.body);
      _gst = int.parse(responseData['GSTPercentage']);
      _commission = int.parse(responseData['CommissionPercentage']);
      notifyListeners();
    }
  }
}

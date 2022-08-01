import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../services/network_helper.dart';
import '../utilities/constants.dart';

class GstAndCommissionProvider extends ChangeNotifier {
  GstAndCommissionProvider() {
    getData();
  }
  late double _gst;
  late double _commission;

  get gst => _gst;
  get commission => _commission;

  void getData() async {
    String url = kApiBaseUrl + '/commission';
    NetworkHelper networkHelper = NetworkHelper();
    Map putBody = {'reqType': 'commission'};

    http.Response response =
        await networkHelper.putData(url: url, putBody: putBody);
    // print(response.body);
    if (response != null) {
      var responseData = jsonDecode(response.body);
      _gst = double.parse(responseData['GSTPercentage'].toString());
      _commission = double.parse(responseData['CommissionPercentage'].toString());
      notifyListeners();
    }
  }
}

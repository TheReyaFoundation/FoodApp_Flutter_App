import 'dart:convert';

import 'package:foodapp_master/models/dashboard_model.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Dashboard {
  Future<DashboardModel> getTodayDashboardData() async {
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String chefId = prefs.getString('userId');
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/order/providerorderlist/$chefId';
    http.Response response = await networkHelper.getData(url);

    if (response.statusCode == 200) {
      DashboardModel data = DashboardModel.fromJson(jsonDecode(response.body));
      return data;
    } else {
      return null;
    }
  }

  Future<DashboardModel> getDashboardDataByRange(
      String startDate, String endDate) async {
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String chefId = prefs.getString('userId');
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/order/providerorderlist/$chefId?startDate=$startDate&endDate=$endDate';
    http.Response response = await networkHelper.getData(url);

    if (response.statusCode == 200) {
      DashboardModel data = DashboardModel.fromJson(jsonDecode(response.body));
      return data;
    } else {
      return null;
    }
  }
}

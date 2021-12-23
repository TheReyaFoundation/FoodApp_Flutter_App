import 'dart:convert';

import 'package:foodapp_master/models/dashboard_model.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class Dashboard {
  Future<DashboardModel> getTodayDashboardData() async {
    DateFormat formatDate = DateFormat('yyyy-MM-dd');
    String today = formatDate.format(DateTime.now());
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String chefId = prefs.getString('userId');
    // String url = kApiBaseUrl + '/order/providerorderlist/$chefId';
    String url = kApiBaseUrl +
        '/order/providerorderlist/$chefId?startDate=$today&endDate=$today';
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
    String url = kApiBaseUrl +
        '/order/providerorderlist/$chefId?startDate=$startDate&endDate=$endDate';
    http.Response response = await networkHelper.getData(url);

    if (response.statusCode == 200) {
      DashboardModel data = DashboardModel.fromJson(jsonDecode(response.body));
      return data;
    } else {
      return null;
    }
  }

  Future<dynamic> getChefOrdersDataByRange() async {
    DateFormat formatDate = DateFormat('yyyy-MM-dd');
    String today = formatDate.format(DateTime.now());
    String fromData =
        formatDate.format(DateTime.now().subtract(Duration(days: 30)));
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String chefId = prefs.getString('userId');
    String url = kApiBaseUrl +
        '/order/providerorderlist/$chefId?startDate=$fromData&endDate=$today';
    print('chef id for order list----------------------------$chefId?startDate=$fromData&endDate=$today');
    http.Response response = await networkHelper.getData(url);
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      return data;
    } else {
      return null;
    }
  }

  Future<DashboardModel> getAllEarning(String startDate, String endDate) async {
    NetworkHelper networkHelper = NetworkHelper();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String chefId = prefs.getString('userId');
    String url = kApiBaseUrl +
        '/order/providerorderlist/$chefId?startDate=$startDate&endDate=$endDate';
    http.Response response = await networkHelper.getData(url);

    if (response.statusCode == 200) {
      DashboardModel data = DashboardModel.fromJson(jsonDecode(response.body));
      return data;
    } else {
      return null;
    }
  }
}

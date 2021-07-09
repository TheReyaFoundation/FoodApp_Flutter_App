import 'dart:async';
import 'dart:io';
import 'package:cricview/utilities/constants.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cricview/utilities/api_endpoints.dart';

class NetworkHelper {
  Future getData(url) async {
    try {
      http.Response response = await http
          .get(url, headers: kApiHeaders)
          .timeout(Duration(seconds: 30));
      return response;
    } on TimeoutException catch (e) {
      return null;
    } on SocketException catch (e) {
      print('Socket Error: $e');
      return null;
    } on Error catch (e) {
      print('General Error: $e');
      return null;
    }
  }

  Future getNewsData(url) async {
    try {
      http.Response response = await http
          .get(url)
          .timeout(Duration(seconds: 60));
      return response;
    // } on TimeoutException catch (e) {
    //   return null;
    // } on SocketException catch (e) {
    //   print('Socket Error: $e');
    //   return null;
    } on Error catch (e) {
      print('General Error: $e');
      return null;
    }
  }


  Future postData({String url, Map postBody}) async {
    try {
      // postBody.addAll({
      //   "appId" : "cricview_ecom"
      // });
      http.Response response = await http
          .post(url, body: jsonEncode(postBody), headers: kApiHeaders)
          .timeout(Duration(seconds: 30));
      return response;
    } on TimeoutException catch (e) {
      return null;
    } on SocketException catch (e) {
      print('Socket Error: $e');
      return null;
    } on Error catch (e) {
      print('General Error: $e');
      return null;
    }
  }

  Future putData({String url, Map putBody}) async {
    try {
      http.Response response = await http
          .put(url, body: jsonEncode(putBody), headers: kApiHeaders)
          .timeout(Duration(seconds: 30));
      return response;
    } on TimeoutException catch (e) {
      return null;
    } on SocketException catch (e) {
      print('Socket Error: $e');
      return null;
    } on Error catch (e) {
      print('General Error: $e');
      return null;
    }
  }

  Future getVideoData({String url,String token}) async {
    try {
      http.Response response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      }).timeout(Duration(seconds: 30));
      return response;
    } on TimeoutException catch (e) {
      return null;
    } on SocketException catch (e) {
      print('Socket Error: $e');
      return null;
    } on Error catch (e) {
      print('General Error: $e');
      return null;
    }
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../utilities/constants.dart';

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
      // print('Socket Error: $e');
      return null;
    } on Error catch (e) {
      // print('General Error: $e');
      return null;
    }
  }

  Future postData({required String url, required Map postBody}) async {
    try {
      http.Response response = await http
          .post(Uri.parse(url), body: jsonEncode(postBody), headers: kApiHeaders)
          .timeout(Duration(seconds: 30));
      return response;
    } on TimeoutException catch (e) {
      return null;
    } on SocketException catch (e) {
      // print('Socket Error: $e');
      return null;
    } on Error catch (e) {
      // print('General Error: $e');
      return null;
    }
  }

  //for adding image of dish in chef section for prod
  Future postDataForImageUpload({required String url, required Map postBody}) async {
    const kApiHeaders = {
      'X-api-key': 'TdBMyovpMz7tZlb9i7LVke8oFkCWXLGaxKRRdNke',
    };
    try {
      http.Response response = await http
          .post(Uri.parse(url), body: jsonEncode(postBody), headers: kApiHeaders)
          .timeout(Duration(seconds: 30));
      return response;
    } on TimeoutException catch (e) {
      return null;
    } on SocketException catch (e) {
      // print('Socket Error: $e');
      return null;
    } on Error catch (e) {
      // print('General Error: $e');
      return null;
    }
  }

  Future putData({required String url, required Map putBody}) async {
    try {
      http.Response response = await http
          .put(Uri.parse(url), body: jsonEncode(putBody), headers: kApiHeaders)
          .timeout(Duration(seconds: 30));
      return response;
    } on TimeoutException catch (e) {
      return null;
    } on SocketException catch (e) {
      // print('Socket Error: $e');
      return null;
    } on Error catch (e) {
      // print('General Error: $e');
      return null;
    }
  }
}

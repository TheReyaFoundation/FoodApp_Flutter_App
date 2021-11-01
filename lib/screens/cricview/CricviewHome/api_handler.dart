import 'package:cricview/services/network_helper.dart';
import 'package:cricview/models/cric_view_home_model.dart';
import 'package:http/http.dart' as http;
import 'package:cricview/utilities/api_endpoints.dart';
import 'dart:convert';

class CricViewHomeApiHandler {
  static final networkHelper = NetworkHelper();

  static Future<Map<String, dynamic>> getListOfAllNewsAndVideos() async {
    http.Response response = await networkHelper
        .getNewsData(ApiEndpoints.getListOfAllNewsAndVideosApiUrl);
    print('api handler 13 line');
    print(response);
    if (response.statusCode == 200 || response.statusCode == 201) {
      Map<String, dynamic> jsonDecodedData = jsonDecode(response.body);
      return jsonDecodedData;
    } else {
      return null;
    }
  }

  static Future<Map<String, dynamic>> getListOfAllNewVideos() async {
    http.Response response = await networkHelper.getVideoData(
        url: ApiEndpoints.getListOfAllVideosApi,);
        // token: ApiEndpoints.getListOfAllVideosApiKey);
    if (response.statusCode == 200 || response.statusCode == 201) {
      Map<String, dynamic> jsonDecodedData = jsonDecode(response.body);
      print("*****12345*****");
      print(jsonDecodedData);
      return jsonDecodedData;
    } else {
      return null;
    }
  }

  static Future<Map<String, dynamic>> getListOfYoutubeVideos() async {
    http.Response response =
        await networkHelper.getNewsData(ApiEndpoints.getYoutubeVideosApi);
    if (response.statusCode == 200 || response.statusCode == 201) {
      Map<String, dynamic> jsonDecodedData = jsonDecode(response.body);
      print("getListOfYoutubeVideos*****12345*****");
      print(jsonDecodedData);
      return jsonDecodedData;
    } else {
      return null;
    }
  }
}

import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/models/cric_view_home_model.dart';
import 'package:http/http.dart' as http;
import 'package:foodapp_master/utilities/api_endpoints.dart';
import 'dart:convert';

class CricViewHomeApiHandler{

  static final networkHelper = NetworkHelper();

  static Future<Map<String, dynamic>> getLListOfAllNewsAndVideos() async{
    http.Response response = await networkHelper.getData(ApiEndpoints.getListOfAllNewsAndVideosApiUrl);
    print(response.body);
    if(response.statusCode == 200 || response.statusCode == 201){
      Map<String, dynamic> jsonDecodedData = jsonDecode(response.body);
      // CricViewHomeModel data = CricViewHomeModel.fromJson(jsonDecodedData);
      return jsonDecodedData;
    }
    else{
      return null;
    }
  }


}
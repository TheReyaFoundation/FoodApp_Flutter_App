import 'package:foodapp_master/services/network_helper.dart';
import 'package:http/http.dart' as http;
import 'package:foodapp_master/utilities/constants.dart';
import 'dart:convert';

class ReviewRatingHandler{
  static final networkHelper = NetworkHelper();

  static Future<Map<String,dynamic>> createReview(Map<String,dynamic> data) async {
    http.Response response = await networkHelper.putData(url: createReviewUrl ,putBody: data);
    if(response.statusCode == 200 || response.statusCode == 201){
      Map<String, dynamic> jsonDecodedData = jsonDecode(response.body);
      return jsonDecodedData;
    }
    else{
      return null;
    }
  }
}